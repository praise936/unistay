from rest_framework import serializers
from .models import User, StudentPreference

class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ['id','phone_number','name','email','role','is_premium','created_at']
        read_only_fields = ['id','role','is_premium','created_at']

class PreferenceSerializer(serializers.ModelSerializer):
    class Meta:
        model = StudentPreference
        fields = '__all__'
        read_only_fields = ['user']

class OTPRequestSerializer(serializers.Serializer):
    phone_number = serializers.CharField(max_length=15)

class OTPVerifySerializer(serializers.Serializer):
    phone_number = serializers.CharField(max_length=15)
    code         = serializers.CharField(max_length=6)
    fcm_token    = serializers.CharField(required=False, allow_blank=True)
