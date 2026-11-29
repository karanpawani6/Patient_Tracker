import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'l10n/l10n.dart';
import 'router.dart';
import 'services/api_service.dart';
import 'services/token_storage.dart';
import 'state/auth_provider.dart';
import 'state/settings_provider.dart';
import 'widgets/inactivity_watcher.dart';

void main() {
  runApp(const PatientTrackerApp());
}

/// The root of the app. It creates the long-lived objects once
/// (API client, auth state, router) and wires them together.
class PatientTrackerApp extends StatefulWidget {
  const PatientTrackerApp({super.key});

  @override
  State<PatientTrackerApp> createState() => _PatientTrackerAppState();
}

class _PatientTrackerAppState extends State<PatientTrackerApp> {
  late final ApiService _api;
  late final AuthProvider _auth;
  late final SettingsProvider _settings;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _api = ApiService();
    _settings = SettingsProvider(_api);
    _auth = AuthProvider(_api, TokenStorage(), _settings);
    _router = buildRouter(_auth);
    // First this device's language and text size, then the saved login
    // (whose account settings replace them).
    _settings.load().then((_) => _auth.loadSavedSession());
  }

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Provider makes _auth and _api reachable from any widget below with
    // context.watch<AuthProvider>() or context.read<ApiService>().
    return MultiProvider(
      providers: [
        Provider<ApiService>.value(value: _api),
        ChangeNotifierProvider<AuthProvider>.value(value: _auth),
        ChangeNotifierProvider<SettingsProvider>.value(value: _settings),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp.router(
          onGenerateTitle: (context) => context.t.appTitle,
          debugShowCheckedModeBanner: false,
          // NFR-13: English or Urdu. With Urdu, Flutter lays every screen out
          // right to left by itself (text, menus, back arrows, navigation).
          locale: Locale(settings.language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            colorSchemeSeed: Colors.teal,
            useMaterial3: true,
            // English and numbers in Roboto; letters Roboto does not have
            // (Urdu) in Nastaliq. Both are bundled (pubspec.yaml), because a
            // browser cannot use Windows' own fonts.
            fontFamily: 'Roboto',
            fontFamilyFallback: const ['NotoNastaliqUrdu'],
          ),
          routerConfig: _router,
          // `builder` wraps every screen, so these two apply app-wide.
          builder: (context, child) {
            // NFR-14: the text size chosen in the app, on top of the
            // phone's own accessibility text size (1.0 = normal).
            final scale = context.watch<SettingsProvider>().textScale;
            final system = MediaQuery.textScalerOf(context).scale(14) / 14;
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear((system * scale).clamp(0.8, 2.5)),
              ),
              // NFR-02: automatic logout after 15 minutes of inactivity.
              child: InactivityWatcher(child: child!),
            );
          },
        ),
      ),
    );
  }
}
