import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:patient_tracker/models/log_entry.dart';
import 'package:patient_tracker/screens/admin/logs_page.dart';
import 'package:patient_tracker/services/api_service.dart';

LogEntry entry(int id, {bool denied = false}) => LogEntry.fromJson({
      'id': id,
      'created_at': '2026-11-29T10:00:00+05:00',
      'user_id': 5,
      'user_name': 'Test Doctor',
      'user_role': 'doctor',
      'patient_id': 7,
      'patient_code': 'PT-000007',
      'patient_name': 'Sana Ali',
      'action': denied ? 'denied:view_record' : 'view_record',
      'kind': denied ? 'denied' : 'view',
      'description':
          denied ? 'was refused: opened the record' : 'opened the record',
      'details': null,
      'ip_address': '127.0.0.1',
    });

/// Answers like the server: 250 rows with ids 250..1, newest first.
class FakeApi extends ApiService {
  final List<(Map<String, dynamic>, int?)> calls = [];

  @override
  Future<List<LogEntry>> getLogs(
    LogFilter filter, {
    int? beforeId,
    int limit = 100,
  }) async {
    calls.add((filter.toQuery(), beforeId));
    if (filter.onlyDenied) return [entry(3, denied: true)];
    final start = beforeId == null ? 250 : beforeId - 1;
    return [
      for (var id = start; id > start - limit && id > 0; id--) entry(id),
    ];
  }
}

Future<FakeApi> openPage(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = FakeApi();
  await tester.pumpWidget(Provider<ApiService>.value(
    value: api,
    child: const MaterialApp(home: Scaffold(body: LogsPage())),
  ));
  await tester.pumpAndSettle();
  return api;
}

void main() {
  testWidgets('pages through the log with Load more', (tester) async {
    final api = await openPage(tester);
    expect(api.calls.single.$2, isNull); // first page: no before_id

    final list = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('Load more'), 500,
        scrollable: list);
    // Fully on screen, not just its top edge, so the tap lands on it.
    await tester.ensureVisible(find.text('Load more'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(api.calls.last.$2, 151); // older than the last row shown

    await tester.scrollUntilVisible(find.text('Load more'), 500,
        scrollable: list);
    // Fully on screen, not just its top edge, so the tap lands on it.
    await tester.ensureVisible(find.text('Load more'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('End of the log'), 500,
        scrollable: list);
    expect(find.text('End of the log'), findsOneWidget);
  });

  testWidgets('only refused attempts, and "Only this user" from a row',
      (tester) async {
    final api = await openPage(tester);

    await tester.tap(find.text('Only refused attempts'));
    await tester.pumpAndSettle();
    expect(api.calls.last.$1, {'only_denied': true});
    expect(find.textContaining('was refused: opened the record'),
        findsOneWidget);

    await tester.tap(find.textContaining('was refused'));
    await tester.pumpAndSettle();
    expect(find.text('127.0.0.1'), findsOneWidget); // details sheet
    await tester.tap(find.text('Only this user'));
    await tester.pumpAndSettle();
    expect(api.calls.last.$1, {'user_id': 5, 'only_denied': true});
    expect(find.text('User: Test Doctor (Doctor)'), findsOneWidget);

    // Removing the chip removes the filter.
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(api.calls.last.$1, {'only_denied': true});
  });

  testWidgets('typing a patient searches after a short pause',
      (tester) async {
    final api = await openPage(tester);
    await tester.enterText(
        find.widgetWithText(TextField, 'Patient'), 'PT-0000');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(api.calls.last.$1, {'patient_q': 'PT-0000'});
  });
}
