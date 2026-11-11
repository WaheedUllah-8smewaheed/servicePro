from decimal import Decimal, ROUND_HALF_UP
from django.conf import settings
from django.db import transaction
from django.utils import timezone
from rest_framework.exceptions import ValidationError

from apps.payments.models import (
    Payment,
    PaymentEvent,
    PaymentMethod,
    PaymentStatus,
    PlatformAccount,
)
from apps.payments.providers.dummy_bank import DummyManualBankProvider
from apps.payments.providers.registry import get_provider
from apps.wallet.models import TransactionType, Wallet
from apps.wallet.services import create_wallet_transaction


ALLOWED_PAYMENT_TRANSITIONS: dict[str, set[str]] = {
    PaymentStatus.INITIATED: {
        PaymentStatus.AWAITING_APPROVAL,
        PaymentStatus.AWAITING_VERIFICATION,
        PaymentStatus.HELD,
        PaymentStatus.FAILED,
        PaymentStatus.CASH_PENDING,
    },
    PaymentStatus.AWAITING_APPROVAL: {
        PaymentStatus.HELD,
        PaymentStatus.FAILED,
    },
    PaymentStatus.AWAITING_VERIFICATION: {
        PaymentStatus.HELD,
        PaymentStatus.FAILED,
    },
    PaymentStatus.HELD: {
        PaymentStatus.RELEASED,
        PaymentStatus.REFUNDED,
    },
    PaymentStatus.FAILED: set(),
    PaymentStatus.RELEASED: set(),
    PaymentStatus.REFUNDED: set(),
    PaymentStatus.CASH_PENDING: {
        PaymentStatus.CASH_COLLECTED,
    },
    PaymentStatus.CASH_COLLECTED: set(),
}

ACTIVE_PAYMENT_STATUSES = {
    PaymentStatus.INITIATED,
    PaymentStatus.AWAITING_APPROVAL,
    PaymentStatus.AWAITING_VERIFICATION,
    PaymentStatus.HELD,
    PaymentStatus.RELEASED,
    PaymentStatus.CASH_PENDING,
    PaymentStatus.CASH_COLLECTED,
}


def compute_payment_amounts(amount: Decimal) -> tuple[Decimal, Decimal]:
    """
    Computes (platform_fee, worker_payout) rounded to 2 decimal places using
    settings.COMMISSION_PERCENT.
    """
    total = Decimal(str(amount)).quantize(Decimal('0.01'), rounding=ROUND_HALF_UP)
    commission_percent = Decimal(str(getattr(settings, 'COMMISSION_PERCENT', '3')))
    platform_fee = (
        (total * commission_percent) / Decimal('100')
    ).quantize(Decimal('0.01'), rounding=ROUND_HALF_UP)
    worker_payout = (total - platform_fee).quantize(
        Decimal('0.01'), rounding=ROUND_HALF_UP
    )
    return platform_fee, worker_payout


@transaction.atomic
def transition_payment_status(
    payment: Payment,
    target_status: str,
    *,
    actor: str = 'system',
    note: str = '',
    failure_reason: str = '',
    provider_txn_id: str = '',
    ready_at=None,
    clear_ready_at: bool = False,
    simulation_outcome: str | None = None,
) -> Payment:
    """
    Centralized, atomic state machine transition for Payment.
    Locks the Payment row, validates the transition, updates timestamps,
    and writes an immutable PaymentEvent audit entry.
    """
    locked = Payment.objects.select_for_update().get(pk=payment.pk)
    current_status = locked.status

    if current_status == target_status:
        return locked

    allowed = ALLOWED_PAYMENT_TRANSITIONS.get(current_status, set())
    if target_status not in allowed:
        raise ValidationError(
            f"Invalid payment transition from '{current_status}' to '{target_status}' "
            f"for reference {locked.reference_code}."
        )

    now = timezone.now()
    locked.status = target_status
    update_fields = ['status', 'updated_at']

    if failure_reason:
        locked.failure_reason = failure_reason
        update_fields.append('failure_reason')

    if provider_txn_id:
        locked.provider_txn_id = provider_txn_id
        update_fields.append('provider_txn_id')

    if clear_ready_at:
        locked.ready_at = None
        update_fields.append('ready_at')
    elif ready_at is not None:
        locked.ready_at = ready_at
        update_fields.append('ready_at')

    if simulation_outcome is not None:
        locked.simulation_outcome = simulation_outcome
        update_fields.append('simulation_outcome')

    if target_status == PaymentStatus.HELD and locked.held_at is None:
        locked.held_at = now
        update_fields.append('held_at')
    elif target_status == PaymentStatus.RELEASED and locked.released_at is None:
        locked.released_at = now
        update_fields.append('released_at')
    elif target_status == PaymentStatus.REFUNDED and locked.refunded_at is None:
        locked.refunded_at = now
        update_fields.append('refunded_at')

    locked.save(update_fields=update_fields)

    PaymentEvent.objects.create(
        payment=locked,
        from_status=current_status,
        to_status=target_status,
        actor=actor,
        note=note,
    )

    return locked


@transaction.atomic
def initiate_payment_for_job(
    *,
    job,
    method: str,
    payer_mobile: str = '',
    actor: str = 'customer',
) -> tuple[Payment, str]:
    """
    Creates and initiates a simulated Payment for an accepted job's accepted offer.
    Returns (payment, next_action).
    """
    if not job.accepted_offer:
        raise ValidationError('Cannot initiate payment for a job without an accepted offer.')

    existing_active = (
        Payment.objects.select_for_update()
        .filter(job=job, status__in=ACTIVE_PAYMENT_STATUSES)
        .first()
    )
    if existing_active:
        raise ValidationError(
            f"An active payment ({existing_active.reference_code}, status: "
            f"'{existing_active.status}') already exists for Job #{job.id}."
        )

    provider = get_provider(method)
    if provider.provider_type == 'wallet' and not payer_mobile.strip():
        raise ValidationError(
            f"Payer mobile number is required for {provider.display_name}."
        )

    amount = Decimal(str(job.accepted_offer.price)).quantize(
        Decimal('0.01'), rounding=ROUND_HALF_UP
    )
    platform_fee, worker_payout = compute_payment_amounts(amount)
    masked_account = (
        Payment.mask_account(payer_mobile) if payer_mobile.strip() else ''
    )

    payment = Payment.objects.create(
        job=job,
        offer=job.accepted_offer,
        customer=job.customer,
        worker=job.accepted_offer.worker,
        amount=amount,
        platform_fee=platform_fee,
        worker_payout=worker_payout,
        method=method,
        status=PaymentStatus.INITIATED,
        reference_code=Payment.generate_reference_code(),
        payer_account=masked_account,
    )

    PaymentEvent.objects.create(
        payment=payment,
        from_status='',
        to_status=PaymentStatus.INITIATED,
        actor=actor,
        note=f"Payment created via {provider.display_name} for Job #{job.id}.",
    )

    result = provider.initiate(payment, payer_mobile=payer_mobile)

    if result.status == PaymentStatus.INITIATED:
        if result.provider_txn_id:
            payment.provider_txn_id = result.provider_txn_id
            payment.save(update_fields=['provider_txn_id', 'updated_at'])
    else:
        payment = transition_payment_status(
            payment,
            result.status,
            actor='system',
            note=result.note,
            failure_reason=result.failure_reason,
            provider_txn_id=result.provider_txn_id,
            ready_at=result.ready_at,
            simulation_outcome=result.simulation_outcome,
        )

    return payment, (result.next_action or provider.default_next_action)


@transaction.atomic
def submit_manual_proof(
    *,
    payment: Payment,
    proof_image,
    submitted_txn_id: str,
    actor: str,
) -> Payment:
    """Attaches manual bank/Raast transfer proof and transitions to awaiting_verification."""
    locked = Payment.objects.select_for_update().get(pk=payment.pk)
    if locked.method not in {PaymentMethod.BANK_TRANSFER, PaymentMethod.RAAST}:
        raise ValidationError('Proof upload is only valid for bank transfer or Raast payments.')
    if locked.status != PaymentStatus.INITIATED:
        raise ValidationError(
            f"Cannot submit proof when payment status is '{locked.status}'."
        )

    provider = get_provider(locked.method)
    if not isinstance(provider, DummyManualBankProvider):
        raise ValidationError('Configured provider does not support manual proof submission.')

    cleaned_txn = submitted_txn_id.strip()
    if not cleaned_txn:
        raise ValidationError('Transaction ID is required when submitting transfer proof.')

    locked.proof_image = proof_image
    locked.submitted_txn_id = cleaned_txn
    locked.save(update_fields=['proof_image', 'submitted_txn_id', 'updated_at'])

    result = provider.prepare_proof_verification(submitted_txn_id=cleaned_txn)
    return transition_payment_status(
        locked,
        result.status,
        actor=actor,
        note=result.note,
        ready_at=result.ready_at,
        simulation_outcome=result.simulation_outcome,
    )


@transaction.atomic
def sync_payment_status(payment: Payment) -> Payment:
    """Polls provider if payment is pending async simulation and applies any state change."""
    locked = Payment.objects.select_for_update().get(pk=payment.pk)
    if locked.status not in {
        PaymentStatus.AWAITING_APPROVAL,
        PaymentStatus.AWAITING_VERIFICATION,
    }:
        return locked

    provider = get_provider(locked.method)
    result = provider.check_status(locked)
    if result is None:
        return locked

    return transition_payment_status(
        locked,
        result.status,
        actor='system',
        note=result.note,
        failure_reason=result.failure_reason,
        provider_txn_id=result.provider_txn_id,
        clear_ready_at=True,
    )


@transaction.atomic
def release_escrow_payment(payment: Payment, *, actor: str = 'system') -> Payment:
    """
    Releases a HELD digital payment to the worker on completion:
    - Transitions payment -> RELEASED
    - Records gross job earnings (TransactionType.PAYOUT: +amount)
    - Records platform fee deduction (TransactionType.COMMISSION: -platform_fee)
    Net wallet balance increase equals worker_payout (amount - platform_fee).
    """
    locked = Payment.objects.select_for_update().get(pk=payment.pk)
    released = transition_payment_status(
        locked,
        PaymentStatus.RELEASED,
        actor=actor,
        note=(
            f"Escrow released for Job #{locked.job_id}: "
            f"gross Rs. {locked.amount}, platform fee Rs. {locked.platform_fee}, "
            f"worker payout Rs. {locked.worker_payout}."
        ),
    )

    wallet, _ = Wallet.objects.get_or_create(worker=released.worker)
    create_wallet_transaction(
        wallet=wallet,
        amount=released.amount,
        transaction_type=TransactionType.PAYOUT,
        reference=released.reference_code,
        note=(
            f"Job #{released.job_id} earnings ({released.get_method_display()}, "
            f"net payout Rs. {released.worker_payout})"
        ),
    )
    if released.platform_fee > Decimal('0.00'):
        create_wallet_transaction(
            wallet=wallet,
            amount=-released.platform_fee,
            transaction_type=TransactionType.COMMISSION,
            reference=released.reference_code,
            note=(
                f"Platform fee ({settings.COMMISSION_PERCENT}%) for Job #{released.job_id}"
            ),
            allow_negative=True,
        )
    return released


@transaction.atomic
def refund_payment(payment: Payment, *, actor: str, reason: str = '') -> Payment:
    """Refunds a HELD digital payment back to the customer and records an audit event."""
    locked = Payment.objects.select_for_update().get(pk=payment.pk)
    if locked.status != PaymentStatus.HELD:
        raise ValidationError(
            f"Only held payments can be refunded (current status: '{locked.status}')."
        )
    provider = get_provider(locked.method)
    result = provider.refund(locked, reason=reason)
    return transition_payment_status(
        locked,
        result.status,
        actor=actor,
        note=result.note,
        provider_txn_id=result.provider_txn_id,
    )


@transaction.atomic
def settle_cash_payment(
    payment: Payment,
    *,
    by_customer: bool = False,
    by_worker: bool = False,
    actor: str = 'system',
) -> Payment:
    """
    Tracks double-confirmation for Cash on Completion payments.
    Once both customer and worker have confirmed cash receipt, transitions payment
    to CASH_COLLECTED and deducts platform_fee (TransactionType.COMMISSION) from
    the worker's wallet (allowing negative balance so the worker settles before next offer).
    """
    locked = Payment.objects.select_for_update().get(pk=payment.pk)
    if locked.method != PaymentMethod.CASH:
        raise ValidationError('Cash settlement is only valid for Cash on Completion payments.')
    if locked.status == PaymentStatus.CASH_COLLECTED:
        return locked

    update_fields = ['updated_at']
    if by_customer and not locked.cash_customer_confirmed:
        locked.cash_customer_confirmed = True
        update_fields.append('cash_customer_confirmed')
    if by_worker and not locked.cash_worker_confirmed:
        locked.cash_worker_confirmed = True
        update_fields.append('cash_worker_confirmed')

    if len(update_fields) > 1:
        locked.save(update_fields=update_fields)

    if locked.cash_customer_confirmed and locked.cash_worker_confirmed:
        settled = transition_payment_status(
            locked,
            PaymentStatus.CASH_COLLECTED,
            actor=actor,
            note=(
                f"Cash collected (Rs. {locked.amount}) confirmed by customer and worker; "
                f"deducting platform fee Rs. {locked.platform_fee}."
            ),
        )
        if settled.platform_fee > Decimal('0.00'):
            wallet, _ = Wallet.objects.get_or_create(worker=settled.worker)
            create_wallet_transaction(
                wallet=wallet,
                amount=-settled.platform_fee,
                transaction_type=TransactionType.COMMISSION,
                reference=settled.reference_code,
                note=(
                    f"Platform fee ({settings.COMMISSION_PERCENT}%) for Cash Job "
                    f"#{settled.job_id} (Amount: Rs. {settled.amount})"
                ),
                allow_negative=True,
            )
        return settled

    return locked


def ensure_default_platform_accounts() -> None:
    """Seeds obviously fake PlatformAccount rows for bank_transfer and raast if missing."""
    defaults = [
        {
            'method': PaymentMethod.BANK_TRANSFER,
            'account_title': 'ServiceHub Demo Escrow Pvt Ltd',
            'account_identifier': 'PK00DUMM0000000000000000',
            'bank_name': 'Demo National Bank (Test Only)',
            'instructions': (
                'DEMO ONLY: Copy this dummy IBAN, include your ServiceHub reference code '
                '(e.g. SH-XXXXXX) in remarks, and upload a screenshot + TXN ID. '
                'Tip: TXN ending with 000 simulates rejection.'
            ),
        },
        {
            'method': PaymentMethod.RAAST,
            'account_title': 'ServiceHub Demo Raast',
            'account_identifier': '03000000000',
            'bank_name': 'Raast Instant (Test Only)',
            'instructions': (
                'DEMO ONLY: Send to dummy Raast ID 03000000000 with your reference code, '
                'then upload proof + TXN ID. Tip: TXN ending with 000 simulates rejection.'
            ),
        },
    ]
    for item in defaults:
        PlatformAccount.objects.get_or_create(
            method=item['method'],
            account_identifier=item['account_identifier'],
            defaults={
                'account_title': item['account_title'],
                'bank_name': item['bank_name'],
                'instructions': item['instructions'],
                'is_active': True,
            },
        )
