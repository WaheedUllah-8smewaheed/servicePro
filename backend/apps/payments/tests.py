from datetime import timedelta
from decimal import Decimal
from io import BytesIO
import shutil
import tempfile

from PIL import Image
from django.contrib.admin.sites import AdminSite
from django.contrib.messages.storage.fallback import FallbackStorage
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import RequestFactory, TestCase, override_settings
from django.urls import reverse
from django.utils import timezone
from rest_framework import status
from rest_framework.test import APIClient

from apps.accounts.models import RoleChoices, User
from apps.jobs.models import Job, JobStatus
from apps.offers.models import Offer, OfferStatus
from apps.payments.admin import (
    PaymentAdmin,
    mark_released_payments,
    refund_selected_payments,
    reject_payments,
    verify_hold_payments,
)
from apps.payments.models import (
    Payment,
    PaymentEvent,
    PaymentMethod,
    PaymentStatus,
    PlatformAccount,
)
from apps.wallet.models import Transaction, TransactionType, Wallet
from apps.workers.models import Area, Category, VerificationStatus, WorkerProfile, WorkerTier


def create_test_image(name='proof.jpg'):
    file_obj = BytesIO()
    image = Image.new('RGB', (120, 120), color='green')
    image.save(file_obj, 'jpeg')
    file_obj.seek(0)
    return SimpleUploadedFile(name, file_obj.read(), content_type='image/jpeg')


TEMP_MEDIA_ROOT = tempfile.mkdtemp()


@override_settings(
    PAYMENT_MODE='dummy',
    COMMISSION_PERCENT=Decimal('3'),
    MEDIA_ROOT=TEMP_MEDIA_ROOT,
)
class PaymentsModuleTests(TestCase):
    @classmethod
    def tearDownClass(cls):
        super().tearDownClass()
        shutil.rmtree(TEMP_MEDIA_ROOT, ignore_errors=True)
    def setUp(self):
        self.client = APIClient()
        self.customer = User.objects.create_user(
            phone='03001111111',
            name='Ali Customer',
            role=RoleChoices.CUSTOMER,
        )
        self.other_customer = User.objects.create_user(
            phone='03002222222',
            name='Other Customer',
            role=RoleChoices.CUSTOMER,
        )
        self.worker = User.objects.create_user(
            phone='03003333333',
            name='Tariq Worker',
            role=RoleChoices.WORKER,
        )
        self.other_worker = User.objects.create_user(
            phone='03004444444',
            name='Other Worker',
            role=RoleChoices.WORKER,
        )
        self.admin_user = User.objects.create_superuser(
            phone='03000000001',
            password='admin123',
            name='Admin User',
        )

        self.category = Category.objects.create(name='Plumber', slug='plumber')
        self.area = Area.objects.create(city='Islamabad', name='F-7')

        self.worker_profile = WorkerProfile.objects.create(
            user=self.worker,
            verification_status=VerificationStatus.VERIFIED,
            tier=WorkerTier.VERIFIED,
        )
        self.wallet = Wallet.objects.create(worker=self.worker, balance=Decimal('100.00'))

        self.job = Job.objects.create(
            customer=self.customer,
            category=self.category,
            area=self.area,
            title='Fix kitchen sink',
            description='Replace leaking trap',
            address_text='House 5, F-7/2',
            status=JobStatus.ACCEPTED,
        )
        self.offer = Offer.objects.create(
            job=self.job,
            worker=self.worker,
            price=Decimal('2000.00'),
            eta_text='45 mins',
            status=OfferStatus.ACCEPTED,
        )
        self.job.accepted_offer = self.offer
        self.job.save()

    def _pay_job(self, method, payer_mobile='', job=None, user=None):
        target_job = job or self.job
        self.client.force_authenticate(user=user or self.customer)
        payload = {'method': method}
        if payer_mobile:
            payload['payer_mobile'] = payer_mobile
        return self.client.post(
            reverse('job-pay', kwargs={'job_id': target_job.id}),
            payload,
            format='json',
        )

    def _advance_ready_at(self, payment_id, seconds=5):
        Payment.objects.filter(pk=payment_id).update(
            ready_at=timezone.now() - timedelta(seconds=seconds)
        )

    # ------------------------------------------------------------------
    # Discovery endpoints (methods & platform accounts)
    # ------------------------------------------------------------------
    def test_list_payment_methods_and_platform_accounts(self):
        self.client.force_authenticate(user=self.customer)

        res_methods = self.client.get(reverse('payment-methods'))
        self.assertEqual(res_methods.status_code, status.HTTP_200_OK)
        self.assertEqual(res_methods.data['payment_mode'], 'dummy')
        codes = {m['code'] for m in res_methods.data['methods']}
        self.assertEqual(
            codes,
            {'easypaisa', 'jazzcash', 'bank_transfer', 'raast', 'cash'},
        )

        # Platform accounts seeded by migration 0002
        res_all = self.client.get(reverse('payment-platform-accounts'))
        self.assertEqual(res_all.status_code, status.HTTP_200_OK)
        self.assertGreaterEqual(len(res_all.data['accounts']), 2)

        res_raast = self.client.get(
            reverse('payment-platform-accounts'),
            {'method': 'raast'},
        )
        self.assertEqual(res_raast.status_code, status.HTTP_200_OK)
        self.assertTrue(len(res_raast.data['accounts']) >= 1)
        self.assertTrue(all(a['method'] == 'raast' for a in res_raast.data['accounts']))

    # ------------------------------------------------------------------
    # Every method & magic-number scenarios
    # ------------------------------------------------------------------
    def test_easypaisa_magic_number_success_and_account_masking(self):
        res = self._pay_job(PaymentMethod.EASYPAISA, payer_mobile='03001234567')
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)
        self.assertEqual(res.data['next_action'], 'approve_on_phone')
        payment_data = res.data['payment']
        self.assertEqual(payment_data['status'], PaymentStatus.AWAITING_APPROVAL)
        self.assertEqual(payment_data['payer_account'], '0300****567')

        # Before ready_at: still awaiting_approval
        detail_before = self.client.get(
            reverse('payment-detail', kwargs={'pk': payment_data['id']})
        )
        self.assertEqual(detail_before.data['payment']['status'], PaymentStatus.AWAITING_APPROVAL)

        # Simulate 4s elapsed -> lazy poll transitions to HELD
        self._advance_ready_at(payment_data['id'])
        detail_after = self.client.get(
            reverse('payment-detail', kwargs={'pk': payment_data['id']})
        )
        self.assertEqual(detail_after.status_code, status.HTTP_200_OK)
        self.assertEqual(detail_after.data['payment']['status'], PaymentStatus.HELD)
        self.assertIsNotNone(detail_after.data['payment']['held_at'])

    def test_jazzcash_magic_0000_insufficient_balance(self):
        res = self._pay_job(PaymentMethod.JAZZCASH, payer_mobile='03019990000')
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)
        pid = res.data['payment']['id']

        self._advance_ready_at(pid)
        detail = self.client.get(reverse('payment-detail', kwargs={'pk': pid}))
        self.assertEqual(detail.data['payment']['status'], PaymentStatus.FAILED)
        self.assertEqual(detail.data['payment']['failure_reason'], 'Insufficient balance')

    def test_easypaisa_magic_1111_timeout(self):
        res = self._pay_job(PaymentMethod.EASYPAISA, payer_mobile='03005551111')
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)
        pid = res.data['payment']['id']

        self._advance_ready_at(pid)
        detail = self.client.get(reverse('payment-detail', kwargs={'pk': pid}))
        self.assertEqual(detail.data['payment']['status'], PaymentStatus.FAILED)
        self.assertEqual(detail.data['payment']['failure_reason'], 'Request expired')

    def test_wallet_magic_2222_manual_wait_and_dev_approve_fail(self):
        res = self._pay_job(PaymentMethod.JAZZCASH, payer_mobile='03005552222')
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)
        pid = res.data['payment']['id']
        self.assertIsNone(res.data['payment']['ready_at'])

        # Remains awaiting_approval on poll
        detail = self.client.get(reverse('payment-detail', kwargs={'pk': pid}))
        self.assertEqual(detail.data['payment']['status'], PaymentStatus.AWAITING_APPROVAL)

        # Dev approve transitions to HELD
        approve_res = self.client.post(
            reverse('payment-dev-approve', kwargs={'pk': pid})
        )
        self.assertEqual(approve_res.status_code, status.HTTP_200_OK)
        self.assertEqual(approve_res.data['payment']['status'], PaymentStatus.HELD)

        # New payment on another job for dev fail
        job2 = Job.objects.create(
            customer=self.customer,
            category=self.category,
            area=self.area,
            title='Job 2',
            description='Test dev fail',
            address_text='F-7',
            status=JobStatus.ACCEPTED,
        )
        offer2 = Offer.objects.create(
            job=job2, worker=self.worker, price=Decimal('1000.00'), eta_text='1h', status=OfferStatus.ACCEPTED
        )
        job2.accepted_offer = offer2
        job2.save()

        res2 = self._pay_job(PaymentMethod.EASYPAISA, payer_mobile='03005552222', job=job2)
        pid2 = res2.data['payment']['id']
        fail_res = self.client.post(
            reverse('payment-dev-fail', kwargs={'pk': pid2}),
            {'reason': 'Simulated bank rejection'},
            format='json',
        )
        self.assertEqual(fail_res.status_code, status.HTTP_200_OK)
        self.assertEqual(fail_res.data['payment']['status'], PaymentStatus.FAILED)
        self.assertEqual(fail_res.data['payment']['failure_reason'], 'Simulated bank rejection')

    def test_wallet_requires_payer_mobile(self):
        res = self._pay_job(PaymentMethod.EASYPAISA, payer_mobile='')
        self.assertEqual(res.status_code, status.HTTP_400_BAD_REQUEST)

    def test_bank_transfer_proof_upload_and_auto_verify(self):
        res = self._pay_job(PaymentMethod.BANK_TRANSFER)
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)
        self.assertEqual(res.data['next_action'], 'transfer_and_upload_proof')
        pid = res.data['payment']['id']
        self.assertEqual(res.data['payment']['status'], PaymentStatus.INITIATED)

        proof_res = self.client.post(
            reverse('payment-submit-proof', kwargs={'pk': pid}),
            {
                'proof_image': create_test_image('receipt.jpg'),
                'submitted_txn_id': 'BANK-TXN-987654',
            },
            format='multipart',
        )
        self.assertEqual(proof_res.status_code, status.HTTP_200_OK)
        self.assertEqual(proof_res.data['payment']['status'], PaymentStatus.AWAITING_VERIFICATION)
        self.assertEqual(proof_res.data['payment']['submitted_txn_id'], 'BANK-TXN-987654')

        self._advance_ready_at(pid, seconds=30)
        detail = self.client.get(reverse('payment-detail', kwargs={'pk': pid}))
        self.assertEqual(detail.data['payment']['status'], PaymentStatus.HELD)

    def test_raast_proof_txn_ending_000_rejects(self):
        res = self._pay_job(PaymentMethod.RAAST)
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)
        pid = res.data['payment']['id']

        proof_res = self.client.post(
            reverse('payment-submit-proof', kwargs={'pk': pid}),
            {
                'proof_image': create_test_image('raast.jpg'),
                'submitted_txn_id': 'RAAST-123000',
            },
            format='multipart',
        )
        self.assertEqual(proof_res.status_code, status.HTTP_200_OK)
        self.assertEqual(proof_res.data['payment']['status'], PaymentStatus.AWAITING_VERIFICATION)

        self._advance_ready_at(pid, seconds=30)
        detail = self.client.get(reverse('payment-detail', kwargs={'pk': pid}))
        self.assertEqual(detail.data['payment']['status'], PaymentStatus.FAILED)
        self.assertEqual(detail.data['payment']['failure_reason'], 'Transaction not found')

    def test_cash_payment_initiation(self):
        res = self._pay_job(PaymentMethod.CASH)
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)
        self.assertEqual(res.data['next_action'], 'pay_cash_to_worker')
        self.assertEqual(res.data['payment']['status'], PaymentStatus.CASH_PENDING)

    @override_settings(DEBUG=False, PAYMENT_MODE='live')
    def test_dev_endpoints_disabled_in_live_non_debug_mode(self):
        payment = Payment.objects.create(
            job=self.job,
            offer=self.offer,
            customer=self.customer,
            worker=self.worker,
            amount=Decimal('2000.00'),
            platform_fee=Decimal('60.00'),
            worker_payout=Decimal('1940.00'),
            method=PaymentMethod.EASYPAISA,
            status=PaymentStatus.AWAITING_APPROVAL,
            reference_code='SP-LIVE01',
        )
        self.client.force_authenticate(user=self.customer)
        r1 = self.client.post(reverse('payment-dev-approve', kwargs={'pk': payment.id}))
        r2 = self.client.post(reverse('payment-dev-fail', kwargs={'pk': payment.id}))
        self.assertEqual(r1.status_code, status.HTTP_403_FORBIDDEN)
        self.assertEqual(r2.status_code, status.HTTP_403_FORBIDDEN)

    # ------------------------------------------------------------------
    # Start-job blocking & lifecycle integration
    # ------------------------------------------------------------------
    def test_start_job_blocked_until_digital_held_or_cash_selected(self):
        start_url = reverse('job-start', kwargs={'pk': self.job.id})

        # 1. No payment at all -> blocked
        self.client.force_authenticate(user=self.worker)
        res_no_pay = self.client.post(start_url)
        self.assertEqual(res_no_pay.status_code, status.HTTP_400_BAD_REQUEST)

        # 2. Digital payment INITIATED (bank_transfer before proof) -> blocked
        pay_res = self._pay_job(PaymentMethod.BANK_TRANSFER)
        pid = pay_res.data['payment']['id']
        self.client.force_authenticate(user=self.worker)
        res_init = self.client.post(start_url)
        self.assertEqual(res_init.status_code, status.HTTP_400_BAD_REQUEST)

        # 3. Proof submitted -> AWAITING_VERIFICATION -> still blocked before ready_at
        self.client.force_authenticate(user=self.customer)
        self.client.post(
            reverse('payment-submit-proof', kwargs={'pk': pid}),
            {'proof_image': create_test_image(), 'submitted_txn_id': 'BANK-999111'},
            format='multipart',
        )
        self.client.force_authenticate(user=self.worker)
        res_verifying = self.client.post(start_url)
        self.assertEqual(res_verifying.status_code, status.HTTP_400_BAD_REQUEST)

        # 4. Once ready_at passes, start_job lazily syncs to HELD and succeeds!
        self._advance_ready_at(pid, seconds=30)
        res_held = self.client.post(start_url)
        self.assertEqual(res_held.status_code, status.HTTP_200_OK)
        self.job.refresh_from_db()
        self.assertEqual(self.job.status, JobStatus.IN_PROGRESS)
        self.assertEqual(res_held.data['payment_status'], PaymentStatus.HELD)

    def test_start_job_allowed_immediately_when_cash_selected(self):
        self._pay_job(PaymentMethod.CASH)
        self.client.force_authenticate(user=self.worker)
        res = self.client.post(reverse('job-start', kwargs={'pk': self.job.id}))
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        self.assertEqual(res.data['payment_status'], PaymentStatus.CASH_PENDING)

    # ------------------------------------------------------------------
    # Digital escrow release math
    # ------------------------------------------------------------------
    def test_digital_completion_release_math_and_wallet_transactions(self):
        # Use non-round offer price 1555.00 -> 3% fee = 46.65, payout = 1508.35
        self.offer.price = Decimal('1555.00')
        self.offer.save()

        pay_res = self._pay_job(PaymentMethod.EASYPAISA, payer_mobile='03005552222')
        pid = pay_res.data['payment']['id']
        self.client.post(reverse('payment-dev-approve', kwargs={'pk': pid}))

        self.client.force_authenticate(user=self.worker)
        self.assertEqual(
            self.client.post(reverse('job-start', kwargs={'pk': self.job.id})).status_code,
            status.HTTP_200_OK,
        )

        self.client.force_authenticate(user=self.customer)
        comp_res = self.client.post(reverse('job-complete', kwargs={'pk': self.job.id}))
        self.assertEqual(comp_res.status_code, status.HTTP_200_OK)
        self.assertEqual(comp_res.data['payment_status'], PaymentStatus.RELEASED)
        self.assertEqual(comp_res.data['platform_fee_deducted'], '46.65')
        self.assertEqual(comp_res.data['worker_payout'], '1508.35')

        payment = Payment.objects.get(pk=pid)
        self.assertEqual(payment.status, PaymentStatus.RELEASED)
        self.assertIsNotNone(payment.released_at)
        self.assertEqual(payment.platform_fee, Decimal('46.65'))
        self.assertEqual(payment.worker_payout, Decimal('1508.35'))

        # Wallet started at 100.00 -> +1555.00 PAYOUT - 46.65 COMMISSION = 1608.35
        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('1608.35'))

        payout_tx = Transaction.objects.get(
            wallet=self.wallet,
            type=TransactionType.PAYOUT,
            reference=payment.reference_code,
        )
        comm_tx = Transaction.objects.get(
            wallet=self.wallet,
            type=TransactionType.COMMISSION,
            reference=payment.reference_code,
        )
        self.assertEqual(payout_tx.amount, Decimal('1555.00'))
        self.assertEqual(comm_tx.amount, Decimal('-46.65'))

        self.worker_profile.refresh_from_db()
        self.assertEqual(self.worker_profile.jobs_completed, 1)

    # ------------------------------------------------------------------
    # Cash double-confirmation & commission (including negative balance)
    # ------------------------------------------------------------------
    def test_cash_double_confirmation_worker_first_then_customer_allows_negative_wallet(self):
        # Start wallet with only Rs. 10.00; 3% of 2000 = 60.00 -> balance becomes -50.00
        self.wallet.balance = Decimal('10.00')
        self.wallet.save()

        pay_res = self._pay_job(PaymentMethod.CASH)
        pid = pay_res.data['payment']['id']

        self.client.force_authenticate(user=self.worker)
        self.assertEqual(
            self.client.post(reverse('job-start', kwargs={'pk': self.job.id})).status_code,
            status.HTTP_200_OK,
        )

        # Worker confirms cash receipt while job in progress -> no commission deducted yet
        wc_res = self.client.post(
            reverse('job-cash-worker-confirm', kwargs={'job_id': self.job.id})
        )
        self.assertEqual(wc_res.status_code, status.HTTP_200_OK)
        self.assertEqual(wc_res.data['payment']['status'], PaymentStatus.CASH_PENDING)
        self.assertTrue(wc_res.data['payment']['cash_worker_confirmed'])
        self.assertFalse(wc_res.data['payment']['cash_customer_confirmed'])
        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('10.00'))

        # Customer completes job -> settles cash and deducts commission
        self.client.force_authenticate(user=self.customer)
        comp_res = self.client.post(reverse('job-complete', kwargs={'pk': self.job.id}))
        self.assertEqual(comp_res.status_code, status.HTTP_200_OK)
        self.assertEqual(comp_res.data['payment_status'], PaymentStatus.CASH_COLLECTED)
        self.assertEqual(comp_res.data['commission_deducted'], '60.00')

        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('-50.00'))
        self.assertEqual(
            Transaction.objects.filter(wallet=self.wallet, type=TransactionType.COMMISSION).count(),
            1,
        )

        # Idempotency: worker confirming again does NOT double-charge commission
        self.client.force_authenticate(user=self.worker)
        wc_again = self.client.post(
            reverse('job-cash-worker-confirm', kwargs={'job_id': self.job.id})
        )
        self.assertEqual(wc_again.status_code, status.HTTP_200_OK)
        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('-50.00'))
        self.assertEqual(
            Transaction.objects.filter(wallet=self.wallet, type=TransactionType.COMMISSION).count(),
            1,
        )
        self.assertEqual(Payment.objects.get(pk=pid).status, PaymentStatus.CASH_COLLECTED)

    # ------------------------------------------------------------------
    # Cancel + Refund + Retry
    # ------------------------------------------------------------------
    def test_cancel_held_payment_refunds_and_allows_retry(self):
        pay_res = self._pay_job(PaymentMethod.EASYPAISA, payer_mobile='03005552222')
        pid = pay_res.data['payment']['id']
        self.client.post(reverse('payment-dev-approve', kwargs={'pk': pid}))

        # Duplicate active payment is blocked
        dup_res = self._pay_job(PaymentMethod.CASH)
        self.assertEqual(dup_res.status_code, status.HTTP_400_BAD_REQUEST)

        # Customer cancels HELD payment -> REFUNDED
        cancel_res = self.client.post(
            reverse('payment-cancel', kwargs={'pk': pid}),
            {'reason': 'Switching to cash'},
            format='json',
        )
        self.assertEqual(cancel_res.status_code, status.HTTP_200_OK)
        self.assertEqual(cancel_res.data['payment']['status'], PaymentStatus.REFUNDED)
        self.assertIsNotNone(cancel_res.data['payment']['refunded_at'])

        # Can now initiate a new payment on the same job
        retry_res = self._pay_job(PaymentMethod.CASH)
        self.assertEqual(retry_res.status_code, status.HTTP_201_CREATED)
        self.assertEqual(retry_res.data['payment']['status'], PaymentStatus.CASH_PENDING)

    def test_cancel_job_with_held_payment_automatically_refunds(self):
        pay_res = self._pay_job(PaymentMethod.JAZZCASH, payer_mobile='03005552222')
        pid = pay_res.data['payment']['id']
        self.client.post(reverse('payment-dev-approve', kwargs={'pk': pid}))

        cancel_job_res = self.client.post(reverse('job-cancel', kwargs={'pk': self.job.id}))
        self.assertEqual(cancel_job_res.status_code, status.HTTP_200_OK)
        self.assertEqual(cancel_job_res.data['status'], JobStatus.CANCELLED)
        self.assertEqual(cancel_job_res.data['payment_status'], PaymentStatus.REFUNDED)

        payment = Payment.objects.get(pk=pid)
        self.assertEqual(payment.status, PaymentStatus.REFUNDED)
        self.assertTrue(
            PaymentEvent.objects.filter(payment=payment, to_status=PaymentStatus.REFUNDED).exists()
        )

    def test_cancel_payment_blocked_after_job_started(self):
        pay_res = self._pay_job(PaymentMethod.EASYPAISA, payer_mobile='03005552222')
        pid = pay_res.data['payment']['id']
        self.client.post(reverse('payment-dev-approve', kwargs={'pk': pid}))

        self.client.force_authenticate(user=self.worker)
        self.client.post(reverse('job-start', kwargs={'pk': self.job.id}))

        self.client.force_authenticate(user=self.customer)
        res = self.client.post(reverse('payment-cancel', kwargs={'pk': pid}))
        self.assertEqual(res.status_code, status.HTTP_400_BAD_REQUEST)

    # ------------------------------------------------------------------
    # Permissions & payments/mine
    # ------------------------------------------------------------------
    def test_permissions_and_payments_mine(self):
        # Unauthenticated
        self.client.force_authenticate(user=None)
        self.assertEqual(self.client.get(reverse('payment-methods')).status_code, status.HTTP_401_UNAUTHORIZED)
        self.assertEqual(
            self.client.post(reverse('job-pay', kwargs={'job_id': self.job.id}), {'method': 'cash'}).status_code,
            status.HTTP_401_UNAUTHORIZED,
        )

        # Worker or other customer cannot initiate payment for customer's job
        for bad_user in [self.worker, self.other_customer]:
            self.client.force_authenticate(user=bad_user)
            res = self.client.post(
                reverse('job-pay', kwargs={'job_id': self.job.id}),
                {'method': 'cash'},
                format='json',
            )
            self.assertEqual(res.status_code, status.HTTP_403_FORBIDDEN)

        # Customer initiates bank transfer
        pay_res = self._pay_job(PaymentMethod.BANK_TRANSFER)
        pid = pay_res.data['payment']['id']

        # Other customer / worker cannot submit proof or cancel
        for bad_user in [self.worker, self.other_customer]:
            self.client.force_authenticate(user=bad_user)
            proof_res = self.client.post(
                reverse('payment-submit-proof', kwargs={'pk': pid}),
                {'proof_image': create_test_image(), 'submitted_txn_id': 'TXN-123'},
                format='multipart',
            )
            self.assertEqual(proof_res.status_code, status.HTTP_403_FORBIDDEN)

            cancel_res = self.client.post(reverse('payment-cancel', kwargs={'pk': pid}))
            self.assertEqual(cancel_res.status_code, status.HTTP_403_FORBIDDEN)

        # Unrelated users cannot view detail or trigger dev endpoints
        for unrelated in [self.other_customer, self.other_worker]:
            self.client.force_authenticate(user=unrelated)
            self.assertEqual(
                self.client.get(reverse('payment-detail', kwargs={'pk': pid})).status_code,
                status.HTTP_403_FORBIDDEN,
            )
            self.assertEqual(
                self.client.post(reverse('payment-dev-approve', kwargs={'pk': pid})).status_code,
                status.HTTP_403_FORBIDDEN,
            )
            self.assertEqual(
                self.client.post(reverse('payment-dev-fail', kwargs={'pk': pid})).status_code,
                status.HTTP_403_FORBIDDEN,
            )

        # Assigned worker CAN view payment detail and see it in payments/mine
        self.client.force_authenticate(user=self.worker)
        self.assertEqual(
            self.client.get(reverse('payment-detail', kwargs={'pk': pid})).status_code,
            status.HTTP_200_OK,
        )
        mine_worker = self.client.get(reverse('payment-mine'))
        self.assertEqual(mine_worker.status_code, status.HTTP_200_OK)
        self.assertEqual(mine_worker.data['count'], 1)
        self.assertEqual(mine_worker.data['results'][0]['id'], pid)

        # Unrelated user sees 0 in payments/mine
        self.client.force_authenticate(user=self.other_worker)
        mine_other = self.client.get(reverse('payment-mine'))
        self.assertEqual(mine_other.status_code, status.HTTP_200_OK)
        self.assertEqual(mine_other.data['count'], 0)

        # Customer or wrong worker cannot call cash worker-confirm
        cash_job = Job.objects.create(
            customer=self.customer,
            category=self.category,
            area=self.area,
            title='Cash Job',
            description='Cash perm test',
            address_text='F-7',
            status=JobStatus.ACCEPTED,
        )
        cash_offer = Offer.objects.create(
            job=cash_job, worker=self.worker, price=Decimal('1000.00'), eta_text='1h', status=OfferStatus.ACCEPTED
        )
        cash_job.accepted_offer = cash_offer
        cash_job.save()
        self._pay_job(PaymentMethod.CASH, job=cash_job)
        self.client.force_authenticate(user=self.worker)
        self.client.post(reverse('job-start', kwargs={'pk': cash_job.id}))

        for bad_user in [self.customer, self.other_worker]:
            self.client.force_authenticate(user=bad_user)
            res = self.client.post(
                reverse('job-cash-worker-confirm', kwargs={'job_id': cash_job.id})
            )
            self.assertEqual(res.status_code, status.HTTP_403_FORBIDDEN)

    # ------------------------------------------------------------------
    # Admin actions & proof image preview
    # ------------------------------------------------------------------
    def _make_admin_request(self):
        factory = RequestFactory()
        req = factory.post('/admin/payments/payment/')
        req.user = self.admin_user
        setattr(req, 'session', 'session')
        setattr(req, '_messages', FallbackStorage(req))
        return req

    def test_admin_actions_and_proof_preview(self):
        admin_obj = PaymentAdmin(Payment, AdminSite())
        req = self._make_admin_request()

        # Proof preview without image
        p1 = Payment.objects.create(
            job=self.job,
            offer=self.offer,
            customer=self.customer,
            worker=self.worker,
            amount=Decimal('2000.00'),
            platform_fee=Decimal('60.00'),
            worker_payout=Decimal('1940.00'),
            method=PaymentMethod.BANK_TRANSFER,
            status=PaymentStatus.AWAITING_VERIFICATION,
            reference_code='SP-ADM001',
            proof_image=create_test_image('adm_proof.jpg'),
            submitted_txn_id='ADM-TXN-1',
        )
        preview_html = admin_obj.proof_image_preview(p1)
        self.assertIn('<img src=', preview_html)

        # Verify/Hold action
        verify_hold_payments(admin_obj, req, Payment.objects.filter(pk=p1.pk))
        p1.refresh_from_db()
        self.assertEqual(p1.status, PaymentStatus.HELD)

        # Mark released action -> credits worker wallet
        mark_released_payments(admin_obj, req, Payment.objects.filter(pk=p1.pk))
        p1.refresh_from_db()
        self.assertEqual(p1.status, PaymentStatus.RELEASED)
        self.wallet.refresh_from_db()
        self.assertEqual(self.wallet.balance, Decimal('2040.00'))

        # Reject action on pending payment
        p2 = Payment.objects.create(
            job=self.job,
            offer=self.offer,
            customer=self.customer,
            worker=self.worker,
            amount=Decimal('2000.00'),
            platform_fee=Decimal('60.00'),
            worker_payout=Decimal('1940.00'),
            method=PaymentMethod.RAAST,
            status=PaymentStatus.AWAITING_VERIFICATION,
            reference_code='SP-ADM002',
        )
        reject_payments(admin_obj, req, Payment.objects.filter(pk=p2.pk))
        p2.refresh_from_db()
        self.assertEqual(p2.status, PaymentStatus.FAILED)

        # Refund action on held payment
        p3 = Payment.objects.create(
            job=self.job,
            offer=self.offer,
            customer=self.customer,
            worker=self.worker,
            amount=Decimal('2000.00'),
            platform_fee=Decimal('60.00'),
            worker_payout=Decimal('1940.00'),
            method=PaymentMethod.EASYPAISA,
            status=PaymentStatus.HELD,
            reference_code='SP-ADM003',
        )
        refund_selected_payments(admin_obj, req, Payment.objects.filter(pk=p3.pk))
        p3.refresh_from_db()
        self.assertEqual(p3.status, PaymentStatus.REFUNDED)
        self.assertIsNotNone(PlatformAccount.objects.first())
