import re

from django.db import models
from django.conf import settings
from apps.core.validators import validate_image_file

class Category(models.Model):
    """Service category (e.g. Plumber, Electrician, AC Technician)."""
    name = models.CharField(max_length=100)
    name_ur = models.CharField(max_length=100, blank=True, verbose_name="Name (Urdu)")
    slug = models.SlugField(max_length=120, unique=True)
    icon = models.ImageField(upload_to='categories/icons/', blank=True, null=True)
    is_active = models.BooleanField(default=True, db_index=True)

    class Meta:
        verbose_name = 'Category'
        verbose_name_plural = 'Categories'
        ordering = ['name']

    def __str__(self):
        return f"{self.name} ({self.name_ur})" if self.name_ur else self.name

class Area(models.Model):
    """Operational area / sector / neighborhood in a city."""
    city = models.CharField(max_length=100, default='Islamabad', db_index=True)
    name = models.CharField(max_length=150)
    is_active = models.BooleanField(default=True, db_index=True)

    class Meta:
        verbose_name = 'Area'
        verbose_name_plural = 'Areas'
        unique_together = ('city', 'name')
        ordering = ['city', 'name']

    def __str__(self):
        return f"{self.name}, {self.city}"

class VerificationStatus(models.TextChoices):
    PENDING = 'pending', 'Pending'
    VERIFIED = 'verified', 'Verified'
    REJECTED = 'rejected', 'Rejected'

class WorkerTier(models.TextChoices):
    NEW = 'new', 'New'
    VERIFIED = 'verified', 'Verified'
    TOP_RATED = 'top_rated', 'Top Rated'
    PRO = 'pro', 'Pro'

class WorkerProfile(models.Model):
    """Worker operational and verification profile."""
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='worker_profile'
    )
    categories = models.ManyToManyField(Category, related_name='workers', blank=True)
    areas = models.ManyToManyField(Area, related_name='workers', blank=True)
    bio = models.TextField(blank=True)
    experience_years = models.PositiveIntegerField(default=0)
    profile_photo = models.ImageField(
        upload_to='workers/profiles/',
        blank=True,
        null=True,
        validators=[validate_image_file]
    )
    business_photo = models.ImageField(
        upload_to='workers/business/',
        blank=True,
        null=True,
        validators=[validate_image_file]
    )

    # Sensitive identity data is excluded from public profile responses.
    cnic_number = models.CharField(max_length=20, blank=True)
    cnic_front = models.ImageField(
        upload_to='workers/cnic/',
        blank=True,
        null=True,
        validators=[validate_image_file]
    )
    cnic_back = models.ImageField(
        upload_to='workers/cnic/',
        blank=True,
        null=True,
        validators=[validate_image_file]
    )
    selfie = models.ImageField(
        upload_to='workers/selfie/',
        blank=True,
        null=True,
        validators=[validate_image_file]
    )

    verification_status = models.CharField(
        max_length=20,
        choices=VerificationStatus.choices,
        default=VerificationStatus.PENDING,
        db_index=True
    )
    rejection_reason = models.TextField(blank=True)

    tier = models.CharField(
        max_length=20,
        choices=WorkerTier.choices,
        default=WorkerTier.NEW,
        db_index=True
    )
    rating_avg = models.DecimalField(max_digits=3, decimal_places=2, default=0.00)
    rating_count = models.PositiveIntegerField(default=0)
    jobs_completed = models.PositiveIntegerField(default=0)
    is_available = models.BooleanField(default=True, db_index=True)

    class Meta:
        verbose_name = 'Worker Profile'
        verbose_name_plural = 'Worker Profiles'

    def __str__(self):
        return f"{self.user.name or self.user.phone} ({self.get_verification_status_display()})"

    @property
    def is_verified(self):
        return self.verification_status == VerificationStatus.VERIFIED

    @property
    def has_verification_documents(self):
        return (
            re.fullmatch(r'\d{5}-\d{7}-\d', self.cnic_number) is not None
            and bool(self.cnic_front)
            and bool(self.cnic_back)
            and bool(self.business_photo)
        )
