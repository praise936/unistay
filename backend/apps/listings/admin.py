from django.contrib import admin
from .models import Listing, ListingImage, Bookmark

@admin.register(Listing)
class ListingAdmin(admin.ModelAdmin):
    list_display = ['title','house_type','price','location','status','created_at']
    list_filter  = ['status','house_type']

admin.site.register(ListingImage)
admin.site.register(Bookmark)
