import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/models/visit.dart';
import 'package:patient_tracker/screens/visits/visits_card.dart';

/// A response shaped like one item of GET /patients/{id}/visits.
Map<String, dynamic> visitJson({
  int id = 1,
  int? corrects,
  List<int> correctedBy = const [],
}) =>
    {
      'id': id,
      'patient_id': 7,
      'visit_date': '2026-11-29T10:30:00+05:00',
      'doctor_id': 4,
      'doctor_name': 'Ahmed Raza',
      'doctor_specialization': 'General physician',
      'diagnosis': 'Viral fever',
      'notes': null,
      'prescriptions': [
        {
          'id': 10,
          'medicine_name': 'Paracetamol',
          'dosage': '500 mg',
          'frequency': 'Three times a day',
          'duration_days': 5,
          'instructions': null,
        },
      ],
      'conditions': [
        {'id': 3, 'condition_name': 'Asthma'},
      ],
      'corrects_visit_id': corrects,
      'corrected_by_visit_ids': correctedBy,
    };

void main() {
  test('Visit.fromJson reads prescriptions, conditions and corrections', () {
    final v = Visit.fromJson(visitJson(correctedBy: [2]));
    expect(v.doctorName, 'Ahmed Raza');
    expect(v.prescriptions.single.details, '500 mg · Three times a day · 5 days');
    expect(v.conditions.single.conditionName, 'Asthma');
    expect(v.isCorrected, isTrue);
  });

  testWidgets('patients see visits but no add or correct buttons (FR-17)',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: VisitsCard(visits: [Visit.fromJson(visitJson())]),
        ),
      ),
    ));
    expect(find.text('Viral fever'), findsOneWidget);
    expect(find.text('Add visit'), findsNothing);
    expect(find.text('Add correction'), findsNothing);
  });

  testWidgets('a corrected visit is labelled on both entries (FR-15)',
      (tester) async {
    final original = Visit.fromJson(visitJson(id: 1, correctedBy: [2]));
    final fix = Visit.fromJson(visitJson(id: 2, corrects: 1));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: VisitsCard(visits: [fix, original], onAdd: () {}),
        ),
      ),
    ));
    expect(find.text('Add visit'), findsOneWidget);
    expect(find.textContaining('Correction of the visit on'), findsOneWidget);
    expect(find.textContaining('Corrected on'), findsOneWidget);
  });
}
