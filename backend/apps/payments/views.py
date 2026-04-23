from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated, AllowAny
from rest_framework.response import Response
from .models import Payment
from .mpesa import stk_push

@api_view(['POST'])
@permission_classes([IsAuthenticated])
def initiate_payment(request):
    phone      = request.data.get('phone_number', request.user.phone_number)
    purpose    = request.data.get('purpose', 'unlock')
    listing_id = request.data.get('listing_id')
    amount     = 20 if purpose == 'unlock' else 299

    try:
        result = stk_push(phone, amount, 'UniStay', f'UniStay {purpose}')
    except Exception as e:
        return Response({'detail': str(e)}, status=500)

    payment = Payment.objects.create(
        user=request.user,
        purpose=purpose,
        amount=amount,
        phone_number=phone,
        merchant_request=result.get('MerchantRequestID',''),
        checkout_request=result.get('CheckoutRequestID',''),
        listing_id=listing_id,
    )
    return Response({
        'payment_id':       str(payment.id),
        'checkout_request': payment.checkout_request,
        'detail':           'STK push sent to your phone',
    })

@api_view(['POST'])
@permission_classes([AllowAny])
def mpesa_callback(request):
    data     = request.data
    body     = data.get('Body', {}).get('stkCallback', {})
    code     = body.get('ResultCode', -1)
    checkout = body.get('CheckoutRequestID','')

    try:
        payment = Payment.objects.get(checkout_request=checkout)
    except Payment.DoesNotExist:
        return Response({'ResultCode': 0})

    if code == 0:
        items   = {i['Name']: i.get('Value') for i in body.get('CallbackMetadata',{}).get('Item',[])}
        payment.status        = 'success'
        payment.mpesa_receipt = items.get('MpesaReceiptNumber','')
        payment.save()

        # Trigger unlock or premium activation
        if payment.purpose == 'unlock' and payment.listing_id:
            from apps.unlocks.models import ContactUnlock
            ContactUnlock.objects.get_or_create(
                user=payment.user, listing_id=payment.listing_id,
                defaults={'payment': payment}
            )
        elif payment.purpose == 'premium':
            payment.user.is_premium = True
            payment.user.save()
    else:
        payment.status = 'failed'
        payment.save()

    return Response({'ResultCode': 0})
