from dataclasses import dataclass
from datetime import datetime
from abc import ABC, abstractmethod
from apps.payments.models import Payment


@dataclass(frozen=True)
class ProviderResult:
    """Normalized outcome returned by any payment provider implementation."""

    status: str
    next_action: str = ''
    provider_txn_id: str = ''
    failure_reason: str = ''
    ready_at: datetime | None = None
    simulation_outcome: str = ''
    note: str = ''


class PaymentProvider(ABC):
    """Swappable payment provider contract (dummy or future live integrations)."""

    method_code: str
    display_name: str
    provider_type: str  # 'wallet' | 'manual' | 'cash'
    icon_key: str
    helper_text: str
    default_next_action: str

    def metadata(self, enabled: bool = True) -> dict:
        return {
            'code': self.method_code,
            'name': self.display_name,
            'type': self.provider_type,
            'icon_key': self.icon_key,
            'enabled': enabled,
            'helper_text': self.helper_text,
        }

    @abstractmethod
    def initiate(self, payment: Payment, *, payer_mobile: str = '') -> ProviderResult:
        """Start a payment attempt and return initial provider status + next action."""

    @abstractmethod
    def check_status(self, payment: Payment) -> ProviderResult | None:
        """Poll or inspect simulated/provider status. Return None if unchanged."""

    @abstractmethod
    def refund(self, payment: Payment, *, reason: str = '') -> ProviderResult:
        """Refund a held payment back to the customer."""
