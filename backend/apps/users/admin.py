from django.contrib import admin
from .models import User, OTPCode, StudentPreference, DeviceSession
admin.site.register(User)
admin.site.register(OTPCode)
admin.site.register(StudentPreference)
admin.site.register(DeviceSession)
