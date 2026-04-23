from django.urls import path
from . import views

urlpatterns = [
    path('',              views.ListingListView.as_view()),
    path('<uuid:pk>/',    views.ListingDetailView.as_view()),
    path('create/',       views.create_listing),
    path('<uuid:pk>/taken/',    views.mark_taken),
    path('<uuid:pk>/bookmark/', views.bookmark),
    path('my/bookmarks/', views.my_bookmarks),
    path('my/listings/',  views.my_listings),
]
