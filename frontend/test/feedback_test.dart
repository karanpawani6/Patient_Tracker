import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/models/feedback.dart';
import 'package:patient_tracker/models/visit.dart';

Map<String, dynamic> visitJson({int? correctsVisitId, Object? feedback}) => {
      'id': 1,
      'patient_id': 7,
      'visit_date': '2026-11-29T10:00:00+05:00',
      'doctor_id': 4,
      'doctor_name': 'Test Doctor',
      'doctor_specialization': 'General physician',
      'diagnosis': 'Flu',
      'notes': null,
      'prescriptions': [],
      'conditions': [],
      'corrects_visit_id': correctsVisitId,
      'corrected_by_visit_ids': [],
      'feedback': feedback,
    };

void main() {
  test('an unrated original visit can be rated (FR-21)', () {
    final v = Visit.fromJson(visitJson());
    expect(v.feedback, isNull);
    expect(v.canBeRated, isTrue);
  });

  test('a rated visit shows its rating and cannot be rated again', () {
    final v = Visit.fromJson(visitJson(feedback: {
      'rating': 4,
      'comment': 'Kind doctor',
      'created_at': '2026-11-29T11:00:00+05:00',
    }));
    expect(v.feedback!.rating, 4);
    expect(v.feedback!.comment, 'Kind doctor');
    expect(v.canBeRated, isFalse);
  });

  test('a correction cannot be rated', () {
    expect(Visit.fromJson(visitJson(correctsVisitId: 9)).canBeRated, isFalse);
  });

  test('admin overview: a doctor without ratings has no average (FR-22)', () {
    final o = FeedbackOverview.fromJson({
      'doctors': [
        {
          'doctor_id': 4,
          'doctor_name': 'Ahmed Raza',
          'specialization': 'General physician',
          'is_active': true,
          'ratings': 2,
          'average': 4.5,
        },
        {
          'doctor_id': 5,
          'doctor_name': 'Other Doctor',
          'specialization': 'General physician',
          'is_active': false,
          'ratings': 0,
          'average': null,
        },
      ],
      'feedback': [
        {
          'id': 1,
          'rating': 5,
          'comment': null,
          'created_at': '2026-11-29T11:00:00+05:00',
          'visit_id': 1,
          'visit_date': '2026-11-29T10:00:00+05:00',
          'doctor_id': 4,
          'doctor_name': 'Ahmed Raza',
          'patient_id': 7,
          'patient_code': 'PT-000007',
          'patient_name': 'Sana',
        },
      ],
    });
    expect(o.doctors.first.average, 4.5);
    expect(o.doctors.last.average, isNull);
    expect(o.feedback.single.rating, 5);
  });
}
