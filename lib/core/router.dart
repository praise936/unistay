import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../screens/splash_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/home_screen.dart';
import '../screens/listing_detail_screen.dart';
import '../screens/auth/phone_auth_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/student/student_dashboard_screen.dart';
import '../screens/landlord/landlord_dashboard_screen.dart';
import '../screens/landlord/create_listing_screen.dart';
import '../providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isAuth = authState.value != null;
      final onAuthPages = state.matchedLocation.startsWith('/auth');
      if (!isAuth && !onAuthPages && state.matchedLocation != '/splash' &&
          state.matchedLocation != '/' && state.matchedLocation != '/onboarding') {
        return null; // Allow guest browsing
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash',    builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding',builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/',           builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: '/listing/:id',
        builder: (_, state) => ListingDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(path: '/auth/phone', builder: (_, __) => const PhoneAuthScreen()),
      GoRoute(
        path: '/auth/otp',
        builder: (_, state) => OtpScreen(phone: state.extra as String),
      ),
      GoRoute(path: '/notifications',      builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: '/student/dashboard',  builder: (_, __) => const StudentDashboardScreen()),
      GoRoute(path: '/landlord/dashboard', builder: (_, __) => const LandlordDashboardScreen()),
      GoRoute(path: '/landlord/create',    builder: (_, __) => const CreateListingScreen()),
    ],
  );
});
