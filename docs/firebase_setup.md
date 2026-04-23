# Firebase Setup Guide

## 1. Create Firebase Project
1. Go to https://console.firebase.google.com
2. Create project: "UniStay"
3. Enable Google Analytics (optional)

## 2. Android App Setup
1. Add Android app with package name: `com.unistay.app`
2. Download `google-services.json`
3. Place it in `mobile/android/app/`

## 3. Enable Firebase Cloud Messaging
1. Firebase Console → Cloud Messaging
2. FCM is enabled by default for new projects

## 4. Django Backend (Service Account)
1. Firebase Console → Project Settings → Service Accounts
2. Generate new private key → Download JSON
3. Save as `backend/firebase-credentials.json`
4. Set in `.env`: `FIREBASE_CREDENTIALS_PATH=firebase-credentials.json`

## 5. Topic Subscriptions
Students are auto-subscribed to topics based on preferences.
Topics format: `location_{area}`, `budget_{range}`, `type_{house_type}`

## 6. Testing
Use Firebase Console → Cloud Messaging → Send test message
Or use the Django admin to trigger test notifications.
