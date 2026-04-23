import uuid
from django.db import models
from django.utils import timezone
from datetime import timedelta
from apps.users.models import User
from apps.listings.models import Listing

class ContactUnlock(models.Model):
    id         = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user       = models.ForeignKey(User, on_delete=models.CASCADE)
    listing    = models.ForeignKey(Listing, on_delete=models.CASCADE)
    payment    = models.ForeignKey('payments.Payment', on_delete=models.SET_NULL, null=True, blank=True)
    expires_at = models.DateTimeField()
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ('user','listing')

    def save(self, *args, **kwargs):
        if not self.expires_at:
            self.expires_at = timezone.now() + timedelta(hours=2)
        super().save(*args, **kwargs)

    @property
    def is_active(self):
        return timezone.now() < self.expires_at
