import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Spacer(),
            const Text('Never miss a
vacant house again.',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, height: 1.2)),
            const SizedBox(height: 16),
            Text('Get instant alerts when houses near Moi University become available.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
            const Spacer(),
            SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/auth/phone'),
                child: const Text('Get Started — It's Free'),
              )),
            const SizedBox(height: 12),
            Center(child: TextButton(
              onPressed: () => context.go('/'),
              child: Text('Browse as guest', style: TextStyle(color: Colors.grey.shade600)),
            )),
            const SizedBox(height: 16),
          ]),
        ),
      ),
    );
  }
}
