from rest_framework import serializers
from .models import Listing, ListingImage, Bookmark

class ListingImageSerializer(serializers.ModelSerializer):
    class Meta:
        model = ListingImage
        fields = ['id','image','is_primary']

class ListingSerializer(serializers.ModelSerializer):
    images          = ListingImageSerializer(many=True, read_only=True)
    masked_contact  = serializers.SerializerMethodField()
    is_bookmarked   = serializers.SerializerMethodField()

    class Meta:
        model  = Listing
        fields = [
            'id','title','description','house_type','price','location',
            'latitude','longitude','amenities','status','view_count',
            'masked_contact','images','is_bookmarked','created_at',
        ]
        # contact_phone & exact_address never exposed here (unlock endpoint only)

    def get_masked_contact(self, obj):
        return obj.masked_contact()

    def get_is_bookmarked(self, obj):
        request = self.context.get('request')
        if request and request.user.is_authenticated:
            return Bookmark.objects.filter(user=request.user, listing=obj).exists()
        return False

class ListingCreateSerializer(serializers.ModelSerializer):
    class Meta:
        model  = Listing
        fields = ['title','description','house_type','price','location',
                  'latitude','longitude','exact_address','contact_phone','amenities']
