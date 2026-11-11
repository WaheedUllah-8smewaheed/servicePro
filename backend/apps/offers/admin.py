from django.contrib import admin
from apps.offers.models import Offer

@admin.register(Offer)
class OfferAdmin(admin.ModelAdmin):
    list_display = ('id', 'job_title', 'worker_info', 'price', 'eta_text', 'status', 'created_at')
    list_filter = ('status', 'created_at')
    search_fields = ('job__title', 'worker__name', 'worker__phone', 'message')
    readonly_fields = ('created_at',)

    def job_title(self, obj):
        return f"#{obj.job.id} {obj.job.title}"
    job_title.short_description = "Job"

    def worker_info(self, obj):
        return f"{obj.worker.name or 'No Name'} ({obj.worker.phone})"
    worker_info.short_description = "Worker"
