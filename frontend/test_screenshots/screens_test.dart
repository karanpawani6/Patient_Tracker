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
import 'package:patient_tracker/screens/account/change_login_dialogs.dart';
import 'package:patient_tracker/screens/admin/admin_patients_page.dart';
import 'package:patient_tracker/screens/appointments/book_appointment_screen.dart';
import 'package:patient_tracker/screens/home_shell.dart';
import 'package:patient_tracker/screens/verify_email_screen.dart';
import 'package:patient_tracker/screens/visits/visit_form_screen.dart';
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
  Future<List<AffectedAppointment>> getAffectedAppointments() async => [
    AffectedAppointment.fromJson({
      ...appointmentJson(1, hoursFromNow: 26),
      'problem': 'The doctor is on leave that day',
    }),
    AffectedAppointment.fromJson({
      ...appointmentJson(2, hoursFromNow: 50),
      'problem': "Outside the doctor's working hours",
    }),
  ];

  @override
  Future<List<Appointment>> getTodaysAppointments() async => [
    Appointment.fromJson(
      appointmentJson(3, hoursFromNow: -2, status: 'completed'),
    ),
    Appointment.fromJson(appointmentJson(1, hoursFromNow: 1)),
    Appointment.fromJson(
      appointmentJson(2, hoursFromNow: 2, status: 'cancelled'),
    ),
  ];

  @override
  Future<Slots> getDoctorSlots(int doctorId, DateTime day) async {
    final start = DateTime(day.year, day.month, day.day, 9);
    return Slots.fromJson({
      'doctor_id': doctorId,
      'doctor_name': 'Ayesha Khan',
      'slot_minutes': 30,
      'start_time': '09:00:00',
      'end_time': '13:00:00',
      'on_leave': false,
      'free': [
        for (final m in [0, 30, 90, 120, 150, 210])
          start.add(Duration(minutes: m)).toIso8601String(),
      ],
    });
  }

  @override
  Future<List<CaregiverLink>> getCaregiverLinksForAdmin(int caregiverId) async =>
      [
        for (final c in caregiverLinksJson())
          CaregiverLink.fromJson({...c, 'patient_name': 'Amina Siddiqui'}),
      ];

  @override
  Future<Visit> addVisit(
    int patientId,
    Map<String, dynamic> visit, {
    bool acknowledgeAllergyWarning = false,
  }) async => throw AllergyWarningException(
    'A prescribed medicine matches a recorded allergy',
    [AllergyWarning('Penicillin V', 'Penicillin', 'severe', 'Skin rash')],
  );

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
  Future<void> Function(WidgetTester)? action,
}) async {
  _size(tester, wide: wide);
  // flutter_test normally draws shadows as black outlines; draw real ones
  // for the pictures, and switch back at the end (the test checks that).
  debugDisableShadows = false;
  try {
    await _draw(tester, name, role, home, tab, language, scroll, action);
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
  Future<void> Function(WidgetTester)? action,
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
  // Extra steps for a picture: tap a tab, open a dialog, fill a form.
  if (action != null) {
    await action(tester);
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 300));
    }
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

  // ---- newer screens (email verification, admin tabs, account changes,
  // caregiver access, visit form with the allergy warning, booking) ----
  Future<void> openDialog(WidgetTester t, Widget dialog) async {
    showDialog<void>(
      context: t.element(find.byType(Scaffold).first),
      builder: (_) => dialog,
    );
  }

  testWidgets(
    'verify email',
    (t) => _shot(t, 'verify_email', 'none',
        const VerifyEmailScreen(email: 'amina@example.com')),
  );
  testWidgets(
    'admin needs attention',
    (t) => _shot(t, 'admin_2_appointments_attention', 'admin',
        const HomeShell(), tab: 2,
        action: (t) => t.tap(find.text('Needs attention'))),
  );
  testWidgets(
    'patient change email',
    (t) => _shot(t, 'patient_change_email', 'patient', const HomeShell(),
        tab: 4, action: (t) => openDialog(t, const ChangeEmailDialog())),
  );
  testWidgets(
    'admin caregiver access',
    (t) => _shot(t, 'admin_caregiver_access', 'admin', const HomeShell(),
        tab: 1,
        action: (t) => openDialog(
              t,
              CaregiverAccessDialog(
                caregiver: CaregiverAccount.fromJson({
                  'id': 9,
                  'full_name': 'Omar Siddiqui',
                  'email': 'omar@example.com',
                  'phone': '03111234567',
                  'is_active': true,
                  'created_at': '2026-11-29T10:00:00+05:00',
                  'approved_patients': 1,
                }),
              ),
            )),
  );
  testWidgets(
    'book appointment',
    (t) => _shot(t, 'patient_book_appointment', 'patient',
        const BookAppointmentScreen(
          patientId: 7,
          patientName: 'Amina Siddiqui',
          initialDoctorId: 4,
        )),
  );
  Widget visitForm() {
    final record = PatientRecord.fromJson(recordJson());
    return VisitFormScreen(
      patientId: 7,
      patientName: 'Amina Siddiqui',
      conditions: record.entries[RecordSection.conditions]!,
      allergies: record.entries[RecordSection.allergies]!,
    );
  }

  Future<void> fillVisit(WidgetTester t) async {
    await t.enterText(find.byType(TextFormField).at(0), 'Throat infection');
    await t.tap(find.text('Add medicine'));
    await t.pump(const Duration(milliseconds: 300));
    final boxes = find.byType(TextFormField);
    await t.enterText(boxes.at(2), 'Penicillin V');
    await t.enterText(boxes.at(3), '250 mg');
    await t.enterText(boxes.at(4), 'Twice a day');
    await t.pump(const Duration(milliseconds: 300));
  }

  testWidgets(
    'doctor visit form',
    (t) => _shot(t, 'doctor_visit_form', 'doctor', visitForm(),
        action: fillVisit),
  );
  testWidgets(
    'doctor allergy warning',
    (t) => _shot(t, 'doctor_allergy_warning', 'doctor', visitForm(),
        action: (t) async {
          await fillVisit(t);
          final save = find.text('Save visit');
          await t.dragUntilVisible(
            save,
            find.byType(Scrollable).first,
            const Offset(0, -250),
          );
          await t.tap(save);
        }),
  );
}
