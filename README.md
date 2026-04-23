# UniStay 🏠
> Real-time student housing alert platform for Moi University

## Structure
```
unistay/
  backend/    Django REST API
  mobile/     Flutter Android app
  docs/       Setup guides
```

## Quick Start

### Backend
```bash
cd backend
cp .env.example .env    # Edit with your credentials
docker-compose up -d
# OR without Docker:
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

### Flutter
```bash
cd mobile
flutter pub get
# Add google-services.json to android/app/
flutter run
```

## API Docs
Visit http://localhost:8000/api/docs/ for Swagger UI

## Key Flows
1. Guest browses listings → sees masked contact
2. Student signs up via OTP → sets preferences → gets FCM alerts
3. Landlord posts vacancy → students notified (premium=instant, free=delayed)
4. Student pays KES 20 M-Pesa → unlocks contact for 2 hours
