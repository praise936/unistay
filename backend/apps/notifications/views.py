from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework import serializers
from .models import NotificationLog

class NotifSerializer(serializers.ModelSerializer):
    class Meta:
        model  = NotificationLog
        fields = ['id','title','body','listing_id','is_read','created_at']

@api_view(['GET'])
@permission_classes([IsAuthenticated])
def notification_list(request):
    notifs = NotificationLog.objects.filter(user=request.user)[:50]
    return Response(NotifSerializer(notifs, many=True).data)

@api_view(['POST'])
@permission_classes([IsAuthenticated])
def mark_read(request, pk):
    NotificationLog.objects.filter(id=pk, user=request.user).update(is_read=True)
    return Response({'detail':'Marked as read'})

@api_view(['POST'])
@permission_classes([IsAuthenticated])
def mark_all_read(request):
    NotificationLog.objects.filter(user=request.user, is_read=False).update(is_read=True)
    return Response({'detail':'All marked as read'})
