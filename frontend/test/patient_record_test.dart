import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/models/patient.dart';
import 'package:patient_tracker/utils/dates.dart';

/// A response shaped like GET /patients/me (PatientRecord in schemas.py).
Map<String, dynamic> sampleRecord() => {
      'profile': {
        'id': 7,
        'patient_code': 'PT-000007',
        'user_id': 3,
        'full_name': 'Ali Khan',
        'date_of_birth': '1990-03-07',
        'age': 36,
        'gender': 'male',
        'blood_group': 'O+',
        'phone': '03001234567',
        'email': null,
        'address': null,
        'assigned_doctor_id': null,
        'is_archived': false,
        'created_at': '2026-11-20T10:00:00+05:00',
        'updated_at': '2026-11-20T10:00:00+05:00',
        'registered_by_name': 'Ali Khan',
        'updated_by_name': null,
      },
      'conditions': [
        {
          'id': 1,
          'condition_name': 'Asthma',
          'diagnosed_on': '2015-06-01',
          'notes': null,
          'entered_by': 3,
          'entered_by_name': 'Ali Khan',
          'created_at': '2026-11-20T10:05:00+05:00',
          'updated_at': null,
        },
      ],
      'allergies': [
        {
          'id': 2,
          'allergen': 'Penicillin',
          'reaction': 'Rash',
          'severity': 'severe',
          'entered_by': 4,
          'entered_by_name': 'Sara Khan',
          'created_at': '2026-11-21T09:00:00+05:00',
          'updated_at': '2026-11-22T09:00:00+05:00',
        },
      ],
      'medications': [],
      'reports': [],
    };

void main() {
  group('PatientRecord.fromJson', () {
    test('reads the profile', () {
      final record = PatientRecord.fromJson(sampleRecord());
      final p = record.profile;
      expect(p.patientCode, 'PT-000007');
      expect(p.dateOfBirth, DateTime(1990, 3, 7));
      expect(p.age, 36);
      expect(p.email, isNull);
    });

    test('reads every section, with who entered each entry', () {
      final record = PatientRecord.fromJson(sampleRecord());
      expect(record.entries[RecordSection.conditions], hasLength(1));
      expect(record.entries[RecordSection.medications], isEmpty);

      final allergy = record.entries[RecordSection.allergies]!.single;
      expect(allergy.values['allergen'], 'Penicillin');
      expect(allergy.enteredByName, 'Sara Khan');
      expect(allergy.updatedAt, isNotNull);
    });

    test('summary lists the filled secondary fields', () {
      final record = PatientRecord.fromJson(sampleRecord());
      final condition = record.entries[RecordSection.conditions]!.single;
      expect(
        condition.summary(RecordSection.conditions),
        'Diagnosed on: 1 Jun 2015',
      );
      final allergy = record.entries[RecordSection.allergies]!.single;
      expect(
        allergy.summary(RecordSection.allergies),
        'Reaction: Rash  ·  Severity: severe',
      );
    });
  });

  test('section URL names match the backend', () {
    // backend/routers/patients.py SECTIONS uses these exact names.
    expect(
      RecordSection.values.map((s) => s.name),
      ['conditions', 'allergies', 'medications'],
    );
  });

  group('Dates', () {
    test('formats for people and for the API', () {
      final d = DateTime(2026, 3, 7);
      expect(Dates.display(d), '7 Mar 2026');
      expect(Dates.toApi(d), '2026-03-07');
    });
  });
}
