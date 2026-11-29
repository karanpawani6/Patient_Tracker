import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:patient_tracker/models/staff.dart';
import 'package:patient_tracker/screens/admin/staff_form_screen.dart';
import 'package:patient_tracker/services/api_service.dart';

Map<String, dynamic> staffJson(String role, Map<String, dynamic> values) => {
      'id': 9,
      'full_name': values['full_name'],
      'email': values['email'],
      'phone': values['phone'],
      'role': role,
      'is_active': true,
      'created_at': '2026-11-29T10:00:00+05:00',
      'specialization': values['specialization'],
      'license_number': values['license_number'],
      'upcoming_appointments': 0,
    };

/// Records what the form sends instead of calling the server.
class FakeApi extends ApiService {
  Map<String, dynamic>? sent;

  @override
  Future<Staff> createStaff(Map<String, dynamic> values) async {
    sent = values;
    return Staff.fromJson(staffJson(values['role'] as String, values));
  }
}

Future<FakeApi> openForm(WidgetTester tester) async {
  final api = FakeApi();
  // A tall test screen, so the whole form (with error messages) fits and
  // the button can be tapped without scrolling.
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(Provider<ApiService>.value(
    value: api,
    child: const MaterialApp(home: StaffFormScreen()),
  ));
  return api;
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<void> submit(WidgetTester tester) async {
  await tester.tap(find.text('Create account'));
  await tester.pump();
}

void main() {
  test('Staff.fromJson and labels', () {
    final s = Staff.fromJson(staffJson('doctor', {
      'full_name': 'Ahmed Raza',
      'email': 'a@x.com',
      'phone': '03001234567',
      'specialization': 'Cardiology',
      'license_number': 'PMDC-1',
    }));
    expect(s.displayName, 'Dr. Ahmed Raza');
    expect(s.roleLabel, 'Doctor');
    expect(s.contact, 'a@x.com · 03001234567');
  });

  testWidgets('a doctor needs specialization and licence', (tester) async {
    final api = await openForm(tester);
    await tester.enterText(field('Full name'), 'Ahmed Raza');
    await tester.enterText(field('Email'), 'ahmed@test.com');
    await tester.enterText(field('First password'), 'password123');
    await submit(tester);
    expect(find.text('Enter the specialization'), findsOneWidget);
    expect(find.text('Enter the licence number'), findsOneWidget);
    expect(api.sent, isNull);

    await tester.enterText(field('Specialization'), 'Cardiology');
    await tester.enterText(field('Licence number (PMDC)'), 'PMDC-1');
    await submit(tester);
    expect(api.sent, {
      'full_name': 'Ahmed Raza',
      'email': 'ahmed@test.com',
      'phone': null,
      'specialization': 'Cardiology',
      'license_number': 'PMDC-1',
      'role': 'doctor',
      'password': 'password123',
    });
  });

  testWidgets('a receptionist has no doctor fields; email or phone needed',
      (tester) async {
    final api = await openForm(tester);
    await tester.tap(find.text('Receptionist'));
    await tester.pump();
    expect(field('Specialization'), findsNothing);

    await tester.enterText(field('Full name'), 'Rabia');
    await tester.enterText(field('First password'), 'password123');
    await submit(tester);
    expect(find.text('Enter an email or a phone number'), findsOneWidget);

    await tester.enterText(field('Phone number'), '0300-123 4567');
    await submit(tester);
    expect(api.sent?['role'], 'receptionist');
    expect(api.sent?['phone'], '03001234567');
    expect(api.sent?['specialization'], isNull);
  });
}
