from django.conf import settings
from rest_framework.exceptions import ValidationError
from apps.payments.models import PaymentMethod
from apps.payments.providers.base import PaymentProvider
from apps.payments.providers.cash import CashPaymentProvider
from apps.payments.providers.dummy_bank import (
    build_bank_transfer_provider,
    build_raast_provider,
)
from apps.payments.providers.dummy_wallet import (
    build_easypaisa_provider,
    build_jazzcash_provider,
)


def _dummy_provider_map() -> dict[str, PaymentProvider]:
    return {
        PaymentMethod.EASYPAISA: build_easypaisa_provider(),
        PaymentMethod.JAZZCASH: build_jazzcash_provider(),
        PaymentMethod.BANK_TRANSFER: build_bank_transfer_provider(),
        PaymentMethod.RAAST: build_raast_provider(),
        PaymentMethod.CASH: CashPaymentProvider(),
    }


def get_payment_mode() -> str:
    return str(getattr(settings, 'PAYMENT_MODE', 'dummy')).lower().strip()


def get_provider(method: str) -> PaymentProvider:
    mode = get_payment_mode()
    if mode == 'dummy':
        providers = _dummy_provider_map()
    elif mode == 'live':
        raise ValidationError(
            'Live payment providers are not yet configured on this server.'
        )
    else:
        raise ValidationError(f"Unsupported PAYMENT_MODE: '{mode}'.")

    provider = providers.get(method)
    if provider is None:
        raise ValidationError(f"Unsupported payment method: '{method}'.")
    return provider


def list_payment_methods() -> list[dict]:
    mode = get_payment_mode()
    providers = _dummy_provider_map() if mode == 'dummy' else {}
    return [provider.metadata(enabled=True) for provider in providers.values()]
