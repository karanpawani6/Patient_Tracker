import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:patient_tracker/models/admin_patient.dart';
import 'package:patient_tracker/models/staff.dart';
import 'package:patient_tracker/screens/admin/admin_patients_page.dart';
import 'package:patient_tracker/services/api_service.dart';

Map<String, dynamic> patientJson(int? doctorId, String? doctorName, int upcoming) => {
      'id': 7,
      'patient_code': 'PT-000007',
      'full_name': 'Sana Ali',
      'date_of_birth': '1990-03-07',
      'age': 36,
      'gender': 'female',
      'blood_group': 'O+',
      'phone': null,
      'email': null,
      'address': null,
      'has_account': true,
      'registered_by': 3,
      'registered_by_name': 'Sana Ali',
      'created_at': '2026-11-20T10:00:00+05:00',
      'assigned_doctor_id': doctorId,
      'assigned_doctor_name': doctorName,
      'upcoming_appointments': upcoming,
    };

Staff doctor(int id, String name, {bool active = true}) => Staff.fromJson({
      'id': id,
      'full_name': name,
      'email': null,
      'phone': '03001234567',
      'role': 'doctor',
      'is_active': active,
      'created_at': '2026-11-20T10:00:00+05:00',
      'specialization': 'General physician',
      'license_number': 'L$id',
      'patient_count': 3,
    });

class FakeApi extends ApiService {
  final AdminPatient patient;
  int? assignedTo;
  FakeApi(this.patient);

  @override
  Future<List<AdminPatient>> getAdminPatients({
    String query = '',
    bool unassigned = false,
  }) async =>
      [patient];

  @override
  Future<List<Staff>> getStaff({String? role, String query = ''}) async => [
        doctor(1, 'Ahmed Raza'),
        doctor(2, 'Other Doctor'),
        doctor(3, 'Gone Doctor', active: false),
      ];

  @override
  Future<int> assignDoctor(int patientId, int doctorId) async {
    assignedTo = doctorId;
    return patient.upcomingAppointments;
  }
}

Future<FakeApi> openPage(WidgetTester tester, AdminPatient p) async {
  final api = FakeApi(p);
  await tester.pumpWidget(Provider<ApiService>.value(
    value: api,
    child: const MaterialApp(home: Scaffold(body: AdminPatientsPage())),
  ));
  await tester.pumpAndSettle();
  return api;
}

void main() {
  testWidgets('changing the doctor warns about cancelled appointments',
      (tester) async {
    final api = await openPage(
        tester, AdminPatient.fromJson(patientJson(1, 'Ahmed Raza', 2)));
    expect(find.text('Dr. Ahmed Raza'), findsOneWidget);

    await tester.tap(find.text('Sana Ali · PT-000007'));
    await tester.pumpAndSettle();
    expect(find.text('Current doctor: Dr. Ahmed Raza'), findsOneWidget);
    // Same doctor still selected: nothing to save.
    final button = find.widgetWithText(FilledButton, 'Change doctor');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    // A deactivated doctor is not offered.
    expect(find.textContaining('Gone Doctor'), findsNothing);
    await tester.tap(find.textContaining('Dr. Other Doctor').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('2 upcoming appointments with them will be cancelled'),
        findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(api.assignedTo, 2);
    expect(find.text('Doctor changed. 2 upcoming appointments were cancelled.'),
        findsOneWidget);
  });

  testWidgets('a patient without a doctor gets one assigned, no warning',
      (tester) async {
    final api = await openPage(
        tester, AdminPatient.fromJson(patientJson(null, null, 0)));
    expect(find.text('No doctor yet: tap to assign'), findsOneWidget);

    await tester.tap(find.text('Sana Ali · PT-000007'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Dr. Ahmed Raza').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('will no longer be able'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Assign doctor'));
    await tester.pumpAndSettle();
    expect(api.assignedTo, 1);
    expect(find.text('Doctor assigned to Sana Ali'), findsOneWidget);
  });
}
