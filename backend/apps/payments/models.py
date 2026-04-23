import uuid
from django.db import models
from apps.users.models import User

class Payment(models.Model):
    PURPOSE_CHOICES = [('unlock','Contact Unlock'),('premium','Premium Sub')]
    STATUS_CHOICES  = [('pending','Pending'),('success','Success'),('failed','Failed')]

    id               = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user             = models.ForeignKey(User, on_delete=models.CASCADE)
    purpose          = models.CharField(max_length=20, choices=PURPOSE_CHOICES)
    amount           = models.PositiveIntegerField()
    phone_number     = models.CharField(max_length=15)
    merchant_request = models.CharField(max_length=100, blank=True)
    checkout_request = models.CharField(max_length=100, blank=True)
    mpesa_receipt    = models.CharField(max_length=50, blank=True)
    status           = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending')
    listing_id       = models.UUIDField(null=True, blank=True)
    created_at       = models.DateTimeField(auto_now_add=True)
    updated_at       = models.DateTimeField(auto_now=True)

    class Meta: ordering = ['-created_at']
