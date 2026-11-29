import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';
import '../models/user.dart';
import '../services/api_service.dart';

/// The app's language and text size (NFR-13, NFR-14), for the whole app.
///
/// Kept in two places:
/// - on this device (shared_preferences), so the login screen already
///   uses the right language before anyone logs in;
/// - on the user's account (PUT /auth/me/preferences), so the settings
///   follow the user to another phone or browser.
///
/// After login the account's values win (AuthProvider calls [applyFromUser]).
/// A change made while logged in is saved in both places.
class SettingsProvider extends ChangeNotifier {
  static const _languageKey = 'language';
  static const _textScaleKey = 'text_scale';

  /// The text sizes offered, from small to largest (1.0 = normal).
  static const textScales = [0.85, 1.0, 1.15, 1.3, 1.5];

  final ApiService _api;
  String _language = 'en';
  double _textScale = 1.0;

  /// True while someone is logged in; then changes go to the server too.
  bool _signedIn = false;

  SettingsProvider(this._api);

  /// Every change goes through here, so L10n.current (used where there is
  /// no BuildContext, e.g. validators) always matches the language shown.
  @override
  void notifyListeners() {
    L10n.use(_language);
    super.notifyListeners();
  }

  /// 'en' or 'ur'.
  String get language => _language;
  double get textScale => _textScale;
  bool get isUrdu => _language == 'ur';

  /// Runs once at startup: reads what this device saved last time.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _language = _validLanguage(prefs.getString(_languageKey));
      _textScale = _validScale(prefs.getDouble(_textScaleKey));
      notifyListeners();
    } catch (_) {
      // Storage unavailable (e.g. a private window): keep the defaults.
    }
  }

  /// After login or a restored session: use the account's settings.
  void applyFromUser(User user) {
    _signedIn = true;
    final language = _validLanguage(user.preferredLanguage);
    final scale = _validScale(user.textScale);
    if (language == _language && scale == _textScale) return;
    _language = language;
    _textScale = scale;
    notifyListeners();
    _saveLocally();
  }

  /// After logout: keep the settings on this device, stop saving to the server.
  void signedOut() {
    _signedIn = false;
  }

  /// Changes the language. Throws ApiException if the server could not
  /// save it (the change still applies on this device).
  Future<void> setLanguage(String language) async {
    language = _validLanguage(language);
    if (language == _language) return;
    _language = language;
    notifyListeners();
    await _save();
  }

  /// Changes the text size. [save] false only previews it (while a slider
  /// is being dragged); call again with save true when it is let go.
  Future<void> setTextScale(double scale, {bool save = true}) async {
    scale = _validScale(scale);
    if (scale != _textScale) {
      _textScale = scale;
      notifyListeners();
    }
    if (save) await _save();
  }

  Future<void> _save() async {
    await _saveLocally();
    if (_signedIn) {
      await _api.updatePreferences(
        language: _language,
        textScale: _textScale,
      );
    }
  }

  Future<void> _saveLocally() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, _language);
      await prefs.setDouble(_textScaleKey, _textScale);
    } catch (_) {}
  }

  static String _validLanguage(String? value) => value == 'ur' ? 'ur' : 'en';

  /// The nearest offered size, so an odd saved value cannot break layouts.
  static double _validScale(double? value) {
    if (value == null) return 1.0;
    return textScales.reduce(
        (a, b) => (a - value).abs() <= (b - value).abs() ? a : b);
  }
}
