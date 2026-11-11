from rest_framework import serializers
from apps.core.validators import validate_image_file
from apps.payments.models import (
    Payment,
    PaymentEvent,
    PaymentMethod,
    PlatformAccount,
)


class PaymentMethodSerializer(serializers.Serializer):
    code = serializers.CharField()
    name = serializers.CharField()
    type = serializers.CharField()
    icon_key = serializers.CharField()
    enabled = serializers.BooleanField()
    helper_text = serializers.CharField()


class PlatformAccountSerializer(serializers.ModelSerializer):
    method_display = serializers.CharField(source='get_method_display', read_only=True)

    class Meta:
        model = PlatformAccount
        fields = [
            'id',
            'method',
            'method_display',
            'account_title',
            'account_identifier',
            'bank_name',
            'instructions',
            'is_active',
        ]


class PaymentEventSerializer(serializers.ModelSerializer):
    class Meta:
        model = PaymentEvent
        fields = [
            'id',
            'from_status',
            'to_status',
            'actor',
            'note',
            'created_at',
        ]


class PaymentSerializer(serializers.ModelSerializer):
    job_id = serializers.IntegerField(read_only=True)
    offer_id = serializers.IntegerField(read_only=True)
    customer_id = serializers.IntegerField(read_only=True)
    customer_name = serializers.CharField(source='customer.name', read_only=True)
    worker_id = serializers.IntegerField(read_only=True)
    worker_name = serializers.CharField(source='worker.name', read_only=True)
    method_display = serializers.CharField(source='get_method_display', read_only=True)
    status_display = serializers.CharField(source='get_status_display', read_only=True)
    is_digital = serializers.BooleanField(read_only=True)
    is_terminal = serializers.BooleanField(read_only=True)
    events = PaymentEventSerializer(many=True, read_only=True)

    class Meta:
        model = Payment
        fields = [
            'id',
            'job_id',
            'offer_id',
            'customer_id',
            'customer_name',
            'worker_id',
            'worker_name',
            'amount',
            'platform_fee',
            'worker_payout',
            'method',
            'method_display',
            'status',
            'status_display',
            'is_digital',
            'is_terminal',
            'reference_code',
            'provider_txn_id',
            'payer_account',
            'proof_image',
            'submitted_txn_id',
            'failure_reason',
            'ready_at',
            'cash_customer_confirmed',
            'cash_worker_confirmed',
            'created_at',
            'updated_at',
            'held_at',
            'released_at',
            'refunded_at',
            'events',
        ]


class PaymentInitiateSerializer(serializers.Serializer):
    method = serializers.ChoiceField(choices=PaymentMethod.choices)
    payer_mobile = serializers.CharField(
        max_length=32,
        required=False,
        allow_blank=True,
        default='',
    )


class PaymentProofSubmitSerializer(serializers.Serializer):
    proof_image = serializers.ImageField(validators=[validate_image_file])
    submitted_txn_id = serializers.CharField(max_length=100, trim_whitespace=True)

    def validate_submitted_txn_id(self, value):
        cleaned = value.strip()
        if not cleaned:
            raise serializers.ValidationError('Transaction ID cannot be blank.')
        return cleaned


class PaymentCancelSerializer(serializers.Serializer):
    reason = serializers.CharField(required=False, allow_blank=True, default='')


class DevPaymentFailSerializer(serializers.Serializer):
    reason = serializers.CharField(
        required=False,
        allow_blank=True,
        default='Simulated failure via dev endpoint',
    )
