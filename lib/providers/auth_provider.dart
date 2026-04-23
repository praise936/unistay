import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../core/api_client.dart';

final authStateProvider = FutureProvider<User?>((ref) async {
  final storage = const FlutterSecureStorage();
  final token   = await storage.read(key: 'access_token');
  if (token == null) return null;
  try {
    final res  = await ApiClient.instance.get('/auth/me/');
    return User.fromJson(res.data);
  } catch (_) {
    return null;
  }
});

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(ref);
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final Ref _ref;
  AuthNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<Map<String,dynamic>> requestOtp(String phone) async {
    final res = await ApiClient.instance.post('/auth/otp/request/', data: {'phone_number': phone});
    return res.data;
  }

  Future<bool> verifyOtp(String phone, String code, {String? fcmToken}) async {
    final res = await ApiClient.instance.post('/auth/otp/verify/', data: {
      'phone_number': phone,
      'code': code,
      if (fcmToken != null) 'fcm_token': fcmToken,
    });
    await ApiClient.saveTokens(res.data['access'], res.data['refresh']);
    final user = User.fromJson(res.data['user']);
    state = AsyncValue.data(user);
    return res.data['is_new'] ?? false;
  }

  Future<void> logout() async {
    await ApiClient.clearTokens();
    state = const AsyncValue.data(null);
  }
}
