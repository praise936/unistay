import uuid
from django.db import models
from apps.users.models import User

class Listing(models.Model):
    STATUS_CHOICES = [('available','Available'),('taken','Taken'),('pending','Pending Review')]
    HOUSE_TYPES    = [('bedsitter','Bedsitter'),('single','Single Room'),('double','Double Room'),('studio','Studio')]

    id          = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    landlord    = models.ForeignKey(User, on_delete=models.CASCADE, related_name='listings')
    title       = models.CharField(max_length=200)
    description = models.TextField(blank=True)
    house_type  = models.CharField(max_length=20, choices=HOUSE_TYPES)
    price       = models.PositiveIntegerField()
    location    = models.CharField(max_length=200)  # General area e.g. "Kesses"
    latitude    = models.DecimalField(max_digits=9, decimal_places=6, null=True, blank=True)
    longitude   = models.DecimalField(max_digits=9, decimal_places=6, null=True, blank=True)
    # Hidden exact address — shown only after unlock
    exact_address = models.CharField(max_length=300, blank=True)
    contact_phone = models.CharField(max_length=15)  # Masked in public API
    amenities   = models.JSONField(default=list)  # ['water','electricity','wifi','security']
    status      = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending')
    view_count  = models.PositiveIntegerField(default=0)
    created_at  = models.DateTimeField(auto_now_add=True)
    updated_at  = models.DateTimeField(auto_now=True)

    class Meta: ordering = ['-created_at']

    def masked_contact(self):
        if len(self.contact_phone) >= 4:
            return self.contact_phone[:-4] + 'XXXX'
        return 'XXXXXXXX'

class ListingImage(models.Model):
    listing    = models.ForeignKey(Listing, on_delete=models.CASCADE, related_name='images')
    image      = models.ImageField(upload_to='listings/')
    is_primary = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

class Bookmark(models.Model):
    user    = models.ForeignKey(User, on_delete=models.CASCADE)
    listing = models.ForeignKey(Listing, on_delete=models.CASCADE)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ('user','listing')
