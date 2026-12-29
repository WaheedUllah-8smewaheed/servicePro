from decimal import Decimal
from django.db import models
from django.conf import settings
from django.core.validators import MinValueValidator
from apps.core.validators import validate_image_file

class TransactionType(models.TextChoices):
    TOPUP = 'topup', 'Top-up'
    BID_FEE = 'bid_fee', 'Bid Fee'
    PAYOUT = 'payout', 'Payout'
    COMMISSION = 'commission', 'Platform Fee'
    REFUND = 'refund', 'Refund'
    BONUS = 'bonus', 'Bonus'
    ADJUSTMENT = 'adjustment', 'Admin Adjustment'

class WalletTopUpStatus(models.TextChoices):
    PENDING = 'pending', 'Pending review'
    APPROVED = 'approved', 'Approved'
    REJECTED = 'rejected', 'Rejected'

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

class WalletTopUpRequest(models.Model):
    """Worker-submitted proof for a wallet credit awaiting staff review."""
    wallet = models.ForeignKey(
        Wallet,
        on_delete=models.CASCADE,
        related_name='top_up_requests',
    )
    platform_account = models.ForeignKey(
        'payments.PlatformAccount',
        on_delete=models.PROTECT,
        related_name='wallet_top_up_requests',
    )
    method = models.CharField(max_length=25)
    account_title = models.CharField(max_length=120)
    account_identifier = models.CharField(max_length=100)
    amount = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        validators=[MinValueValidator(Decimal('0.01'))],
    )
    submitted_txn_id = models.CharField(max_length=100)
    proof_image = models.ImageField(
        upload_to='wallet/topups/',
        validators=[validate_image_file],
    )
    status = models.CharField(
        max_length=20,
        choices=WalletTopUpStatus.choices,
        default=WalletTopUpStatus.PENDING,
        db_index=True,
    )
    review_note = models.TextField(blank=True)
    reviewed_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        related_name='reviewed_wallet_top_ups',
        null=True,
        blank=True,
    )
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)
    reviewed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ['-created_at']
        constraints = [
            models.UniqueConstraint(
                fields=['platform_account', 'submitted_txn_id'],
                name='wallet_topup_account_txn_unique',
            ),
        ]

    def __str__(self):
        return f"Top-up #{self.pk} | {self.status} | Rs. {self.amount}"
