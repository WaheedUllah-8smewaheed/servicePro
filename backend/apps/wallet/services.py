from decimal import Decimal
from django.db import transaction
from rest_framework.exceptions import ValidationError
from apps.wallet.models import Wallet, Transaction, TransactionType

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
