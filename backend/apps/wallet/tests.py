from io import BytesIO
from decimal import Decimal
import shutil
import tempfile
from unittest.mock import Mock

from PIL import Image
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import TestCase
from django.test.utils import override_settings
from django.urls import reverse
from rest_framework import status
from rest_framework.exceptions import ValidationError
from rest_framework.test import APIClient

from apps.accounts.models import RoleChoices, User
from apps.payments.models import PaymentMethod, PlatformAccount
from apps.wallet.admin import adjust_wallet_amounts
from apps.wallet.models import (
    Transaction,
    TransactionType,
    Wallet,
    WalletTopUpRequest,
    WalletTopUpStatus,
)
from apps.wallet.services import (
    InsufficientBalanceError,
    create_wallet_transaction,
    review_wallet_topup_request,
)


TOP_UP_MEDIA_ROOT = tempfile.mkdtemp()

class WalletTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.worker = User.objects.create_user(
            phone="03003333333",
            name="Test Worker",
            role=RoleChoices.WORKER
        )
        self.wallet = Wallet.objects.create(worker=self.worker, balance=Decimal('100.00'))

    def test_create_wallet_transaction_atomic_credit_and_debit(self):
        # Credit 50
        tx1 = create_wallet_transaction(
            wallet=self.wallet,
            amount=Decimal('50.00'),
            transaction_type=TransactionType.TOPUP,
            reference='REF-01'
        )
        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('150.00'))
        self.assertEqual(tx1.balance_after, Decimal('150.00'))

        # Debit 30
        tx2 = create_wallet_transaction(
            wallet=self.wallet,
            amount=Decimal('-30.00'),
            transaction_type=TransactionType.BID_FEE,
            reference='REF-02'
        )
        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('120.00'))
        self.assertEqual(tx2.balance_after, Decimal('120.00'))

        # Check transaction history
        self.assertEqual(Transaction.objects.filter(wallet=self.wallet).count(), 2)

    def test_insufficient_balance_prevents_overdraft(self):
        with self.assertRaises(InsufficientBalanceError):
            create_wallet_transaction(
                wallet=self.wallet,
                amount=Decimal('-200.00'),
                transaction_type=TransactionType.BID_FEE
            )
        # Balance must remain intact
        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('100.00'))

    def test_worker_wallet_api_endpoint(self):
        create_wallet_transaction(
            wallet=self.wallet,
            amount=Decimal('25.00'),
            transaction_type=TransactionType.BONUS,
            note='Welcome bonus'
        )
        self.client.force_authenticate(user=self.worker)
        res = self.client.get(reverse('wallet-detail'))
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        self.assertEqual(Decimal(res.data['wallet']['balance']), Decimal('125.00'))
        self.assertEqual(len(res.data['wallet']['transactions']), 1)


def create_topup_proof():
    file_obj = BytesIO()
    Image.new('RGB', (120, 120), color='blue').save(file_obj, 'jpeg')
    file_obj.seek(0)
    return SimpleUploadedFile(
        'transfer-proof.jpg',
        file_obj.read(),
        content_type='image/jpeg',
    )


@override_settings(MEDIA_ROOT=TOP_UP_MEDIA_ROOT)
class WalletTopUpTests(TestCase):
    @classmethod
    def tearDownClass(cls):
        super().tearDownClass()
        shutil.rmtree(TOP_UP_MEDIA_ROOT, ignore_errors=True)

    def setUp(self):
        self.client = APIClient()
        self.worker = User.objects.create_user(
            phone='03003333334',
            name='Top-up Worker',
            role=RoleChoices.WORKER,
        )
        self.admin_user = User.objects.create_superuser(
            phone='03000000002',
            password='admin123',
            name='Top-up Reviewer',
        )
        self.wallet = Wallet.objects.create(
            worker=self.worker,
            balance=Decimal('-36.00'),
        )
        self.account = PlatformAccount.objects.create(
            method=PaymentMethod.RAAST,
            account_title='Kasib Business',
            account_identifier='kasib@example.test',
        )

    def _submit_topup(self, **overrides):
        payload = {
            'amount': '50.00',
            'platform_account_id': str(self.account.pk),
            'submitted_txn_id': 'TXN-1001',
            'proof_image': create_topup_proof(),
        }
        payload.update(overrides)
        self.client.force_authenticate(user=self.worker)
        return self.client.post(
            reverse('wallet-top-ups'),
            payload,
            format='multipart',
        )

    def test_worker_submits_custom_amount_and_admin_approval_credits_once(self):
        response = self._submit_topup()

        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        topup = WalletTopUpRequest.objects.get()
        self.assertEqual(topup.status, WalletTopUpStatus.PENDING)
        self.assertEqual(topup.amount, Decimal('50.00'))
        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('-36.00'))
        self.assertFalse(Transaction.objects.filter(wallet=self.wallet).exists())

        review_wallet_topup_request(
            topup.pk,
            reviewer=self.admin_user,
            approve=True,
            note='Transfer verified.',
        )
        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('14.00'))
        self.assertEqual(
            Transaction.objects.filter(
                wallet=self.wallet,
                type=TransactionType.TOPUP,
            ).count(),
            1,
        )

        with self.assertRaises(ValidationError):
            review_wallet_topup_request(
                topup.pk,
                reviewer=self.admin_user,
                approve=True,
            )
        self.assertEqual(
            Transaction.objects.filter(
                wallet=self.wallet,
                type=TransactionType.TOPUP,
            ).count(),
            1,
        )

    def test_duplicate_transfer_id_is_rejected(self):
        first = self._submit_topup()
        self.assertEqual(first.status_code, status.HTTP_201_CREATED)

        duplicate = self._submit_topup(proof_image=create_topup_proof())
        self.assertEqual(duplicate.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertEqual(WalletTopUpRequest.objects.count(), 1)

    def test_rejected_request_does_not_change_wallet_balance(self):
        response = self._submit_topup()
        topup = WalletTopUpRequest.objects.get(pk=response.data['request']['id'])

        review_wallet_topup_request(
            topup.pk,
            reviewer=self.admin_user,
            approve=False,
            note='Receipt could not be verified.',
        )

        self.wallet.refresh_from_db()
        topup.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('-36.00'))
        self.assertEqual(topup.status, WalletTopUpStatus.REJECTED)
        self.assertFalse(Transaction.objects.filter(wallet=self.wallet).exists())

    def test_staff_custom_adjustment_records_reason_and_ledger_entry(self):
        self.wallet.balance = Decimal('100.00')
        self.wallet.save(update_fields=['balance'])
        request = Mock()
        request.POST = {
            'adjustment_amount': '-25.00',
            'adjustment_reason': 'Corrected duplicate credit.',
        }
        request.user = self.admin_user
        model_admin = Mock()

        adjust_wallet_amounts(
            model_admin,
            request,
            Wallet.objects.filter(pk=self.wallet.pk),
        )

        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('75.00'))
        adjustment = Transaction.objects.get(wallet=self.wallet)
        self.assertEqual(adjustment.type, TransactionType.ADJUSTMENT)
        self.assertEqual(adjustment.amount, Decimal('-25.00'))
        self.assertIn('Corrected duplicate credit.', adjustment.note)

    def test_staff_custom_adjustment_cannot_debit_below_zero(self):
        self.wallet.balance = Decimal('10.00')
        self.wallet.save(update_fields=['balance'])
        request = Mock()
        request.POST = {
            'adjustment_amount': '-25.00',
            'adjustment_reason': 'Debit correction.',
        }
        request.user = self.admin_user

        adjust_wallet_amounts(
            Mock(),
            request,
            Wallet.objects.filter(pk=self.wallet.pk),
        )

        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('10.00'))
        self.assertFalse(Transaction.objects.filter(wallet=self.wallet).exists())
