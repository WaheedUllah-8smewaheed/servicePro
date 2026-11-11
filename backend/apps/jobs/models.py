from django.db import models
from django.conf import settings
from apps.core.validators import validate_image_file

class JobStatus(models.TextChoices):
    POSTED = 'posted', 'Posted'
    OFFERS_RECEIVED = 'offers_received', 'Offers Received'
    ACCEPTED = 'accepted', 'Accepted'
    IN_PROGRESS = 'in_progress', 'In Progress'
    COMPLETED = 'completed', 'Completed'
    CANCELLED = 'cancelled', 'Cancelled'
    DISPUTED = 'disputed', 'Disputed'

class Job(models.Model):
    """Customer job posting."""
    customer = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='posted_jobs'
    )
    category = models.ForeignKey(
        'workers.Category',
        on_delete=models.PROTECT,
        related_name='jobs'
    )
    area = models.ForeignKey(
        'workers.Area',
        on_delete=models.PROTECT,
        related_name='jobs'
    )
    title = models.CharField(max_length=200)
    description = models.TextField()
    address_text = models.TextField()
    preferred_time = models.CharField(max_length=150, blank=True)
    budget_min = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    budget_max = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)

    status = models.CharField(
        max_length=30,
        choices=JobStatus.choices,
        default=JobStatus.POSTED,
        db_index=True
    )
    accepted_offer = models.ForeignKey(
        'offers.Offer',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='+'
    )
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)
    updated_at = models.DateTimeField(auto_now=True)
    completed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        verbose_name = 'Job'
        verbose_name_plural = 'Jobs'
        ordering = ['-created_at']

    def __str__(self):
        return f"#{self.id} {self.title} ({self.get_status_display()})"

    @property
    def is_open_for_offers(self):
        return self.status in [JobStatus.POSTED, JobStatus.OFFERS_RECEIVED]

class JobImage(models.Model):
    """Images attached to a job posting (up to 5 per job)."""
    job = models.ForeignKey(Job, on_delete=models.CASCADE, related_name='images')
    image = models.ImageField(upload_to='jobs/images/', validators=[validate_image_file])
    uploaded_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = 'Job Image'
        verbose_name_plural = 'Job Images'
        ordering = ['uploaded_at']

    def __str__(self):
        return f"Image #{self.id} for Job #{self.job_id}"
