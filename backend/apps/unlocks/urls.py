from django.urls import path
from . import views

urlpatterns = [
    path('<uuid:listing_id>/contact/', views.get_contact),
    path('my/',                        views.my_unlocks),
]
