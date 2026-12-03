import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/models/visit.dart';
import 'package:patient_tracker/screens/visits/visits_card.dart';

/// A response shaped like one item of GET /patients/{id}/visits.
Map<String, dynamic> visitJson({
  int id = 1,
  int? corrects,
  List<int> correctedBy = const [],
  String diagnosis = 'Viral fever',
  String date = '2026-11-29T10:30:00+05:00',
  int doctorId = 4,
  String doctorName = 'Ahmed Raza',
}) =>
    {
      'id': id,
      'patient_id': 7,
      'visit_date': date,
      'doctor_id': doctorId,
      'doctor_name': doctorName,
      'doctor_specialization': 'General physician',
      'diagnosis': diagnosis,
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

/// Taps the card's "Visits (n)" button and waits for the window.
Future<void> openVisits(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.manage_search));
  await tester.pumpAndSettle();
}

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
    // the record page shows only the button, not the visits themselves
    expect(find.text('Visits (1)'), findsOneWidget);
    expect(find.text('Viral fever'), findsNothing);
    expect(find.text('Add visit'), findsNothing);

    await openVisits(tester);
    expect(find.text('Viral fever'), findsOneWidget);
    expect(find.text('Edit visit'), findsNothing);
  });

  testWidgets('no visits: the button is off and a message is shown',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: VisitsCard(visits: [])),
    ));
    expect(find.text('No visits recorded yet.'), findsOneWidget);
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Visits (0)'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('an edited visit shows once, latest version first (FR-15)',
      (tester) async {
    final original = Visit.fromJson(visitJson(id: 1, correctedBy: [2]));
    final edit = Visit.fromJson(visitJson(
      id: 2,
      corrects: 1,
      diagnosis: 'Dengue fever',
      date: '2026-11-29T11:00:00+05:00',
    ));
    Visit? edited;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: VisitsCard(
            visits: [edit, original],
            onEdit: (v) => edited = v,
            editorId: 4, // the doctor who wrote it
          ),
        ),
      ),
    ));
    // one visit in the button count, and no "Add visit" without a booking
    expect(find.text('Visits (1)'), findsOneWidget);
    expect(find.text('Add visit'), findsNothing);

    await openVisits(tester);
    // one visit, showing the edit; the old text is folded away
    expect(find.text('Dengue fever'), findsOneWidget);
    expect(find.text('Viral fever'), findsNothing);
    expect(find.textContaining('Edited on'), findsOneWidget);
    expect(find.text('Earlier versions (1)'), findsOneWidget);

    await tester.tap(find.text('Earlier versions (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Viral fever'), findsOneWidget);

    // "Edit visit" closes the window and edits the latest version
    expect(find.text('Edit visit'), findsOneWidget);
    await tester.tap(find.text('Edit visit'));
    await tester.pumpAndSettle();
    expect(edited?.id, 2);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('another doctor cannot edit the visit', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: VisitsCard(
            visits: [Visit.fromJson(visitJson())],
            onAdd: () {},
            onEdit: (_) {},
            editorId: 99,
          ),
        ),
      ),
    ));
    expect(find.text('Add visit'), findsOneWidget);
    await openVisits(tester);
    expect(find.text('Edit visit'), findsNothing);
  });

  testWidgets('Visits window filters by doctor (searchable dropdown)',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final visits = [
      Visit.fromJson(visitJson(id: 3, diagnosis: 'Migraine',
          doctorId: 5, doctorName: 'Sara Ali')),
      Visit.fromJson(visitJson(id: 2, diagnosis: 'Cough')),
      Visit.fromJson(visitJson(id: 1, diagnosis: 'Viral fever')),
    ];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(child: VisitsCard(visits: visits)),
      ),
    ));
    await openVisits(tester);
    final dialog = find.byType(Dialog);
    expect(dialog, findsOneWidget);
    // The dropdown keeps a hidden copy of its items; count the visible ones.
    Finder menuItem(String text) =>
        find.widgetWithText(MenuItemButton, text).hitTestable();
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inDialog('Migraine'), findsOneWidget);
    expect(inDialog('Cough'), findsOneWidget);

    // the menu lists each doctor once, plus "All doctors"
    await tester.tap(find.byType(DropdownMenu<int>));
    await tester.pumpAndSettle();
    expect(menuItem('Ahmed Raza'), findsOneWidget);
    expect(menuItem('Sara Ali'), findsOneWidget);
    expect(menuItem('All doctors'), findsOneWidget);

    // choose a doctor: only their visits
    await tester.tap(menuItem('Sara Ali'));
    await tester.pumpAndSettle();
    expect(inDialog('Migraine'), findsOneWidget);
    expect(inDialog('Cough'), findsNothing);

    // typing a name nobody has: a clear message
    await tester.enterText(find.byType(TextField).last, 'Zubair');
    await tester.pumpAndSettle();
    expect(inDialog('No results found.'), findsOneWidget);

    // typing part of a name filters too
    await tester.enterText(find.byType(TextField).last, 'ahm');
    await tester.pumpAndSettle();
    expect(inDialog('Cough'), findsOneWidget);
    expect(inDialog('Migraine'), findsNothing);
  });
}
