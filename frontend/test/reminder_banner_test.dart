import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:patient_tracker/models/appointment.dart';
import 'package:patient_tracker/services/api_service.dart';
import 'package:patient_tracker/widgets/reminder_banner.dart';

/// An ApiService that answers GET /reminders from a list, without a server.
class FakeApi extends ApiService {
  List<Appointment> reminders;
  int calls = 0;
  FakeApi(this.reminders);

  @override
  Future<List<Appointment>> getReminders({int withinHours = 24}) async {
    calls++;
    return reminders;
  }
}

Appointment appt(int id, String patient, DateTime start) =>
    Appointment.fromJson({
      'id': id,
      'patient_id': 7,
      'patient_code': 'PT-000007',
      'patient_name': patient,
      'doctor_id': 4,
      'doctor_name': 'Ahmed Raza',
      'start_time': start.toUtc().toIso8601String(),
      'end_time':
          start.add(const Duration(minutes: 30)).toUtc().toIso8601String(),
      'status': 'booked',
      'reason': null,
      'booked_by_name': patient,
    });

Widget app(FakeApi api) => Provider<ApiService>.value(
      value: api,
      child: const MaterialApp(
        home: Scaffold(
          body: ReminderBanner(child: TextField(key: Key('page-field'))),
        ),
      ),
    );

void main() {
  testWidgets('shows a reminder; OK hides it and keeps the page as it was',
      (tester) async {
    final now = DateTime.now();
    final soon = now.add(const Duration(hours: 1));
    final api = FakeApi([appt(1, 'Zara', soon)]);
    await tester.pumpWidget(app(api));
    await tester.pump(); // the first check finishes

    final day = DateUtils.isSameDay(soon, now) ? 'today' : 'tomorrow';
    expect(find.textContaining('Reminder: Zara has an appointment $day at'),
        findsOneWidget);
    expect(find.textContaining('Dr. Ahmed Raza'), findsOneWidget);

    // Something typed on the page must survive the banner closing.
    await tester.enterText(find.byKey(const Key('page-field')), 'half typed');
    await tester.tap(find.text('OK'));
    await tester.pump();
    expect(find.textContaining('Reminder:'), findsNothing);
    expect(find.text('half typed'), findsOneWidget);

    await tester.pumpWidget(const SizedBox()); // stops the timer
  });

  testWidgets('one banner per appointment; nothing when none are due',
      (tester) async {
    final later = DateTime.now().add(const Duration(hours: 3));
    final api = FakeApi([appt(1, 'Zara', later), appt(2, 'Ali', later)]);
    await tester.pumpWidget(app(api));
    await tester.pump();
    expect(find.textContaining('Reminder:'), findsNWidgets(2));

    // Close Zara's: Ali's stays.
    await tester.tap(find.text('OK').first);
    await tester.pump();
    expect(find.textContaining('Reminder: Zara'), findsNothing);
    expect(find.textContaining('Reminder: Ali'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('checks again every 5 minutes and shows new reminders',
      (tester) async {
    final api = FakeApi([]);
    await tester.pumpWidget(app(api));
    await tester.pump();
    expect(find.textContaining('Reminder:'), findsNothing);
    expect(api.calls, 1);

    api.reminders = [
      appt(3, 'Sana', DateTime.now().add(const Duration(hours: 20))),
    ];
    await tester.pump(const Duration(minutes: 5));
    await tester.pump();
    expect(api.calls, 2);
    expect(find.textContaining('Reminder: Sana'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
