import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The login token lives in the iOS Keychain / Android Keystore, never in plain files.
class StorageService {
  static const _store = FlutterSecureStorage();
  static const _tokenKey = 'rtr_token';
  static const _langKey = 'rtr_lang';

  static Future<String?> readToken() => _store.read(key: _tokenKey);
  static Future<void> saveToken(String token) =>
      _store.write(key: _tokenKey, value: token);
  static Future<void> deleteToken() => _store.delete(key: _tokenKey);

  static Future<String?> readLang() => _store.read(key: _langKey);
  static Future<void> saveLang(String lang) =>
      _store.write(key: _langKey, value: lang);
}
