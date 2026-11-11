from decimal import Decimal
from django.contrib import admin
from apps.wallet.models import Wallet, Transaction, TransactionType
from apps.wallet.services import create_wallet_transaction

class TransactionInline(admin.TabularInline):
    model = Transaction
    extra = 0
    readonly_fields = ('type', 'amount', 'balance_after', 'reference', 'note', 'created_at')
    can_delete = False

    def has_add_permission(self, request, obj=None):
        return False

@admin.action(description="Add 100 credits top-up to selected wallets")
def topup_100_credits(modeladmin, request, queryset):
    count = 0
    for wallet in queryset:
        create_wallet_transaction(
            wallet=wallet,
            amount=Decimal('100.00'),
            transaction_type=TransactionType.TOPUP,
            reference=f"ADMIN-TOPUP-{request.user.id}",
            note=f"Admin top-up by {request.user.name or request.user.phone}"
        )
        count += 1
    modeladmin.message_user(request, f"Successfully added 100 credits to {count} wallet(s).")

@admin.action(description="Add 500 credits top-up to selected wallets")
def topup_500_credits(modeladmin, request, queryset):
    count = 0
    for wallet in queryset:
        create_wallet_transaction(
            wallet=wallet,
            amount=Decimal('500.00'),
            transaction_type=TransactionType.TOPUP,
            reference=f"ADMIN-TOPUP-{request.user.id}",
            note=f"Admin top-up by {request.user.name or request.user.phone}"
        )
        count += 1
    modeladmin.message_user(request, f"Successfully added 500 credits to {count} wallet(s).")

@admin.register(Wallet)
class WalletAdmin(admin.ModelAdmin):
    list_display = ('id', 'worker_name', 'worker_phone', 'balance')
    search_fields = ('worker__name', 'worker__phone')
    readonly_fields = ('balance',)
    inlines = [TransactionInline]
    actions = [topup_100_credits, topup_500_credits]

    def worker_name(self, obj):
        return obj.worker.name or "No Name"
    worker_name.short_description = "Worker Name"

    def worker_phone(self, obj):
        return obj.worker.phone
    worker_phone.short_description = "Worker Phone"

@admin.register(Transaction)
class TransactionAdmin(admin.ModelAdmin):
    list_display = ('id', 'wallet_worker', 'type', 'amount', 'balance_after', 'reference', 'created_at')
    list_filter = ('type', 'created_at')
    search_fields = ('wallet__worker__name', 'wallet__worker__phone', 'reference', 'note')
    readonly_fields = ('wallet', 'type', 'amount', 'balance_after', 'reference', 'note', 'created_at')

    def wallet_worker(self, obj):
        return f"{obj.wallet.worker.name or 'No Name'} ({obj.wallet.worker.phone})"
    wallet_worker.short_description = "Worker"

    def has_add_permission(self, request):
        return False

    def has_delete_permission(self, request, obj=None):
        return False
