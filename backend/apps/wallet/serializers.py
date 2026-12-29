from decimal import Decimal
from rest_framework import serializers
from apps.core.validators import validate_image_file
from apps.payments.models import PaymentMethod, PlatformAccount
from apps.wallet.models import Transaction, Wallet, WalletTopUpRequest

class TransactionSerializer(serializers.ModelSerializer):
    type_display = serializers.CharField(source='get_type_display', read_only=True)

    class Meta:
        model = Transaction
        fields = [
            'id',
            'type',
            'type_display',
            'amount',
            'balance_after',
            'reference',
            'note',
            'created_at',
        ]

class WalletTopUpRequestSerializer(serializers.ModelSerializer):
    method_display = serializers.CharField(source='platform_account.get_method_display', read_only=True)

    class Meta:
        model = WalletTopUpRequest
        fields = [
            'id',
            'amount',
            'method',
            'method_display',
            'account_title',
            'account_identifier',
            'submitted_txn_id',
            'status',
            'review_note',
            'created_at',
            'reviewed_at',
        ]
        read_only_fields = fields

class WalletTopUpCreateSerializer(serializers.Serializer):
    amount = serializers.DecimalField(
        max_digits=12,
        decimal_places=2,
        min_value=Decimal('0.01'),
    )
    platform_account_id = serializers.PrimaryKeyRelatedField(
        source='platform_account',
        queryset=PlatformAccount.objects.filter(
            is_active=True,
            method__in=[PaymentMethod.BANK_TRANSFER, PaymentMethod.RAAST],
        ),
    )
    submitted_txn_id = serializers.CharField(max_length=100, trim_whitespace=True)
    proof_image = serializers.ImageField(validators=[validate_image_file])

    def validate(self, attrs):
        platform_account = attrs['platform_account']
        transaction_id = attrs['submitted_txn_id'].strip()
        if not transaction_id:
            raise serializers.ValidationError({
                'submitted_txn_id': 'Transfer transaction ID is required.',
            })
        if WalletTopUpRequest.objects.filter(
            platform_account=platform_account,
            submitted_txn_id=transaction_id,
        ).exists():
            raise serializers.ValidationError({
                'submitted_txn_id': 'This transfer has already been submitted.',
            })
        attrs['submitted_txn_id'] = transaction_id
        return attrs

    def create(self, validated_data):
        platform_account = validated_data.pop('platform_account')
        wallet = self.context['wallet']
        return WalletTopUpRequest.objects.create(
            wallet=wallet,
            platform_account=platform_account,
            method=platform_account.method,
            account_title=platform_account.account_title,
            account_identifier=platform_account.account_identifier,
            **validated_data,
        )

class WalletSerializer(serializers.ModelSerializer):
    transactions = TransactionSerializer(many=True, read_only=True)
    worker_name = serializers.CharField(source='worker.name', read_only=True)

    class Meta:
        model = Wallet
        fields = [
            'id',
            'worker_name',
            'balance',
            'transactions',
        ]
