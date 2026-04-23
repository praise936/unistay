# M-Pesa Integration Guide (Daraja API)

## 1. Create Daraja Account
1. Go to https://developer.safaricom.co.ke
2. Sign up and create an app
3. Get Consumer Key & Consumer Secret

## 2. Sandbox Testing
Use these test credentials:
- Shortcode: 174379
- Passkey: bfb279f9aa9bdbcf158e97dd71a467cd2e0c893059b10f78e6b72ada1ed2c919

Test phone: 254708374149

## 3. Environment Variables
```env
MPESA_CONSUMER_KEY=your-key
MPESA_CONSUMER_SECRET=your-secret
MPESA_SHORTCODE=174379
MPESA_PASSKEY=bfb279f9aa9bdbcf158e97dd71a467cd2e0c893059b10f78e6b72ada1ed2c919
MPESA_CALLBACK_URL=https://yourdomain.com/api/payments/mpesa/callback/
MPESA_ENV=sandbox  # Change to 'production' when live
```

## 4. Callback URL
Must be publicly accessible HTTPS URL.
For development, use ngrok: `ngrok http 8000`
Then set: `MPESA_CALLBACK_URL=https://your-ngrok-url/api/payments/mpesa/callback/`

## 5. Payment Flow
1. User clicks "Unlock Contact"
2. App calls POST /api/payments/initiate/
3. Backend sends STK Push to user's phone
4. User enters M-Pesa PIN
5. Safaricom calls our callback URL
6. Backend verifies payment → creates ContactUnlock record
7. App polls GET /api/unlocks/{id}/contact/ → returns full contact
