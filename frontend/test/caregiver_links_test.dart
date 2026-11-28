import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/models/caregiver_link.dart';
import 'package:patient_tracker/screens/caregivers/my_caregivers_page.dart';
import 'package:patient_tracker/services/api_service.dart';
import 'package:provider/provider.dart';

/// A response shaped like one item of GET /caregiver-links.
Map<String, dynamic> link(int id, String status) => {
      'id': id,
      'status': status,
      'relationship': 'Daughter',
      'requested_at': '2026-11-29T10:00:00+05:00',
      'responded_at': null,
      'patient_id': 7,
      'patient_code': 'PT-000007',
      'patient_name': null,
      'caregiver_id': 9,
      'caregiver_name': 'Sara Khan',
      'caregiver_email': 'sara@test.com',
      'caregiver_phone': null,
    };

/// Stands in for the backend; PATCH changes the status in memory.
class FakeApi extends ApiService {
  final links = [link(1, 'pending')];

  @override
  Future<List<CaregiverLink>> getCaregiverLinks() async =>
      [for (final l in links) CaregiverLink.fromJson(l)];

  @override
  Future<void> changeCaregiverLink(int linkId, String status) async =>
      links.firstWhere((l) => l['id'] == linkId)['status'] = status;
}

void main() {
  test('CaregiverLink.fromJson and contact line', () {
    final l = CaregiverLink.fromJson(link(1, 'pending'));
    expect(l.isPending, isTrue);
    expect(l.patientName, isNull);
    expect(l.caregiverContact, 'Daughter · sara@test.com');
  });

  testWidgets('patient approves a request and it moves to "with access"',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(Provider<ApiService>.value(
      value: FakeApi(),
      child: const MaterialApp(home: Scaffold(body: MyCaregiversPage())),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Nobody else can see your records.'), findsOneWidget);

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(find.text('Approve'), findsNothing);
    expect(find.text('No new requests.'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Remove'), findsOneWidget);
  });
}
