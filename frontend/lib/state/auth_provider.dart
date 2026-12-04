import 'package:flutter/foundation.dart';

import '../l10n/l10n.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/phone_reminders.dart';
import '../services/token_storage.dart';
import 'settings_provider.dart';

/// The three situations the app can be in.
enum AuthStatus {
  /// App just started: we are still checking for a saved token.
  loading,
  signedOut,
  signedIn,
}

/// Holds "who is logged in" for the whole app.
///
/// It is a ChangeNotifier: whenever it calls notifyListeners(), every widget
/// that watches it (and the router) rebuilds. That is how logging in or out
/// instantly switches the screen.
class AuthProvider extends ChangeNotifier {
  final ApiService _api;
  final TokenStorage _storage;

  /// Gets the account's language and text size after login (NFR-13, NFR-14).
  final SettingsProvider? _settings;

  AuthStatus _status = AuthStatus.loading;
  User? _user;
  String? _notice;

  AuthProvider(this._api, this._storage, [this._settings]) {
    // If any request comes back 401 while we are logged in, log out.
    _api.onUnauthorized = () {
      if (_status == AuthStatus.signedIn) {
        logout(reason: L10n.current.sessionExpired);
      }
    };
  }

  AuthStatus get status => _status;
  User? get user => _user;
  bool get isSignedIn => _status == AuthStatus.signedIn;

  /// A message for the login screen explaining why the user was logged out.
  String? get notice => _notice;

  /// Runs once at startup: if a token was saved earlier, check it is still
  /// valid by asking the server who it belongs to (GET /auth/me).
  Future<void> loadSavedSession() async {
    final token = await _storage.read();
    if (token == null) {
      _setSignedOut();
      return;
    }

    _api.setToken(token);
    try {
      _user = await _api.getMe();
      _settings?.applyFromUser(_user!);
      _status = AuthStatus.signedIn;
      notifyListeners();
    } on ApiException catch (e) {
      _api.setToken(null);
      if (e.statusCode == 401) {
        // Token expired or account deactivated: throw the token away.
        await _storage.clear();
        _setSignedOut(notice: L10n.current.sessionExpired);
      } else {
        // Server unreachable: keep the token for next time, show login.
        _setSignedOut(notice: e.message);
      }
    }
  }

  /// Logs in. Throws ApiException (with a readable message) on failure.
  Future<void> login(String identifier, String password) async {
    final result = await _api.login(identifier: identifier, password: password);
    _api.setToken(result.token);
    await _storage.save(result.token);
    _user = result.user;
    _settings?.applyFromUser(result.user);
    _notice = null;
    _status = AuthStatus.signedIn;
    notifyListeners();
  }

  /// Creates the account, then logs straight in with the same details.
  /// Returns false when the account was made with an email: it must be
  /// verified with the emailed code first (the caller opens that screen),
  /// so nobody is logged in yet.
  Future<bool> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
    required String role,
  }) async {
    final user = await _api.register(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
      role: role,
    );
    if (!user.emailVerified) return false;
    await login(email ?? phone!, password);
    return true;
  }

  /// Logs out: forget the token everywhere and show the login screen.
  /// The server keeps no session, so there is nothing to call there.
  /// [reason] is given for automatic logouts (inactivity, expired login);
  /// none means the user pressed Logout, and only then are the phone's
  /// appointment reminders removed (Step 9F, see phone_reminders.dart).
  Future<void> logout({String? reason}) async {
    _api.setToken(null);
    _setSignedOut(notice: reason);
    await _storage.clear();
    if (reason == null) await PhoneReminders.clear();
  }

  /// The account's details changed (new login email or phone).
  void updateUser(User user) {
    _user = user;
    notifyListeners();
  }

  void clearNotice() {
    if (_notice == null) return;
    _notice = null;
    notifyListeners();
  }

  void _setSignedOut({String? notice}) {
    _settings?.signedOut();
    _user = null;
    _notice = notice;
    _status = AuthStatus.signedOut;
    notifyListeners();
  }
}
