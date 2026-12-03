// Screenshot tool for UI work (not part of the normal `flutter test` run,
// because it lives outside test/). It draws the real screens with fake data
// and the real fonts, at a phone's size, and saves PNG files in
// test_screenshots/out/ (not committed):
//
//   flutter test test_screenshots --update-goldens
//
// Nothing here talks to the backend: FakeApi answers every call.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show debugDisableShadows;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:patient_tracker/l10n/l10n.dart';
import 'package:patient_tracker/models/appointment.dart';
import 'package:patient_tracker/services/phone_reminders.dart';
import 'package:patient_tracker/models/caregiver_link.dart';
import 'package:patient_tracker/models/admin_accounts.dart';
import 'package:patient_tracker/models/doctor.dart';
import 'package:patient_tracker/models/feedback.dart';
import 'package:patient_tracker/models/log_entry.dart';
import 'package:patient_tracker/models/patient_summary.dart';
import 'package:patient_tracker/models/staff.dart';
import 'package:patient_tracker/models/patient.dart';
import 'package:patient_tracker/models/user.dart';
import 'package:patient_tracker/models/visit.dart';
import 'package:patient_tracker/screens/home_shell.dart';
import 'package:patient_tracker/screens/login_screen.dart';
import 'package:patient_tracker/screens/register_screen.dart';
import 'package:patient_tracker/services/api_service.dart';
import 'package:patient_tracker/services/token_storage.dart';
import 'package:patient_tracker/state/auth_provider.dart';
import 'package:patient_tracker/state/settings_provider.dart';
import 'package:patient_tracker/theme.dart';

import 'fake_data.dart';
import 'fake_staff_data.dart';

class _NoStorage extends TokenStorage {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> save(String token) async {}
  @override
  Future<void> clear() async {}
}

class FakeApi extends ApiService {
  final String role;
  FakeApi(this.role);

  @override
  Future<LoginResult> login({
    required String identifier,
    required String password,
  }) async => LoginResult('t', User.fromJson(userJson(role)));

  @override
  Future<PatientRecord?> getMyRecord() async =>
      PatientRecord.fromJson(recordJson());

  @override
  Future<PatientRecord> getRecord(int patientId) async =>
      PatientRecord.fromJson(recordJson());

  @override
  Future<List<Visit>> getVisits(int patientId) async =>
      [for (final v in visitsJson()) Visit.fromJson(v)];

  @override
  Future<List<Appointment>> getReminders({int withinHours = 24}) async =>
      withinHours <= 24
          ? [Appointment.fromJson(appointmentJson(1, hoursFromNow: 20))]
          : [];

  @override
  Future<List<Appointment>> getAppointments(int patientId) async => [
    Appointment.fromJson(appointmentJson(1, hoursFromNow: 20)),
    Appointment.fromJson(appointmentJson(2, hoursFromNow: 24 * 6)),
    Appointment.fromJson(
      appointmentJson(3, hoursFromNow: -24 * 30, status: 'completed'),
    ),
  ];

  @override
  Future<List<Appointment>> getDoctorDay(DateTime day) async => [
    Appointment.fromJson(appointmentJson(1, hoursFromNow: 1)),
    Appointment.fromJson(appointmentJson(2, hoursFromNow: 2)),
  ];

  @override
  Future<List<DoctorProfile>> getDoctors() async =>
      [for (final d in doctorsJson()) DoctorProfile.fromJson(d)];

  @override
  Future<List<CaregiverLink>> getCaregiverLinks() async =>
      [for (final c in caregiverLinksJson()) CaregiverLink.fromJson(c)];

  @override
  Future<List<PatientSummary>> searchPatients(String query) async =>
      [for (final p in patientsJson()) PatientSummary.fromJson(p)];

  @override
  Future<List<PatientSummary>> searchMyPatients(String query) async =>
      [for (final p in patientsJson().take(2)) PatientSummary.fromJson(p)];

  @override
  Future<List<Staff>> getStaff({String? role, String query = ''}) async =>
      [for (final s in staffJson()) Staff.fromJson(s)];

  @override
  Future<List<AdminPatient>> getAdminPatients({
    String query = '',
    bool archived = false,
  }) async => [for (final p in patientsJson()) AdminPatient.fromJson(p)];

  @override
  Future<List<AffectedAppointment>> getAffectedAppointments() async => [];

  @override
  Future<FeedbackOverview> getFeedbackOverview({int? doctorId}) async =>
      FeedbackOverview.fromJson(feedbackJson());

  @override
  Future<List<LogEntry>> getLogs(
    LogFilter filter, {
    int? beforeId,
    int limit = 100,
  }) async => [for (final l in logsJson()) LogEntry.fromJson(l)];
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File(f).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

/// The Flutter SDK folder: the first parent of the running Dart program
/// that has bin/cache/artifacts (where the icon font is).
String get _flutterRoot {
  var dir = File(Platform.resolvedExecutable).parent;
  while (!Directory('${dir.path}/bin/cache/artifacts').existsSync()) {
    dir = dir.parent;
  }
  return dir.path;
}

Future<void> _loadFonts() async {
  await _loadFont('Roboto', ['assets/fonts/Roboto.ttf']);
  await _loadFont('NotoNastaliqUrdu', ['assets/fonts/NotoNastaliqUrdu.ttf']);
  await _loadFont('MaterialIcons', [
    '$_flutterRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  ]);
}

/// Builds the app around [home] with a signed-in [role] user.
Future<Widget> _app(String role, Widget home, {String language = 'en'}) async {
  final api = FakeApi(role);
  final settings = SettingsProvider(api);
  final auth = AuthProvider(api, _NoStorage(), settings);
  if (role != 'none') await auth.login('x', 'y');
  L10n.use(language);
  return MultiProvider(
    providers: [
      Provider<ApiService>.value(value: api),
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ChangeNotifierProvider<SettingsProvider>.value(value: settings),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    ),
  );
}

/// Phone size (logical 390 x 844) or a laptop browser (1280 x 800).
void _size(WidgetTester tester, {bool wide = false}) {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = wide
      ? const Size(1280 * 2, 800 * 2)
      : const Size(390 * 2, 844 * 2);
  addTearDown(tester.view.reset);
}

Future<void> _shot(
  WidgetTester tester,
  String name,
  String role,
  Widget home, {
  int tab = 0,
  bool wide = false,
  String language = 'en',
  double scroll = 0,
}) async {
  _size(tester, wide: wide);
  // flutter_test normally draws shadows as black outlines; draw real ones
  // for the pictures, and switch back at the end (the test checks that).
  debugDisableShadows = false;
  try {
    await _draw(tester, name, role, home, tab, language, scroll);
  } finally {
    debugDisableShadows = true;
  }
}

Future<void> _draw(
  WidgetTester tester,
  String name,
  String role,
  Widget home,
  int tab,
  String language,
  double scroll,
) async {
  await tester.runAsync(() async {
    await tester.pumpWidget(await _app(role, home, language: language));
  });
  await tester.pump();
  if (tab > 0) {
    final bar = find.byType(NavigationDestination);
    final rail = find.byType(NavigationRail);
    if (bar.evaluate().isNotEmpty) {
      await tester.tap(bar.at(tab));
    } else if (rail.evaluate().isNotEmpty) {
      final rails = find.descendant(
        of: rail,
        matching: find.byType(Icon),
      );
      await tester.tap(rails.at(tab));
    }
  }
  // Let fake futures finish and the screens settle.
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 300));
  }
  if (scroll != 0) {
    await tester.drag(find.byType(Scrollable).last, Offset(0, -scroll));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('out/$name.png'),
  );
}

void main() {
  setUpAll(() async {
    PhoneReminders.enabled = false;
    await _loadFonts();
  });

  testWidgets('login', (t) => _shot(t, 'login', 'none', const LoginScreen()));
  testWidgets(
    'register',
    (t) => _shot(t, 'register', 'none', const RegisterScreen()),
  );
  for (final (i, name) in [
    'records',
    'doctors',
    'caregivers',
    'appointments',
    'profile',
  ].indexed) {
    testWidgets(
      'patient $name',
      (t) => _shot(t, 'patient_${i}_$name', 'patient', const HomeShell(),
          tab: i),
    );
  }
  testWidgets(
    'patient records scrolled',
    (t) => _shot(t, 'patient_0_records_b', 'patient', const HomeShell(),
        scroll: 700),
  );
  testWidgets(
    'patient records scrolled more',
    (t) => _shot(t, 'patient_0_records_c', 'patient', const HomeShell(),
        scroll: 1500),
  );
  testWidgets(
    'patient records urdu',
    (t) => _shot(t, 'patient_0_records_ur', 'patient', const HomeShell(),
        language: 'ur'),
  );
  testWidgets(
    'patient wide',
    (t) => _shot(t, 'wide_patient_records', 'patient', const HomeShell(),
        wide: true),
  );
  for (final (role, tabs) in [
    ('doctor', ['today', 'patients', 'profile']),
    ('receptionist', ['patients', 'appointments']),
    ('admin', ['staff', 'patients', 'appointments', 'feedback', 'logs']),
  ]) {
    for (final (i, tab) in tabs.indexed) {
      testWidgets(
        '$role $tab',
        (t) => _shot(t, '${role}_${i}_$tab', role, const HomeShell(), tab: i),
      );
    }
  }
  testWidgets(
    'admin wide',
    (t) =>
        _shot(t, 'wide_admin_staff', 'admin', const HomeShell(), wide: true),
  );
}
