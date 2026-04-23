from django.contrib.auth.models import AbstractBaseUser, BaseUserManager, PermissionsMixin
from django.db import models
import uuid

class UserManager(BaseUserManager):
    def create_user(self, phone_number, **extra):
        if not phone_number:
            raise ValueError('Phone number required')
        user = self.model(phone_number=phone_number, **extra)
        user.set_unusable_password()
        user.save(using=self._db)
        return user

    def create_superuser(self, phone_number, **extra):
        extra.setdefault('is_staff', True)
        extra.setdefault('is_superuser', True)
        extra.setdefault('role', 'admin')
        return self.create_user(phone_number, **extra)

class User(AbstractBaseUser, PermissionsMixin):
    ROLE_CHOICES = [('guest','Guest'),('student','Student'),('landlord','Landlord'),('admin','Admin')]

    id           = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    phone_number = models.CharField(max_length=15, unique=True)
    name         = models.CharField(max_length=100, blank=True)
    email        = models.EmailField(blank=True)
    role         = models.CharField(max_length=20, choices=ROLE_CHOICES, default='student')
    is_active    = models.BooleanField(default=True)
    is_staff     = models.BooleanField(default=False)
    is_premium   = models.BooleanField(default=False)
    fcm_token    = models.TextField(blank=True)
    created_at   = models.DateTimeField(auto_now_add=True)

    USERNAME_FIELD = 'phone_number'
    objects = UserManager()

    def __str__(self): return self.phone_number

class OTPCode(models.Model):
    phone_number = models.CharField(max_length=15)
    code         = models.CharField(max_length=6)
    created_at   = models.DateTimeField(auto_now_add=True)
    is_used      = models.BooleanField(default=False)

    class Meta: ordering = ['-created_at']

class StudentPreference(models.Model):
    user          = models.OneToOneField(User, on_delete=models.CASCADE, related_name='preference')
    budget_min    = models.PositiveIntegerField(default=2000)
    budget_max    = models.PositiveIntegerField(default=10000)
    house_types   = models.JSONField(default=list)  # ['bedsitter','single','double']
    locations     = models.JSONField(default=list)  # ['Kesses','Annex','Kapsoya']
    notifications_enabled = models.BooleanField(default=True)
    updated_at    = models.DateTimeField(auto_now=True)

class DeviceSession(models.Model):
    user       = models.ForeignKey(User, on_delete=models.CASCADE, null=True, blank=True)
    device_id  = models.CharField(max_length=255)
    ip_address = models.GenericIPAddressField(null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    last_seen  = models.DateTimeField(auto_now=True)
    view_count = models.PositiveIntegerField(default=0)  # for rate-limiting guests
