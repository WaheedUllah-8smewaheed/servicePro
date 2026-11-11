from rest_framework import serializers
from apps.wallet.models import Wallet, Transaction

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
