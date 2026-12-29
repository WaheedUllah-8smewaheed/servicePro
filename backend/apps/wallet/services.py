from decimal import Decimal
from django.db import transaction
from django.utils import timezone
from rest_framework.exceptions import ValidationError
from apps.wallet.models import (
    Wallet,
    Transaction,
    TransactionType,
    WalletTopUpRequest,
    WalletTopUpStatus,
)

class InsufficientBalanceError(ValidationError):
    pass

@transaction.atomic
def create_wallet_transaction(
    wallet: Wallet,
    amount: Decimal,
    transaction_type: str,
    reference: str = "",
    note: str = "",
    allow_negative: bool = False
) -> Transaction:
    """
    Atomically adjusts a worker's wallet balance and records an immutable Transaction entry.
    Locks the wallet row via select_for_update() to prevent concurrent race conditions.
    """
    amount_decimal = Decimal(str(amount))

    # Lock wallet record in this transaction
    locked_wallet = Wallet.objects.select_for_update().get(pk=wallet.pk)

    new_balance = locked_wallet.balance + amount_decimal

    if not allow_negative and new_balance < Decimal('0.00'):
        raise InsufficientBalanceError(
            f"Insufficient wallet credits. Action requires {abs(amount_decimal)} credits, "
            f"but current balance is {locked_wallet.balance} credits. Please top up your wallet."
        )

    locked_wallet.balance = new_balance
    locked_wallet.save(update_fields=['balance'])

    tx = Transaction.objects.create(
        wallet=locked_wallet,
        type=transaction_type,
        amount=amount_decimal,
        balance_after=new_balance,
        reference=reference,
        note=note,
    )

    return tx

@transaction.atomic
def review_wallet_topup_request(
    request_id: int,
    *,
    reviewer,
    approve: bool,
    note: str = '',
) -> WalletTopUpRequest:
    """Review a top-up once and credit its wallet atomically when approved."""
    topup = WalletTopUpRequest.objects.select_for_update().select_related(
        'wallet',
    ).get(pk=request_id)
    if topup.status != WalletTopUpStatus.PENDING:
        raise ValidationError('This top-up request has already been reviewed.')

    cleaned_note = note.strip()
    if not approve and not cleaned_note:
        raise ValidationError('A reason is required when rejecting a top-up request.')

    if approve:
        create_wallet_transaction(
            wallet=topup.wallet,
            amount=topup.amount,
            transaction_type=TransactionType.TOPUP,
            reference=f"WALLET-TOPUP-{topup.pk}",
            note=f"Top-up approved. Transfer ID: {topup.submitted_txn_id}",
            allow_negative=True,
        )
        topup.status = WalletTopUpStatus.APPROVED
    else:
        topup.status = WalletTopUpStatus.REJECTED

    topup.review_note = cleaned_note
    topup.reviewed_by = reviewer
    topup.reviewed_at = timezone.now()
    topup.save(update_fields=[
        'status',
        'review_note',
        'reviewed_by',
        'reviewed_at',
    ])
    return topup
