import 'package:flutter/foundation.dart';

/// App-wide settings kept in one place.
class AppConfig {
  /// Set when building, e.g. for a real phone on the same Wi-Fi/hotspot
  /// (use the laptop's own Wi-Fi address, found with `ipconfig`):
  ///   flutter build apk --dart-define=API_URL=http://10.57.18.164:8000
  /// Empty when not given; then the defaults below are used.
  static const _apiUrl = String.fromEnvironment('API_URL');

  /// Address of the FastAPI backend.
  /// - API_URL given at build time: that one (real phone, deployed server).
  /// - Web (Chrome): the backend runs on the same computer.
  /// - Android emulator: 10.0.2.2 is the emulator's name for the host computer.
  static String get baseUrl {
    if (_apiUrl.isNotEmpty) {
      return _apiUrl;
    }
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }
    return 'http://10.0.2.2:8000';
  }

  /// NFR-02: log the user out after this much time without any interaction.
  static const Duration inactivityLimit = Duration(minutes: 15);
}
