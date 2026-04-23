import firebase_admin
from firebase_admin import credentials, messaging
from django.conf import settings
import os

_initialized = False

def _init_firebase():
    global _initialized
    if not _initialized and not firebase_admin._apps:
        cred_path = settings.FIREBASE_CREDENTIALS_PATH
        if os.path.exists(cred_path):
            cred = credentials.Certificate(cred_path)
            firebase_admin.initialize_app(cred)
            _initialized = True

def send_to_token(token: str, title: str, body: str, data: dict = None):
    _init_firebase()
    if not _initialized:
        print(f"[FCM Mock] → {title}: {body}")
        return
    msg = messaging.Message(
        notification=messaging.Notification(title=title, body=body),
        data=data or {},
        token=token,
        android=messaging.AndroidConfig(priority='high'),
    )
    messaging.send(msg)

def send_to_topic(topic: str, title: str, body: str, data: dict = None):
    _init_firebase()
    if not _initialized:
        print(f"[FCM Topic:{topic}] → {title}: {body}")
        return
    msg = messaging.Message(
        notification=messaging.Notification(title=title, body=body),
        data=data or {},
        topic=topic,
    )
    messaging.send(msg)
