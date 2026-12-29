from django.db import models
from django.contrib.auth.models import AbstractBaseUser, PermissionsMixin, BaseUserManager
from django.utils import timezone
from datetime import timedelta

class RoleChoices(models.TextChoices):
    CUSTOMER = 'customer', 'Customer'
    WORKER = 'worker', 'Worker'
    ADMIN = 'admin', 'Admin'

class UserManager(BaseUserManager):
    """Custom manager for phone-based User model."""

    def create_user(self, phone=None, password=None, **extra_fields):
        email = extra_fields.get('email')
        if not phone and not email:
            raise ValueError('A phone number or email address must be set')
        phone = phone.strip() if phone else None
        if email:
            extra_fields['email'] = self.normalize_email(email).lower()
        extra_fields.setdefault('is_active', True)
        user = self.model(phone=phone, **extra_fields)
        if password:
            user.set_password(password)
        else:
            user.set_unusable_password()
        user.save(using=self._db)
        return user

    def create_superuser(self, phone=None, password=None, **extra_fields):
        extra_fields.setdefault('is_staff', True)
        extra_fields.setdefault('is_superuser', True)
        extra_fields.setdefault('role', RoleChoices.ADMIN)

        if extra_fields.get('is_staff') is not True:
            raise ValueError('Superuser must have is_staff=True.')
        if extra_fields.get('is_superuser') is not True:
            raise ValueError('Superuser must have is_superuser=True.')

        return self.create_user(phone, password=password, **extra_fields)

class User(AbstractBaseUser, PermissionsMixin):
    """User model supporting legacy phone and email/password authentication."""
    phone = models.CharField(max_length=20, unique=True, db_index=True, null=True, blank=True)
    email = models.EmailField(max_length=254, unique=True, null=True, blank=True)
    name = models.CharField(max_length=150, blank=True)
    role = models.CharField(
        max_length=20,
        choices=RoleChoices.choices,
        default=RoleChoices.CUSTOMER,
        db_index=True
    )
    is_active = models.BooleanField(default=True)
    is_staff = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    objects = UserManager()

    USERNAME_FIELD = 'phone'
    REQUIRED_FIELDS = []

    class Meta:
        verbose_name = 'User'
        verbose_name_plural = 'Users'
        ordering = ['-created_at']

    def __str__(self):
        role_label = self.get_role_display()
        display_name = self.name or 'No Name'
        return f"{display_name} ({self.phone}) - {role_label}"

    @property
    def is_customer(self):
        return self.role == RoleChoices.CUSTOMER

    @property
    def is_worker(self):
        return self.role == RoleChoices.WORKER

    @property
    def is_admin(self):
        return self.role == RoleChoices.ADMIN or self.is_superuser

class OTPCode(models.Model):
    """Stores OTP codes for phone verification."""
    phone = models.CharField(max_length=20, db_index=True)
    code = models.CharField(max_length=10)
    created_at = models.DateTimeField(auto_now_add=True)
    expires_at = models.DateTimeField()
    is_used = models.BooleanField(default=False)
    attempts = models.PositiveIntegerField(default=0)

    class Meta:
        verbose_name = 'OTP Code'
        verbose_name_plural = 'OTP Codes'
        ordering = ['-created_at']

    def __str__(self):
        status = "Used" if self.is_used else ("Expired" if self.is_expired else "Valid")
        return f"{self.phone}: {self.code} ({status})"

    @property
    def is_expired(self):
        return timezone.now() > self.expires_at

    @classmethod
    def generate_otp(cls, phone, code, validity_minutes=5):
        """Creates a new OTP code expiring in validity_minutes."""
        expires_at = timezone.now() + timedelta(minutes=validity_minutes)
        return cls.objects.create(
            phone=phone.strip(),
            code=code,
            expires_at=expires_at,
            is_used=False,
            attempts=0
        )
