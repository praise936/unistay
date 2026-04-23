import random, string
from django.utils import timezone
from datetime import timedelta
from rest_framework import generics, status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken
from .models import User, OTPCode, StudentPreference
from .serializers import UserSerializer, PreferenceSerializer, OTPRequestSerializer, OTPVerifySerializer

def _generate_otp():
    return ''.join(random.choices(string.digits, k=6))

def _send_otp_sms(phone, code):
    # TODO: Integrate Africa's Talking or Twilio SMS gateway
    print(f"[SMS] Sending OTP {code} to {phone}")

@api_view(['POST'])
@permission_classes([AllowAny])
def request_otp(request):
    ser = OTPRequestSerializer(data=request.data)
    ser.is_valid(raise_exception=True)
    phone = ser.validated_data['phone_number']
    code  = _generate_otp()
    OTPCode.objects.create(phone_number=phone, code=code)
    _send_otp_sms(phone, code)
    return Response({'detail': 'OTP sent'})

@api_view(['POST'])
@permission_classes([AllowAny])
def verify_otp(request):
    ser = OTPVerifySerializer(data=request.data)
    ser.is_valid(raise_exception=True)
    phone     = ser.validated_data['phone_number']
    code      = ser.validated_data['code']
    fcm_token = ser.validated_data.get('fcm_token','')

    cutoff = timezone.now() - timedelta(minutes=10)
    otp = OTPCode.objects.filter(
        phone_number=phone, code=code, is_used=False, created_at__gte=cutoff
    ).first()

    if not otp:
        return Response({'detail': 'Invalid or expired OTP'}, status=400)

    otp.is_used = True
    otp.save()

    user, created = User.objects.get_or_create(phone_number=phone)
    if fcm_token:
        user.fcm_token = fcm_token
        user.save()

    refresh = RefreshToken.for_user(user)
    return Response({
        'access':  str(refresh.access_token),
        'refresh': str(refresh),
        'user':    UserSerializer(user).data,
        'is_new':  created,
    })

@api_view(['GET','PATCH'])
@permission_classes([IsAuthenticated])
def me(request):
    if request.method == 'GET':
        return Response(UserSerializer(request.user).data)
    ser = UserSerializer(request.user, data=request.data, partial=True)
    ser.is_valid(raise_exception=True)
    ser.save()
    return Response(ser.data)

@api_view(['GET','PUT'])
@permission_classes([IsAuthenticated])
def preferences(request):
    pref, _ = StudentPreference.objects.get_or_create(user=request.user)
    if request.method == 'GET':
        return Response(PreferenceSerializer(pref).data)
    ser = PreferenceSerializer(pref, data=request.data, partial=True)
    ser.is_valid(raise_exception=True)
    ser.save()
    return Response(ser.data)

@api_view(['POST'])
@permission_classes([IsAuthenticated])
def update_fcm(request):
    token = request.data.get('fcm_token','')
    request.user.fcm_token = token
    request.user.save()
    return Response({'detail':'FCM token updated'})
