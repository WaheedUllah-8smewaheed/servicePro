from django.contrib import admin
from django.utils.html import format_html
from apps.workers.models import Category, Area, WorkerProfile, VerificationStatus, WorkerTier

@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ('id', 'name', 'name_ur', 'slug', 'is_active')
    list_filter = ('is_active',)
    search_fields = ('name', 'name_ur', 'slug')
    prepopulated_fields = {'slug': ('name',)}

@admin.register(Area)
class AreaAdmin(admin.ModelAdmin):
    list_display = ('id', 'city', 'name', 'is_active')
    list_filter = ('city', 'is_active')
    search_fields = ('city', 'name')

@admin.action(description="Verify selected worker profiles")
def verify_selected_workers(modeladmin, request, queryset):
    updated = 0
    skipped = 0
    for profile in queryset:
        if not profile.has_verification_documents:
            skipped += 1
            continue
        profile.verification_status = VerificationStatus.VERIFIED
        if profile.tier == WorkerTier.NEW:
            profile.tier = WorkerTier.VERIFIED
        profile.rejection_reason = ""
        profile.save()
        updated += 1
    message = f"{updated} worker profiles verified successfully."
    if skipped:
        message += f" {skipped} skipped: required verification images are missing."
    modeladmin.message_user(request, message)

@admin.action(description="Reject selected worker profiles")
def reject_selected_workers(modeladmin, request, queryset):
    updated = queryset.update(
        verification_status=VerificationStatus.REJECTED,
        rejection_reason="Documents did not meet verification criteria."
    )
    modeladmin.message_user(request, f"{updated} worker profiles marked as rejected.")

@admin.register(WorkerProfile)
class WorkerProfileAdmin(admin.ModelAdmin):
    list_display = (
        'id',
        'worker_name',
        'worker_phone',
        'verification_status',
        'tier',
        'rating_avg',
        'rating_count',
        'jobs_completed',
        'is_available',
    )
    list_filter = ('verification_status', 'tier', 'is_available', 'categories', 'areas')
    search_fields = ('user__name', 'user__phone', 'cnic_number')
    actions = [verify_selected_workers, reject_selected_workers]
    readonly_fields = (
        'rating_avg',
        'rating_count',
        'jobs_completed',
        'cnic_front_preview',
        'cnic_back_preview',
        'business_photo_preview',
        'profile_photo_preview',
    )
    fields = (
        'user',
        'verification_status',
        'rejection_reason',
        'tier',
        'cnic_number',
        'cnic_front',
        'cnic_front_preview',
        'cnic_back',
        'cnic_back_preview',
        'business_photo',
        'business_photo_preview',
        'profile_photo',
        'profile_photo_preview',
        'bio',
        'experience_years',
        'categories',
        'areas',
        'is_available',
        'rating_avg',
        'rating_count',
        'jobs_completed',
    )

    def worker_name(self, obj):
        return obj.user.name or "No Name"
    worker_name.short_description = "Worker"

    def worker_phone(self, obj):
        return obj.user.phone
    worker_phone.short_description = "Phone"

    def business_photo_preview(self, obj):
        if obj.business_photo:
            return format_html('<a href="{}" target="_blank"><img src="{}" style="max-height: 150px; border-radius: 4px;" /></a>', obj.business_photo.url, obj.business_photo.url)
        return "No image"
    business_photo_preview.short_description = "Business Photo Preview"

    def cnic_front_preview(self, obj):
        if obj.cnic_front:
            return format_html(
                '<a href="{}" target="_blank"><img src="{}" '
                'style="max-height: 150px; border-radius: 4px;" /></a>',
                obj.cnic_front.url,
                obj.cnic_front.url,
            )
        return "No image"
    cnic_front_preview.short_description = "CNIC Front Preview"

    def cnic_back_preview(self, obj):
        if obj.cnic_back:
            return format_html(
                '<a href="{}" target="_blank"><img src="{}" '
                'style="max-height: 150px; border-radius: 4px;" /></a>',
                obj.cnic_back.url,
                obj.cnic_back.url,
            )
        return "No image"
    cnic_back_preview.short_description = "CNIC Back Preview"

    def profile_photo_preview(self, obj):
        if obj.profile_photo:
            return format_html('<a href="{}" target="_blank"><img src="{}" style="max-height: 120px; border-radius: 4px;" /></a>', obj.profile_photo.url, obj.profile_photo.url)
        return "No image"
    profile_photo_preview.short_description = "Profile Photo Preview"
