from celery import shared_task
from django.utils import timezone
import datetime

@shared_task
def notify_new_listing(listing_id: str):
    from apps.listings.models import Listing
    from apps.users.models import User, StudentPreference
    from .models import NotificationLog
    from .fcm import send_to_token

    try:
        listing = Listing.objects.get(id=listing_id)
    except Listing.DoesNotExist:
        return

    title = f"New {listing.get_house_type_display()} – KES {listing.price:,}"
    body  = f"Near Moi University in {listing.location}. Tap to view before it's taken!"

    # Notify matching students
    prefs = StudentPreference.objects.filter(
        notifications_enabled=True,
        budget_min__lte=listing.price,
        budget_max__gte=listing.price,
    ).select_related('user')

    for pref in prefs:
        user = pref.user
        if not user.fcm_token:
            continue

        # Premium = instant; Free = delayed (handled by ETA)
        delay = 0 if user.is_premium else 180  # 3 min for free
        if delay > 0:
            notify_user_delayed.apply_async(
                args=[str(user.id), listing_id, title, body],
                countdown=delay
            )
        else:
            send_to_token(user.fcm_token, title, body, {'listing_id': listing_id})
            NotificationLog.objects.create(user=user, title=title, body=body, listing_id=listing_id)

@shared_task
def notify_user_delayed(user_id, listing_id, title, body):
    from apps.users.models import User
    from apps.listings.models import Listing
    from .models import NotificationLog
    from .fcm import send_to_token
    try:
        user    = User.objects.get(id=user_id)
        listing = Listing.objects.get(id=listing_id)
        if listing.status != 'available':
            return  # Already taken; don't bother
        send_to_token(user.fcm_token, title, body, {'listing_id': listing_id})
        NotificationLog.objects.create(user=user, title=title, body=body, listing_id=listing_id)
    except Exception as e:
        print(f"[Notify Error] {e}")
