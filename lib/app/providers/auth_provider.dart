import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../services/api.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

/// Who is logged in on this phone. null = show the login screen.
class AuthNotifier extends AsyncNotifier<UserModel?> {
  /// Set when the server ended the login (new card, removed login, moved out)
  bool sessionEnded = false;

  @override
  Future<UserModel?> build() async {
    Api.onUnauthorized = _ended;
    final token = await StorageService.readToken();
    if (token == null) return null;
    Api.token = token;
    try {
      final user = await AuthService.me();
      if (!user.isTenant) {
        await _clear();
        return null;
      }
      return user;
    } on ApiException catch (e) {
      // No Wi-Fi: keep the token and let the screens show "try again"
      if (e.isNetwork) rethrow;
      await _clear();
      return null;
    }
  }

  Future<void> loginWithCard(String code, String phone) async {
    final (token, user) = await AuthService.tenantLogin(code, phone);
    Api.token = token;
    await StorageService.saveToken(token);
    sessionEnded = false;
    state = AsyncData(user);
  }

  Future<void> logout() async {
    await AuthService.logout();
    await _clear();
    state = const AsyncData(null);
  }

  Future<void> _clear() async {
    Api.token = null;
    await StorageService.deleteToken();
  }

  void _ended() {
    sessionEnded = true;
    _clear();
    state = const AsyncData(null);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, UserModel?>(
  AuthNotifier.new,
);
