from django.contrib import admin
from apps.reviews.models import Review

@admin.register(Review)
class ReviewAdmin(admin.ModelAdmin):
    list_display = ('id', 'job_link', 'reviewer_info', 'worker_info', 'rating', 'created_at')
    list_filter = ('rating', 'created_at')
    search_fields = ('reviewer__name', 'reviewer__phone', 'worker__name', 'worker__phone', 'comment')
    readonly_fields = ('created_at',)

    def job_link(self, obj):
        return f"Job #{obj.job.id} ({obj.job.title})"
    job_link.short_description = "Job"

    def reviewer_info(self, obj):
        return f"{obj.reviewer.name or 'No Name'} ({obj.reviewer.phone})"
    reviewer_info.short_description = "Reviewer (Customer)"

    def worker_info(self, obj):
        return f"{obj.worker.name or 'No Name'} ({obj.worker.phone})"
    worker_info.short_description = "Worker"
