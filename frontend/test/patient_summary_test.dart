import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/models/patient_summary.dart';

void main() {
  Map<String, dynamic> json({String? phone, List<String>? reasons}) => {
        'id': 17,
        'patient_code': 'PT-000017',
        'full_name': 'Nasreen Walkin',
        'date_of_birth': '1945-07-07',
        'age': 81,
        'gender': 'female',
        'blood_group': 'unknown',
        'phone': phone,
        'email': null,
        'address': null,
        'has_account': false,
        'registered_by': 5,
        'registered_by_name': 'Rabia Reception',
        'created_at': '2026-11-29T10:00:00+05:00',
        'match_reasons': ?reasons,
      };

  test('reads a walk-in patient', () {
    final p = PatientSummary.fromJson(json());
    expect(p.patientCode, 'PT-000017');
    expect(p.hasAccount, isFalse);
    expect(p.matchReasons, isEmpty);
    expect(p.shortInfo, 'Female, 81');
  });

  test('shows the phone and the duplicate reasons', () {
    final p = PatientSummary.fromJson(
        json(phone: '03001234567', reasons: ['same phone number']));
    expect(p.shortInfo, 'Female, 81 · 03001234567');
    expect(p.matchReasons, ['same phone number']);
  });
}
