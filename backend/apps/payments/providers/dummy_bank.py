from datetime import timedelta
from django.conf import settings
from django.utils import timezone
from apps.payments.models import Payment, PaymentMethod, PaymentStatus
from apps.payments.providers.base import PaymentProvider, ProviderResult


class DummyManualBankProvider(PaymentProvider):
    """
    Simulated manual bank transfer & Raast provider.
    After proof submission, auto-verifies after DUMMY_VERIFY_DELAY_SECONDS unless
    submitted_txn_id ends with '000' -> rejected ('Transaction not found').
    """

    provider_type = 'manual'
    default_next_action = 'transfer_and_upload_proof'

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
        return ProviderResult(
            status=PaymentStatus.INITIATED,
            next_action=self.default_next_action,
            provider_txn_id=f"DUMMY-{self.method_code.upper()}-{payment.reference_code}",
            note=f"Awaiting manual {self.display_name} transfer and receipt upload.",
        )

    def prepare_proof_verification(self, *, submitted_txn_id: str) -> ProviderResult:
        delay_seconds = int(getattr(settings, 'DUMMY_VERIFY_DELAY_SECONDS', 15))
        cleaned_txn = submitted_txn_id.strip()
        outcome = 'reject' if cleaned_txn.endswith('000') else 'hold'
        return ProviderResult(
            status=PaymentStatus.AWAITING_VERIFICATION,
            next_action=self.default_next_action,
            ready_at=timezone.now() + timedelta(seconds=delay_seconds),
            simulation_outcome=outcome,
            note=f"Proof submitted with reference/TXN '{cleaned_txn}'. Verification pending.",
        )

    def check_status(self, payment: Payment) -> ProviderResult | None:
        if payment.status != PaymentStatus.AWAITING_VERIFICATION:
            return None
        if payment.ready_at is None or timezone.now() < payment.ready_at:
            return None

        if payment.simulation_outcome == 'reject':
            return ProviderResult(
                status=PaymentStatus.FAILED,
                failure_reason='Transaction not found',
                note='Simulated verification rejected proof (TXN ended with 000).',
            )
        return ProviderResult(
            status=PaymentStatus.HELD,
            provider_txn_id=payment.submitted_txn_id or payment.provider_txn_id,
            note=f"Simulated {self.display_name} transfer verified; funds held in escrow.",
        )

    def refund(self, payment: Payment, *, reason: str = '') -> ProviderResult:
        return ProviderResult(
            status=PaymentStatus.REFUNDED,
            provider_txn_id=f"REF-{payment.reference_code}",
            note=reason or f"Simulated {self.display_name} refund recorded.",
        )


def build_bank_transfer_provider() -> DummyManualBankProvider:
    return DummyManualBankProvider(
        method_code=PaymentMethod.BANK_TRANSFER,
        display_name='Bank Transfer',
        icon_key='bank_transfer',
        helper_text='Transfer to the demo bank IBAN with your reference code and upload proof.',
    )


def build_raast_provider() -> DummyManualBankProvider:
    return DummyManualBankProvider(
        method_code=PaymentMethod.RAAST,
        display_name='Raast',
        icon_key='raast',
        helper_text='Send via dummy Raast ID with your reference code and upload proof.',
    )
