import secrets
import string
import uuid
from decimal import Decimal
from django.conf import settings
from django.db import models
from apps.core.validators import validate_image_file


class PaymentMethod(models.TextChoices):
    EASYPAISA = 'easypaisa', 'Easypaisa'
    JAZZCASH = 'jazzcash', 'JazzCash'
    BANK_TRANSFER = 'bank_transfer', 'Bank Transfer'
    RAAST = 'raast', 'Raast'
    CASH = 'cash', 'Cash on Completion'

    @classmethod
    def digital_methods(cls) -> set[str]:
        return {
            cls.EASYPAISA,
            cls.JAZZCASH,
            cls.BANK_TRANSFER,
            cls.RAAST,
        }


class PaymentStatus(models.TextChoices):
    INITIATED = 'initiated', 'Initiated'
    AWAITING_APPROVAL = 'awaiting_approval', 'Awaiting Approval'
    AWAITING_VERIFICATION = 'awaiting_verification', 'Awaiting Verification'
    HELD = 'held', 'Held'
    FAILED = 'failed', 'Failed'
    RELEASED = 'released', 'Released'
    REFUNDED = 'refunded', 'Refunded'
    CASH_PENDING = 'cash_pending', 'Cash Pending'
    CASH_COLLECTED = 'cash_collected', 'Cash Collected'


class Payment(models.Model):
    """Simulated marketplace payment record with escrow/ledger semantics."""

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    job = models.ForeignKey(
        'jobs.Job',
        on_delete=models.CASCADE,
        related_name='payments',
    )
    offer = models.ForeignKey(
        'offers.Offer',
        on_delete=models.CASCADE,
        related_name='payments',
    )
    customer = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='customer_payments',
    )
    worker = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='worker_payments',
    )

    amount = models.DecimalField(max_digits=12, decimal_places=2)
    platform_fee = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        default=Decimal('0.00'),
    )
    worker_payout = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        default=Decimal('0.00'),
    )

    method = models.CharField(
        max_length=25,
        choices=PaymentMethod.choices,
        db_index=True,
    )
    status = models.CharField(
        max_length=30,
        choices=PaymentStatus.choices,
        default=PaymentStatus.INITIATED,
        db_index=True,
    )

    reference_code = models.CharField(
        max_length=20,
        unique=True,
        db_index=True,
    )
    provider_txn_id = models.CharField(max_length=100, blank=True)
    payer_account = models.CharField(max_length=32, blank=True)
    proof_image = models.ImageField(
        upload_to='payments/proofs/',
        null=True,
        blank=True,
        validators=[validate_image_file],
    )
    submitted_txn_id = models.CharField(max_length=100, null=True, blank=True)
    failure_reason = models.TextField(blank=True)

    # Simulated async provider state (no raw MPIN or sensitive secrets stored)
    ready_at = models.DateTimeField(null=True, blank=True)
    simulation_outcome = models.CharField(max_length=40, blank=True)

    # Cash completion double-confirmation tracking
    cash_customer_confirmed = models.BooleanField(default=False)
    cash_worker_confirmed = models.BooleanField(default=False)

    created_at = models.DateTimeField(auto_now_add=True, db_index=True)
    updated_at = models.DateTimeField(auto_now=True)
    held_at = models.DateTimeField(null=True, blank=True)
    released_at = models.DateTimeField(null=True, blank=True)
    refunded_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        verbose_name = 'Payment'
        verbose_name_plural = 'Payments'
        ordering = ['-created_at']

    def __str__(self):
        return (
            f"{self.reference_code} | Job #{self.job_id} | "
            f"{self.method} | {self.status} | Rs. {self.amount}"
        )

    @property
    def is_digital(self) -> bool:
        return self.method in PaymentMethod.digital_methods()

    @property
    def is_terminal(self) -> bool:
        return self.status in {
            PaymentStatus.FAILED,
            PaymentStatus.RELEASED,
            PaymentStatus.REFUNDED,
            PaymentStatus.CASH_COLLECTED,
        }

    @classmethod
    def generate_reference_code(cls) -> str:
        alphabet = string.ascii_uppercase + string.digits
        for _ in range(10):
            suffix = ''.join(secrets.choice(alphabet) for _ in range(6))
            code = f"SP-{suffix}"
            if not cls.objects.filter(reference_code=code).exists():
                return code
        return f"SP-{uuid.uuid4().hex[:6].upper()}"

    @staticmethod
    def mask_account(raw_account: str) -> str:
        digits = ''.join(ch for ch in raw_account.strip() if ch.isdigit())
        if len(digits) >= 7:
            return f"{digits[:4]}****{digits[-3:]}"
        cleaned = raw_account.strip()
        if len(cleaned) <= 4:
            return cleaned
        return f"{cleaned[:2]}****{cleaned[-2:]}"


class PaymentEvent(models.Model):
    """Immutable audit trail for every payment state transition."""

    payment = models.ForeignKey(
        Payment,
        on_delete=models.CASCADE,
        related_name='events',
    )
    from_status = models.CharField(
        max_length=30,
        choices=PaymentStatus.choices,
        blank=True,
    )
    to_status = models.CharField(
        max_length=30,
        choices=PaymentStatus.choices,
    )
    actor = models.CharField(max_length=120, default='system')
    note = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        verbose_name = 'Payment Event'
        verbose_name_plural = 'Payment Events'
        ordering = ['created_at']

    def __str__(self):
        src = self.from_status or '(new)'
        return f"{self.payment.reference_code}: {src} -> {self.to_status} by {self.actor}"


class PlatformAccount(models.Model):
    """Obviously fake dummy platform account details shown for manual bank/Raast transfers."""

    method = models.CharField(
        max_length=25,
        choices=PaymentMethod.choices,
        db_index=True,
    )
    account_title = models.CharField(max_length=120)
    account_identifier = models.CharField(
        max_length=100,
        help_text='Account number, IBAN, or Raast ID (dummy data only).',
    )
    bank_name = models.CharField(max_length=120, blank=True)
    instructions = models.TextField(blank=True)
    is_active = models.BooleanField(default=True, db_index=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'Platform Account'
        verbose_name_plural = 'Platform Accounts'
        ordering = ['method', 'id']

    def __str__(self):
        return f"[{self.method}] {self.account_title} ({self.account_identifier})"
