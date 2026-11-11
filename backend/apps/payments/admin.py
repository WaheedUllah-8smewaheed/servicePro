from django.contrib import admin, messages
from django.utils.html import format_html
from rest_framework.exceptions import ValidationError

from apps.payments.models import Payment, PaymentEvent, PaymentStatus, PlatformAccount
from apps.payments.services import (
    refund_payment,
    release_escrow_payment,
    transition_payment_status,
)


class PaymentEventInline(admin.TabularInline):
    model = PaymentEvent
    extra = 0
    can_delete = False
    readonly_fields = ('from_status', 'to_status', 'actor', 'note', 'created_at')
    ordering = ('created_at',)

    def has_add_permission(self, request, obj=None):
        return False


@admin.action(description='Verify / Hold selected payments')
def verify_hold_payments(modeladmin, request, queryset):
    succeeded = 0
    skipped = 0
    actor = f"admin:{request.user.id}"
    for payment in queryset:
        if payment.status not in {
            PaymentStatus.INITIATED,
            PaymentStatus.AWAITING_APPROVAL,
            PaymentStatus.AWAITING_VERIFICATION,
        }:
            skipped += 1
            continue
        try:
            transition_payment_status(
                payment,
                PaymentStatus.HELD,
                actor=actor,
                note='Verified and held via Django admin action.',
                provider_txn_id=payment.submitted_txn_id or payment.provider_txn_id,
                clear_ready_at=True,
            )
            succeeded += 1
        except ValidationError:
            skipped += 1

    if succeeded:
        modeladmin.message_user(
            request,
            f"{succeeded} payment(s) verified and marked as HELD.",
            level=messages.SUCCESS,
        )
    if skipped:
        modeladmin.message_user(
            request,
            f"{skipped} payment(s) skipped (not in a pending verifiable status).",
            level=messages.WARNING,
        )


@admin.action(description='Reject selected payments')
def reject_payments(modeladmin, request, queryset):
    succeeded = 0
    skipped = 0
    actor = f"admin:{request.user.id}"
    for payment in queryset:
        if payment.status not in {
            PaymentStatus.INITIATED,
            PaymentStatus.AWAITING_APPROVAL,
            PaymentStatus.AWAITING_VERIFICATION,
        }:
            skipped += 1
            continue
        try:
            transition_payment_status(
                payment,
                PaymentStatus.FAILED,
                actor=actor,
                failure_reason='Rejected by admin',
                note='Payment rejected via Django admin action.',
                clear_ready_at=True,
            )
            succeeded += 1
        except ValidationError:
            skipped += 1

    if succeeded:
        modeladmin.message_user(
            request,
            f"{succeeded} payment(s) rejected and marked as FAILED.",
            level=messages.SUCCESS,
        )
    if skipped:
        modeladmin.message_user(
            request,
            f"{skipped} payment(s) skipped (cannot reject from current status).",
            level=messages.WARNING,
        )


@admin.action(description='Refund selected held payments')
def refund_selected_payments(modeladmin, request, queryset):
    succeeded = 0
    skipped = 0
    actor = f"admin:{request.user.id}"
    for payment in queryset:
        if payment.status != PaymentStatus.HELD:
            skipped += 1
            continue
        try:
            refund_payment(payment, actor=actor, reason='Refunded via Django admin action')
            succeeded += 1
        except ValidationError:
            skipped += 1

    if succeeded:
        modeladmin.message_user(
            request,
            f"{succeeded} payment(s) refunded.",
            level=messages.SUCCESS,
        )
    if skipped:
        modeladmin.message_user(
            request,
            f"{skipped} payment(s) skipped (only HELD payments can be refunded).",
            level=messages.WARNING,
        )


@admin.action(description='Mark selected held payments as Released (payout + fee)')
def mark_released_payments(modeladmin, request, queryset):
    succeeded = 0
    skipped = 0
    actor = f"admin:{request.user.id}"
    for payment in queryset:
        if payment.status != PaymentStatus.HELD:
            skipped += 1
            continue
        try:
            release_escrow_payment(payment, actor=actor)
            succeeded += 1
        except ValidationError:
            skipped += 1

    if succeeded:
        modeladmin.message_user(
            request,
            f"{succeeded} payment(s) released and worker wallets credited.",
            level=messages.SUCCESS,
        )
    if skipped:
        modeladmin.message_user(
            request,
            f"{skipped} payment(s) skipped (only HELD payments can be released).",
            level=messages.WARNING,
        )


@admin.register(Payment)
class PaymentAdmin(admin.ModelAdmin):
    list_display = (
        'reference_code',
        'job',
        'customer',
        'worker',
        'method',
        'status',
        'amount',
        'platform_fee',
        'worker_payout',
        'created_at',
    )
    list_filter = ('method', 'status', 'created_at')
    search_fields = (
        'reference_code',
        'provider_txn_id',
        'submitted_txn_id',
        'customer__phone',
        'customer__name',
        'worker__phone',
        'worker__name',
        'job__title',
    )
    actions = [
        verify_hold_payments,
        reject_payments,
        refund_selected_payments,
        mark_released_payments,
    ]
    inlines = [PaymentEventInline]
    readonly_fields = (
        'id',
        'reference_code',
        'proof_image_preview',
        'created_at',
        'updated_at',
        'held_at',
        'released_at',
        'refunded_at',
    )

    def proof_image_preview(self, obj):
        if obj.proof_image:
            return format_html(
                '<a href="{}" target="_blank">'
                '<img src="{}" style="max-height: 200px; border-radius: 4px;" />'
                '</a>',
                obj.proof_image.url,
                obj.proof_image.url,
            )
        return 'No proof image'

    proof_image_preview.short_description = 'Proof Image Preview'


@admin.register(PlatformAccount)
class PlatformAccountAdmin(admin.ModelAdmin):
    list_display = (
        'id',
        'method',
        'account_title',
        'account_identifier',
        'bank_name',
        'is_active',
        'updated_at',
    )
    list_filter = ('method', 'is_active')
    search_fields = ('account_title', 'account_identifier', 'bank_name')
    readonly_fields = ('created_at', 'updated_at')
