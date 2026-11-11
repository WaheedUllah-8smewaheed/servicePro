from decimal import Decimal
from django.db import models
from django.conf import settings

class TransactionType(models.TextChoices):
    TOPUP = 'topup', 'Top-up'
    BID_FEE = 'bid_fee', 'Bid Fee'
    PAYOUT = 'payout', 'Payout'
    COMMISSION = 'commission', 'Platform Fee'
    REFUND = 'refund', 'Refund'
    BONUS = 'bonus', 'Bonus'

class Wallet(models.Model):
    """Worker balance for bidding, job payouts, and platform fees."""
    worker = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='wallet'
    )
    balance = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        default=Decimal('0.00')
    )

    class Meta:
        verbose_name = 'Wallet'
        verbose_name_plural = 'Wallets'

    def __str__(self):
        worker_name = self.worker.name or self.worker.phone
        return f"{worker_name}'s Wallet (Balance: Rs. {self.balance})"

class Transaction(models.Model):
    """Atomic ledger for all wallet credit/debit operations."""
    wallet = models.ForeignKey(
        Wallet,
        on_delete=models.CASCADE,
        related_name='transactions'
    )
    type = models.CharField(
        max_length=20,
        choices=TransactionType.choices,
        db_index=True
    )
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    balance_after = models.DecimalField(max_digits=12, decimal_places=2)
    reference = models.CharField(max_length=100, blank=True)
    note = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        verbose_name = 'Transaction'
        verbose_name_plural = 'Transactions'
        ordering = ['-created_at']

    def __str__(self):
        sign = "+" if self.amount >= 0 else ""
        return f"[{self.get_type_display()}] {sign}{self.amount} -> Bal: {self.balance_after} ({self.created_at.strftime('%Y-%m-%d %H:%M')})"
