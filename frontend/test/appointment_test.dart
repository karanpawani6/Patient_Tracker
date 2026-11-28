import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/models/appointment.dart';

Appointment appt(String status, DateTime start) => Appointment.fromJson({
      'id': 1,
      'patient_id': 7,
      'patient_code': 'PT-000007',
      'patient_name': 'Sana',
      'doctor_id': 4,
      'doctor_name': 'Test Doctor',
      'start_time': start.toUtc().toIso8601String(),
      'end_time': start.add(const Duration(minutes: 30)).toUtc().toIso8601String(),
      'status': status,
      'reason': null,
      'booked_by_name': 'Sana',
    });

void main() {
  final tomorrow = DateTime.now().add(const Duration(days: 1));
  final yesterday = DateTime.now().subtract(const Duration(days: 1));

  test('a future booked appointment is upcoming and can be cancelled', () {
    final a = appt('booked', tomorrow);
    expect(a.isUpcoming, isTrue);
    expect(a.statusLabel, 'Booked');
  });

  test('a past booked appointment without a visit is "Not attended"', () {
    final a = appt('booked', yesterday);
    expect(a.isUpcoming, isFalse);
    expect(a.statusLabel, 'Not attended');
  });

  test('completed and cancelled are never upcoming', () {
    expect(appt('completed', tomorrow).isUpcoming, isFalse);
    expect(appt('cancelled', tomorrow).statusLabel, 'Cancelled');
  });
}
