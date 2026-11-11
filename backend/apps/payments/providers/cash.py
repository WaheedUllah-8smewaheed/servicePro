from rest_framework.exceptions import ValidationError
from apps.payments.models import Payment, PaymentMethod, PaymentStatus
from apps.payments.providers.base import PaymentProvider, ProviderResult


class CashPaymentProvider(PaymentProvider):
    """Cash on Completion provider (no upfront escrow; worker settles platform fee on completion)."""

    method_code = PaymentMethod.CASH
    display_name = 'Cash on Completion'
    provider_type = 'cash'
    icon_key = 'cash'
    helper_text = 'Pay the worker directly after job completion. No upfront payment.'
    default_next_action = 'pay_cash_to_worker'

    def initiate(self, payment: Payment, *, payer_mobile: str = '') -> ProviderResult:
        return ProviderResult(
            status=PaymentStatus.CASH_PENDING,
            next_action=self.default_next_action,
            provider_txn_id=f"CASH-{payment.reference_code}",
            note='Cash on Completion selected; worker may start immediately.',
        )

    def check_status(self, payment: Payment) -> ProviderResult | None:
        return None

    def refund(self, payment: Payment, *, reason: str = '') -> ProviderResult:
        raise ValidationError('Cash on Completion payments cannot be refunded digitally.')
