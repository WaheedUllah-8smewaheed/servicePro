from decimal import Decimal
from django.test import TestCase
from django.urls import reverse
from rest_framework import status
from rest_framework.test import APIClient

from apps.accounts.models import User, RoleChoices
from apps.wallet.models import Wallet, Transaction, TransactionType
from apps.wallet.services import create_wallet_transaction, InsufficientBalanceError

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
