import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/models/patient.dart';
import 'package:patient_tracker/models/visit.dart';
import 'package:patient_tracker/screens/records/patient_record_view.dart';
import 'package:patient_tracker/services/api_service.dart';
import 'package:provider/provider.dart';

import 'patient_record_test.dart' show sampleRecord;

Map<String, dynamic> report(int id, String title, String type) => {
      'id': id,
      'patient_id': 7,
      'title': title,
      'file_type': type,
      'file_size_bytes': 177000,
      'uploaded_by': 3,
      'uploaded_by_name': 'Ali Khan',
      'uploaded_at': '2026-11-28T23:40:00+05:00',
    };

/// Stands in for the backend: keeps reports in a list, and archiving
/// removes one, like the real server hides an archived report.
class FakeApi extends ApiService {
  final reports = [report(3, 'Karan_kumar', 'jpg'), report(2, 'test', 'pdf')];

  @override
  Future<PatientRecord?> getMyRecord() async =>
      PatientRecord.fromJson({...sampleRecord(), 'reports': List.of(reports)});

  @override
  Future<List<Visit>> getVisits(int patientId) async => const [];

  @override
  Future<void> archiveReport(int patientId, int reportId) async =>
      reports.removeWhere((r) => r['id'] == reportId);
}

void main() {
  // Regression test: the list used to keep showing a removed report,
  // because _reload() handed setState a closure that returned a Future.
  testWidgets('a removed report disappears from the record', (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(Provider<ApiService>.value(
      value: FakeApi(),
      child: const MaterialApp(home: Scaffold(body: PatientRecordView())),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Karan_kumar'), findsOneWidget);

    // Options menu of that report -> Remove -> confirm.
    final tile = find.ancestor(
        of: find.text('Karan_kumar'), matching: find.byType(ListTile));
    await tester.tap(find.descendant(of: tile, matching: find.byIcon(Icons.more_vert)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();

    expect(find.text('Karan_kumar'), findsNothing);
    expect(find.text('test'), findsOneWidget);
  });
}
