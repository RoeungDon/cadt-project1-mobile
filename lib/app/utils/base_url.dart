import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

/// Where the RTR Room API is.
/// Debug: Android emulator reaches the Mac at 10.0.2.2, iOS simulator at localhost.
/// Real phone: flutter run --dart-define=API_BASE_URL=https://192.168.x.x:8443/api
class BaseUrl {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get api {
    if (_override.isNotEmpty) return _override;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://localhost:8000/api';
  }

  /// http://10.0.2.2:8000 (no /api)
  static String get origin => Uri.parse(api).origin;

  /// Laravel writes links with its own address (APP_URL, e.g. http://localhost:8000).
  /// The phone must use the address it can reach, so keep the path and query and change the host.
  /// Signed photo links still work: Laravel checks only the path and query.
  static String? fix(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('/')) return '$origin$url';
    final link = Uri.tryParse(url);
    if (link == null || !link.hasScheme) return '$origin/$url';
    final base = Uri.parse(origin);
    return link
        .replace(scheme: base.scheme, host: base.host, port: base.port)
        .toString();
  }
}
