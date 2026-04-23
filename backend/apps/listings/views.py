from rest_framework import generics, status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated, AllowAny
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from rest_framework import filters
from .models import Listing, ListingImage, Bookmark
from .serializers import ListingSerializer, ListingCreateSerializer
from apps.notifications.tasks import notify_new_listing

class ListingListView(generics.ListAPIView):
    serializer_class   = ListingSerializer
    permission_classes = [AllowAny]
    filter_backends    = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields   = ['house_type','status']
    search_fields      = ['title','location','description']
    ordering_fields    = ['price','created_at']

    def get_queryset(self):
        qs = Listing.objects.filter(status='available').prefetch_related('images')
        min_p = self.request.query_params.get('min_price')
        max_p = self.request.query_params.get('max_price')
        if min_p: qs = qs.filter(price__gte=min_p)
        if max_p: qs = qs.filter(price__lte=max_p)
        return qs

class ListingDetailView(generics.RetrieveAPIView):
    queryset           = Listing.objects.filter(status='available')
    serializer_class   = ListingSerializer
    permission_classes = [AllowAny]

    def retrieve(self, request, *args, **kwargs):
        instance = self.get_object()
        instance.view_count += 1
        instance.save(update_fields=['view_count'])
        return super().retrieve(request, *args, **kwargs)

@api_view(['POST'])
@permission_classes([IsAuthenticated])
def create_listing(request):
    if request.user.role not in ('landlord','admin'):
        return Response({'detail':'Only landlords can post listings'}, status=403)
    ser = ListingCreateSerializer(data=request.data)
    ser.is_valid(raise_exception=True)
    listing = ser.save(landlord=request.user)

    # Handle image uploads
    for img in request.FILES.getlist('images'):
        ListingImage.objects.create(listing=listing, image=img)

    # Trigger FCM notifications asynchronously
    notify_new_listing.delay(str(listing.id))

    return Response(ListingSerializer(listing, context={'request':request}).data, status=201)

@api_view(['PATCH'])
@permission_classes([IsAuthenticated])
def mark_taken(request, pk):
    listing = Listing.objects.get(pk=pk, landlord=request.user)
    listing.status = 'taken'
    listing.save()
    return Response({'detail':'Listing marked as taken'})

@api_view(['POST','DELETE'])
@permission_classes([IsAuthenticated])
def bookmark(request, pk):
    listing = Listing.objects.get(pk=pk)
    if request.method == 'POST':
        Bookmark.objects.get_or_create(user=request.user, listing=listing)
        return Response({'detail':'Bookmarked'})
    Bookmark.objects.filter(user=request.user, listing=listing).delete()
    return Response({'detail':'Removed'})

@api_view(['GET'])
@permission_classes([IsAuthenticated])
def my_bookmarks(request):
    bookmarks = Bookmark.objects.filter(user=request.user).select_related('listing')
    listings  = [b.listing for b in bookmarks]
    return Response(ListingSerializer(listings, many=True, context={'request':request}).data)

@api_view(['GET'])
@permission_classes([IsAuthenticated])
def my_listings(request):
    listings = Listing.objects.filter(landlord=request.user)
    return Response(ListingSerializer(listings, many=True, context={'request':request}).data)
