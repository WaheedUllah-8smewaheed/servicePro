from django.contrib import admin
from apps.jobs.models import Job, JobImage

class JobImageInline(admin.TabularInline):
    model = JobImage
    extra = 0
    readonly_fields = ('uploaded_at',)

@admin.register(Job)
class JobAdmin(admin.ModelAdmin):
    list_display = (
        'id',
        'title',
        'customer_name',
        'category',
        'area',
        'status',
        'budget_range',
        'created_at',
    )
    list_filter = ('status', 'category', 'area', 'created_at')
    search_fields = ('title', 'description', 'customer__name', 'customer__phone', 'address_text')
    inlines = [JobImageInline]
    readonly_fields = ('created_at', 'updated_at', 'completed_at')

    def customer_name(self, obj):
        return f"{obj.customer.name or 'No Name'} ({obj.customer.phone})"
    customer_name.short_description = "Customer"

    def budget_range(self, obj):
        if obj.budget_min and obj.budget_max:
            return f"Rs. {obj.budget_min} - {obj.budget_max}"
        elif obj.budget_min:
            return f"Min Rs. {obj.budget_min}"
        elif obj.budget_max:
            return f"Max Rs. {obj.budget_max}"
        return "Negotiable"
    budget_range.short_description = "Budget"

@admin.register(JobImage)
class JobImageAdmin(admin.ModelAdmin):
    list_display = ('id', 'job', 'uploaded_at')
    list_filter = ('uploaded_at',)
    search_fields = ('job__title',)
