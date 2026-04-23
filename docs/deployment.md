# Deployment Guide

## Backend (Ubuntu VPS / Railway / Render)

### Using Docker Compose (Recommended)
```bash
git clone your-repo
cd unistay/backend
cp .env.example .env
# Edit .env with production values
docker-compose up -d
```

### Manual Ubuntu Setup
```bash
sudo apt update && sudo apt install python3-pip postgresql nginx redis-server
pip install -r requirements.txt
python manage.py migrate
python manage.py collectstatic
# Use gunicorn + nginx (see nginx config below)
```

### Nginx Config
```nginx
server {
    listen 80;
    server_name yourdomain.com;

    location /static/ { alias /app/staticfiles/; }
    location /media/  { alias /app/media/; }

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

## Flutter App (Google Play Store)

### Build Release APK
```bash
cd mobile
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Build App Bundle (Play Store)
```bash
flutter build appbundle --release
```

### Key Store (Sign the app)
```bash
keytool -genkey -v -keystore unistay-key.jks -alias unistay -keyalg RSA -keysize 2048 -validity 10000
```
