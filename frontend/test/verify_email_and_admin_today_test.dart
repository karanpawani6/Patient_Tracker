// Email verification on signup, and the admin's "Today" appointments tab.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/l10n/l10n.dart';
import 'package:patient_tracker/models/appointment.dart';
import 'package:patient_tracker/models/user.dart';
import 'package:patient_tracker/screens/admin/admin_appointments_page.dart';
import 'package:patient_tracker/screens/verify_email_screen.dart';
import 'package:patient_tracker/services/api_service.dart';
import 'package:patient_tracker/state/settings_provider.dart';
import 'package:provider/provider.dart';

Map<String, dynamic> appointmentJson(int id, DateTime start, String status) => {
  'id': id,
  'patient_id': 7,
  'patient_code': 'PT-000007',
  'patient_name': 'Sana Ali',
  'doctor_id': 3,
  'doctor_name': 'Ahmed Raza',
  'start_time': start.toIso8601String(),
  'end_time': start.add(const Duration(minutes: 30)).toIso8601String(),
  'status': status,
  'reason': null,
  'booked_by_name': 'Sana Ali',
  'created_at': '2026-12-01T10:00:00+05:00',
};

class FakeApi extends ApiService {
  final verified = <String>[];
  final resent = <String>[];
  final cancelled = <int>[];
  late List<Appointment> today = [
    Appointment.fromJson(
      appointmentJson(
        1,
        DateTime.now().subtract(const Duration(hours: 1)),
        'cancelled',
      ),
    ),
    Appointment.fromJson(
      appointmentJson(
        2,
        DateTime.now().add(const Duration(hours: 1)),
        'booked',
      ),
    ),
  ];

  @override
  Future<String> verifyEmail({
    required String email,
    required String code,
  }) async {
    if (code != '123456') {
      throw const ApiException(
        'The code is wrong or has expired. Request a new code.',
        statusCode: 400,
      );
    }
    verified.add(email);
    return 'Your email is verified. You can log in now.';
  }

  @override
  Future<String> resendVerification(String email) async {
    resent.add(email);
    return 'If this email is waiting for verification, we have sent a new '
        '6-digit code to it. It is valid for 10 minutes.';
  }

  @override
  Future<List<Appointment>> getTodaysAppointments() async => today;

  @override
  Future<void> cancelAppointment(int appointmentId) async {
    cancelled.add(appointmentId);
    today = [
      for (final a in today)
        a.id == appointmentId
            ? Appointment.fromJson(
                appointmentJson(a.id, a.startTime, 'cancelled'),
              )
            : a,
    ];
  }
}

Future<FakeApi> pump(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = FakeApi();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiService>.value(value: api),
        // The login-style screens show the language switch.
        ChangeNotifierProvider(create: (_) => SettingsProvider(api)),
      ],
      child: MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(body: page),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return api;
}

void main() {
  test('User reads email_verified, true when missing', () {
    final base = {
      'id': 1,
      'full_name': 'A',
      'email': 'a@test.com',
      'phone': null,
      'role': 'patient',
    };
    expect(User.fromJson(base).emailVerified, isTrue);
    expect(
      User.fromJson({...base, 'email_verified': false}).emailVerified,
      isFalse,
    );
  });

  testWidgets('verify screen: wrong code, right code, resend after 60 s', (
    tester,
  ) async {
    final api = await pump(
      tester,
      const VerifyEmailScreen(email: 'new@test.com'),
    );
    expect(find.text('Verify your email'), findsOneWidget);
    expect(find.textContaining('new@test.com'), findsWidgets);

    // A code was just sent: "Resend" waits a minute.
    expect(find.text('Resend code in 60 s'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), '000000');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.textContaining('wrong or has expired'), findsOneWidget);

    await tester.pump(const Duration(seconds: 60));
    await tester.tap(find.text('Resend code'));
    await tester.pumpAndSettle();
    expect(api.resent, ['new@test.com']);
    expect(find.text('Resend code in 60 s'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(api.verified, ['new@test.com']);
    expect(find.text('Email verified'), findsOneWidget);
  });

  testWidgets('verify screen from login sends a new code at once', (
    tester,
  ) async {
    final api = await pump(
      tester,
      const VerifyEmailScreen(email: 'old@test.com', sendCodeFirst: true),
    );
    expect(api.resent, ['old@test.com']);
  });

  testWidgets('admin Today tab lists today and cancels after confirming', (
    tester,
  ) async {
    final api = await pump(tester, const AdminAppointmentsPage());
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Needs attention'), findsOneWidget);
    expect(find.text("Today's appointments"), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Booked'), findsOneWidget);

    // Only the upcoming booked one can be cancelled.
    expect(
      find.widgetWithText(OutlinedButton, 'Cancel appointment'),
      findsOneWidget,
    );

    // "Keep it" changes nothing.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel appointment'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel this appointment?'), findsOneWidget);
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(api.cancelled, isEmpty);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel appointment'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel appointment'));
    await tester.pumpAndSettle();
    expect(api.cancelled, [2]);
    expect(find.text('Cancelled'), findsNWidgets(2));
    expect(
      find.widgetWithText(OutlinedButton, 'Cancel appointment'),
      findsNothing,
    );
  });
}
