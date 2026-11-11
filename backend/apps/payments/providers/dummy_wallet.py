from datetime import timedelta
from django.utils import timezone
from apps.payments.models import Payment, PaymentMethod, PaymentStatus
from apps.payments.providers.base import PaymentProvider, ProviderResult


class DummyWalletProvider(PaymentProvider):
    """
    Simulated mobile wallet push provider (Easypaisa / JazzCash).
    Controlled deterministically by the payer mobile number's last 4 digits:
      - ...0000 -> fails ("Insufficient balance")
      - ...1111 -> times out ("Request expired")
      - ...2222 -> remains awaiting_approval until dev endpoint approval/failure
      - any other -> succeeds after 4 seconds (checked lazily via ready_at)
    """

    provider_type = 'wallet'
    default_next_action = 'approve_on_phone'

    def __init__(
        self,
        *,
        method_code: str,
        display_name: str,
        icon_key: str,
        helper_text: str,
    ):
        self.method_code = method_code
        self.display_name = display_name
        self.icon_key = icon_key
        self.helper_text = helper_text

    def initiate(self, payment: Payment, *, payer_mobile: str = '') -> ProviderResult:
        digits = ''.join(ch for ch in payer_mobile if ch.isdigit())
        now = timezone.now()

        if digits.endswith('0000'):
            outcome = 'fail_insufficient'
            ready_at = now + timedelta(seconds=2)
        elif digits.endswith('1111'):
            outcome = 'fail_timeout'
            ready_at = now + timedelta(seconds=3)
        elif digits.endswith('2222'):
            outcome = 'manual_wait'
            ready_at = None
        else:
            outcome = 'hold'
            ready_at = now + timedelta(seconds=4)

        return ProviderResult(
            status=PaymentStatus.AWAITING_APPROVAL,
            next_action=self.default_next_action,
            provider_txn_id=f"DUMMY-{self.method_code.upper()}-{payment.reference_code}",
            ready_at=ready_at,
            simulation_outcome=outcome,
            note=f"Simulated {self.display_name} wallet push initiated.",
        )

    def check_status(self, payment: Payment) -> ProviderResult | None:
        if payment.status != PaymentStatus.AWAITING_APPROVAL:
            return None
        if payment.ready_at is None or timezone.now() < payment.ready_at:
            return None

        if payment.simulation_outcome == 'fail_insufficient':
            return ProviderResult(
                status=PaymentStatus.FAILED,
                failure_reason='Insufficient balance',
                note='Simulated wallet push failed due to insufficient balance.',
            )
        if payment.simulation_outcome == 'fail_timeout':
            return ProviderResult(
                status=PaymentStatus.FAILED,
                failure_reason='Request expired',
                note='Simulated wallet push timed out waiting for approval.',
            )
        if payment.simulation_outcome == 'hold':
            return ProviderResult(
                status=PaymentStatus.HELD,
                provider_txn_id=payment.provider_txn_id
                or f"DUMMY-{self.method_code.upper()}-{payment.reference_code}",
                note=f"Simulated {self.display_name} wallet approval completed; funds held in escrow.",
            )
        return None

    def refund(self, payment: Payment, *, reason: str = '') -> ProviderResult:
        return ProviderResult(
            status=PaymentStatus.REFUNDED,
            provider_txn_id=f"REF-{payment.reference_code}",
            note=reason or f"Simulated {self.display_name} refund issued.",
        )


def build_easypaisa_provider() -> DummyWalletProvider:
    return DummyWalletProvider(
        method_code=PaymentMethod.EASYPAISA,
        display_name='Easypaisa',
        icon_key='wallet_easypaisa',
        helper_text='Approve simulated wallet push on your mobile number (test mode).',
    )


def build_jazzcash_provider() -> DummyWalletProvider:
    return DummyWalletProvider(
        method_code=PaymentMethod.JAZZCASH,
        display_name='JazzCash',
        icon_key='wallet_jazzcash',
        helper_text='Approve simulated wallet push on your JazzCash number (test mode).',
    )
