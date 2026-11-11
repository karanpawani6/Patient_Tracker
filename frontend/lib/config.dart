import 'package:flutter/foundation.dart';

/// App-wide settings kept in one place.
class AppConfig {
  /// Address of the FastAPI backend.
  /// - Web (Chrome): the backend runs on the same computer.
  /// - Android emulator: 10.0.2.2 is the emulator's name for the host computer.
  /// A real phone will need the laptop's LAN IP here instead.
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }
    return 'http://10.0.2.2:8000';
  }

  /// NFR-02: log the user out after this much time without any interaction.
  static const Duration inactivityLimit = Duration(minutes: 15);
}
