from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.utils import timezone
from .models import ContactUnlock
from apps.listings.models import Listing

@api_view(['GET'])
@permission_classes([IsAuthenticated])
def get_contact(request, listing_id):
    try:
        listing = Listing.objects.get(id=listing_id)
    except Listing.DoesNotExist:
        return Response({'detail':'Listing not found'}, status=404)

    # Check if user has an active unlock
    unlock = ContactUnlock.objects.filter(
        user=request.user, listing=listing
    ).first()

    if unlock and unlock.is_active:
        return Response({
            'contact_phone': listing.contact_phone,
            'exact_address': listing.exact_address,
            'expires_at':    unlock.expires_at,
        })

    return Response({'detail':'payment_required', 'amount': 20}, status=402)

@api_view(['GET'])
@permission_classes([IsAuthenticated])
def my_unlocks(request):
    unlocks = ContactUnlock.objects.filter(
        user=request.user,
        expires_at__gt=timezone.now()
    ).select_related('listing')
    data = [{
        'listing_id':    str(u.listing_id),
        'listing_title': u.listing.title,
        'expires_at':    u.expires_at,
    } for u in unlocks]
    return Response(data)
