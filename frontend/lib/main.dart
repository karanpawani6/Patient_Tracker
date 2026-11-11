import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'router.dart';
import 'services/api_service.dart';
import 'services/token_storage.dart';
import 'state/auth_provider.dart';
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
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _api = ApiService();
    _auth = AuthProvider(_api, TokenStorage());
    _router = buildRouter(_auth);
    // Stay logged in: look for a saved token and validate it.
    _auth.loadSavedSession();
  }

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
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
      ],
      child: MaterialApp.router(
        title: 'Patient Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        routerConfig: _router,
        // `builder` wraps every screen, so these two apply app-wide.
        builder: (context, child) {
          // NFR-14: apply the user's saved text size (1.0 = normal).
          final scale = context.watch<AuthProvider>().user?.textScale ?? 1.0;
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
            ),
            // NFR-02: automatic logout after 15 minutes of inactivity.
            child: InactivityWatcher(child: child!),
          );
        },
      ),
    );
  }
}
