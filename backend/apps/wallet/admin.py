from decimal import Decimal, InvalidOperation
import uuid

from django import forms
from django.contrib import admin, messages
from django.contrib.admin.helpers import ActionForm
from django.utils.html import format_html
from rest_framework.exceptions import ValidationError

from apps.wallet.models import (
    Transaction,
    TransactionType,
    Wallet,
    WalletTopUpRequest,
)
from apps.wallet.services import (
    create_wallet_transaction,
    review_wallet_topup_request,
)


class WalletAdjustmentActionForm(ActionForm):
    adjustment_amount = forms.DecimalField(
        required=False,
        max_digits=12,
        decimal_places=2,
        help_text='Positive credits or a negative debit.',
    )
    adjustment_reason = forms.CharField(
        required=False,
        max_length=500,
        help_text='Required audit reason.',
    )


class WalletTopUpReviewActionForm(ActionForm):
    review_note = forms.CharField(
        required=False,
        max_length=1000,
        help_text='Required when rejecting a request.',
    )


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


@admin.action(description='Apply custom adjustment to selected wallets')
def adjust_wallet_amounts(modeladmin, request, queryset):
    raw_amount = request.POST.get('adjustment_amount', '').strip()
    reason = request.POST.get('adjustment_reason', '').strip()
    if not raw_amount or not reason:
        modeladmin.message_user(
            request,
            'Enter an adjustment amount and an audit reason.',
            level=messages.ERROR,
        )
        return

    try:
        amount = Decimal(raw_amount).quantize(Decimal('0.01'))
    except InvalidOperation:
        modeladmin.message_user(
            request,
            'Enter a valid adjustment amount.',
            level=messages.ERROR,
        )
        return
    if amount == 0:
        modeladmin.message_user(
            request,
            'Adjustment amount cannot be zero.',
            level=messages.ERROR,
        )
        return

    succeeded = 0
    skipped = 0
    for wallet in queryset.select_related('worker'):
        try:
            create_wallet_transaction(
                wallet=wallet,
                amount=amount,
                transaction_type=TransactionType.ADJUSTMENT,
                reference=f"ADMIN-ADJUST-{request.user.id}-{uuid.uuid4().hex[:10]}",
                note=f"{reason} (admin:{request.user.id})",
                allow_negative=amount > 0,
            )
            succeeded += 1
        except ValidationError:
            skipped += 1

    if succeeded:
        modeladmin.message_user(
            request,
            f"Applied {amount} credits to {succeeded} wallet(s).",
            level=messages.SUCCESS,
        )
    if skipped:
        modeladmin.message_user(
            request,
            f"{skipped} wallet(s) skipped because the adjustment would create a negative balance.",
            level=messages.WARNING,
        )


@admin.register(Wallet)
class WalletAdmin(admin.ModelAdmin):
    list_display = ('id', 'worker_name', 'worker_phone', 'balance')
    search_fields = ('worker__name', 'worker__phone')
    readonly_fields = ('balance',)
    inlines = [TransactionInline]
    action_form = WalletAdjustmentActionForm
    actions = [topup_100_credits, topup_500_credits, adjust_wallet_amounts]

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


@admin.action(description='Approve selected pending top-up requests')
def approve_topup_requests(modeladmin, request, queryset):
    note = request.POST.get('review_note', '').strip()
    succeeded = 0
    skipped = 0
    for topup in queryset:
        try:
            review_wallet_topup_request(
                topup.pk,
                reviewer=request.user,
                approve=True,
                note=note,
            )
            succeeded += 1
        except ValidationError:
            skipped += 1

    if succeeded:
        modeladmin.message_user(
            request,
            f"Approved {succeeded} wallet top-up request(s).",
            level=messages.SUCCESS,
        )
    if skipped:
        modeladmin.message_user(
            request,
            f"{skipped} request(s) skipped because they were already reviewed.",
            level=messages.WARNING,
        )


@admin.action(description='Reject selected pending top-up requests')
def reject_topup_requests(modeladmin, request, queryset):
    note = request.POST.get('review_note', '').strip()
    if not note:
        modeladmin.message_user(
            request,
            'Enter a review reason before rejecting top-up requests.',
            level=messages.ERROR,
        )
        return

    succeeded = 0
    skipped = 0
    for topup in queryset:
        try:
            review_wallet_topup_request(
                topup.pk,
                reviewer=request.user,
                approve=False,
                note=note,
            )
            succeeded += 1
        except ValidationError:
            skipped += 1

    if succeeded:
        modeladmin.message_user(
            request,
            f"Rejected {succeeded} wallet top-up request(s).",
            level=messages.SUCCESS,
        )
    if skipped:
        modeladmin.message_user(
            request,
            f"{skipped} request(s) skipped because they were already reviewed.",
            level=messages.WARNING,
        )


@admin.register(WalletTopUpRequest)
class WalletTopUpRequestAdmin(admin.ModelAdmin):
    list_display = (
        'id',
        'worker',
        'amount',
        'method',
        'submitted_txn_id',
        'status',
        'created_at',
    )
    list_filter = ('status', 'method', 'created_at')
    search_fields = (
        'wallet__worker__email',
        'wallet__worker__name',
        'wallet__worker__phone',
        'submitted_txn_id',
    )
    readonly_fields = (
        'wallet',
        'platform_account',
        'method',
        'account_title',
        'account_identifier',
        'amount',
        'submitted_txn_id',
        'proof_image',
        'proof_image_preview',
        'status',
        'review_note',
        'reviewed_by',
        'created_at',
        'reviewed_at',
    )
    action_form = WalletTopUpReviewActionForm
    actions = [approve_topup_requests, reject_topup_requests]

    @admin.display(description='Worker')
    def worker(self, obj):
        user = obj.wallet.worker
        return user.name or user.email or user.phone

    @admin.display(description='Proof image')
    def proof_image_preview(self, obj):
        if not obj.proof_image:
            return 'No proof image'
        return format_html(
            '<a href="{}" target="_blank"><img src="{}" style="max-height: 200px; border-radius: 4px;" /></a>',
            obj.proof_image.url,
            obj.proof_image.url,
        )

    def has_add_permission(self, request):
        return False

    def has_delete_permission(self, request, obj=None):
        return False
