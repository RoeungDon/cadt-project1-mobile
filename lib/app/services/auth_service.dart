import 'dart:io' show Platform;

import '../models/json.dart';
import '../models/user_model.dart';
import 'api.dart';

class AuthService {
  /// The code inside the login card QR. The card holds a link like https://host/qr#CODE
  static String? cardCode(String scanned) {
    var text = scanned.trim();
    if (text.contains('#')) text = text.substring(text.lastIndexOf('#') + 1);
    final fromQuery = Uri.tryParse(scanned.trim())?.queryParameters['token'];
    if (fromQuery != null && fromQuery.isNotEmpty) text = fromQuery;
    final ok = RegExp(r'^[A-Za-z0-9]{20,100}$').hasMatch(text);
    return ok ? text : null;
  }

  static String get deviceName {
    try {
      return Platform.isIOS ? 'iPhone (RTR app)' : 'Android (RTR app)';
    } catch (_) {
      return 'RTR app';
    }
  }

  /// POST /api/mobile/tenant-login -> token (90 days) + user
  static Future<(String, UserModel)> tenantLogin(
    String code,
    String phone,
  ) async {
    final body = await Api.post('mobile/tenant-login', {
      'token': code,
      'phone': phone,
      'device_name': deviceName,
    });
    final data = asMap(asMap(body)['data']);
    return (
      asStr(data['token']) ?? '',
      UserModel.fromJson(asMap(data['user'])),
    );
  }

  static Future<UserModel> me() async =>
      UserModel.fromJson(asMap(asMap(await Api.get('me'))['data']));

  static Future<void> logout() async {
    try {
      await Api.post('mobile/logout');
    } catch (_) {
      // Offline or already logged out: the token is removed from the phone anyway
    }
  }
}
