import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/models/admin_accounts.dart';
import 'package:patient_tracker/models/patient.dart';

void main() {
  final patientJson = {
    'id': 4,
    'patient_code': 'PT-000004',
    'full_name': 'Sara Ali',
    'date_of_birth': '1990-05-01',
    'age': 36,
    'gender': 'female',
    'blood_group': 'A+',
    'phone': '03001234567',
    'email': null,
    'address': null,
    'has_account': false,
    'registered_by': 3,
    'registered_by_name': 'Reception',
    'created_at': '2026-11-29T10:00:00+05:00',
    'is_archived': true,
    'user_id': null,
    'account_active': null,
    'upcoming_appointments': 0,
  };

  test('AdminPatient reads a walk-in with an archived record', () {
    final p = AdminPatient.fromJson(patientJson);
    expect(p.id, 4);
    expect(p.summary.patientCode, 'PT-000004');
    expect(p.isArchived, isTrue);
    expect(p.hasAccount, isFalse);
    expect(p.accountActive, isNull);
  });

  test('CaregiverAccount reads the fields and joins the contact', () {
    final c = CaregiverAccount.fromJson({
      'id': 12,
      'full_name': 'Omar',
      'email': 'omar@test.com',
      'phone': '03111234567',
      'is_active': true,
      'created_at': '2026-11-29T10:00:00+05:00',
      'approved_patients': 2,
    });
    expect(c.approvedPatients, 2);
    expect(c.contact, 'omar@test.com · 03111234567');
  });

  test('PatientProfile reads is_archived, false when missing', () {
    final base = {
      'id': 1,
      'patient_code': 'PT-000001',
      'full_name': 'A B',
      'date_of_birth': '1990-01-01',
      'age': 36,
      'gender': 'male',
      'blood_group': 'O+',
      'registered_by_name': 'A B',
      'created_at': '2026-11-29T10:00:00+05:00',
      'updated_at': '2026-11-29T10:00:00+05:00',
    };
    expect(PatientProfile.fromJson(base).isArchived, isFalse);
    expect(
        PatientProfile.fromJson({...base, 'is_archived': true}).isArchived,
        isTrue);
  });
}
