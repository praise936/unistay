import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import '../../providers/auth_provider.dart';
import '../../services/notification_service.dart';
import '../../core/theme.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  bool _loading = false;

  Future<void> _verify(String code) async {
    setState(() => _loading = true);
    try {
      final fcmToken = await NotificationService.getToken();
      final isNew = await ref.read(authNotifierProvider.notifier)
          .verifyOtp(widget.phone, code, fcmToken: fcmToken);
      if (mounted) context.go(isNew ? '/onboarding' : '/');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid OTP. Please try again.')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: Padding(padding: const EdgeInsets.all(24), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Enter verification code',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Sent to ${widget.phone}'),
          const SizedBox(height: 40),
          Center(child: Pinput(
            length: 6,
            onCompleted: _loading ? null : _verify,
            defaultPinTheme: PinTheme(
              width: 52, height: 58,
              textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            focusedPinTheme: PinTheme(
              width: 52, height: 58,
              textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.primary, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          )),
          const SizedBox(height: 24),
          if (_loading) const Center(child: CircularProgressIndicator()),
        ],
      )),
    );
  }
}
