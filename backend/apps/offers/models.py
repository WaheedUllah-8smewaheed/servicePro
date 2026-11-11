from django.db import models
from django.conf import settings

class OfferStatus(models.TextChoices):
    PENDING = 'pending', 'Pending'
    ACCEPTED = 'accepted', 'Accepted'
    REJECTED = 'rejected', 'Rejected'
    WITHDRAWN = 'withdrawn', 'Withdrawn'

class Offer(models.Model):
    """Price bid and estimate submitted by a worker for a job."""
    job = models.ForeignKey(
        'jobs.Job',
        on_delete=models.CASCADE,
        related_name='offers'
    )
    worker = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='offers'
    )
    price = models.DecimalField(max_digits=10, decimal_places=2)
    eta_text = models.CharField(max_length=100)
    message = models.TextField(blank=True)
    status = models.CharField(
        max_length=20,
        choices=OfferStatus.choices,
        default=OfferStatus.PENDING,
        db_index=True
    )
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        verbose_name = 'Offer'
        verbose_name_plural = 'Offers'
        unique_together = ('job', 'worker')
        ordering = ['price', '-created_at']

    def __str__(self):
        worker_label = self.worker.name or self.worker.phone
        return f"Offer #{self.id} for Job #{self.job_id} by {worker_label} (Rs. {self.price})"
