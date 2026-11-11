import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Saves the login token on the device so the user stays logged in after
/// closing the app (or refreshing the page).
///
/// flutter_secure_storage encrypts the value: Android Keystore on Android,
/// and an encrypted entry in the browser's local storage on web.
class TokenStorage {
  static const String _key = 'access_token';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } catch (_) {
      // Storage can be unavailable (for example a private browser window).
      // Treat that as "no saved token": the user simply logs in again.
      return null;
    }
  }

  Future<void> save(String token) async {
    try {
      await _storage.write(key: _key, value: token);
    } catch (_) {}
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }
}
