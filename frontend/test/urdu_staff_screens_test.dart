// Step 9D: the admin, reception and doctor screens in Urdu (NFR-13).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/l10n/l10n.dart';
import 'package:patient_tracker/models/log_entry.dart';
import 'package:patient_tracker/models/staff.dart';
import 'package:patient_tracker/screens/admin/logs_page.dart';
import 'package:patient_tracker/screens/admin/staff_page.dart';
import 'package:patient_tracker/services/api_service.dart';
import 'package:provider/provider.dart';

Map<String, dynamic> readArb(String name) =>
    jsonDecode(File('lib/l10n/$name').readAsStringSync())
        as Map<String, dynamic>;

class FakeApi extends ApiService {
  @override
  Future<List<LogEntry>> getLogs(
    LogFilter filter, {
    int? beforeId,
    int limit = 100,
  }) async => [
    LogEntry.fromJson({
      'id': 1,
      'created_at': '2026-11-29T10:00:00+05:00',
      'user_id': 5,
      'user_name': 'Test Doctor',
      'user_role': 'doctor',
      'patient_id': 7,
      'patient_code': 'PT-000007',
      'patient_name': 'Sana Ali',
      'action': 'view_record',
      'kind': 'view',
      'description': 'opened the record',
      'details': null,
      'ip_address': '127.0.0.1',
    }),
  ];

  @override
  Future<List<Staff>> getStaff({String? role, String query = ''}) async => [
    Staff.fromJson({
      'id': 3,
      'full_name': 'Ahmed Raza',
      'email': 'ahmed@test.com',
      'phone': null,
      'role': 'doctor',
      'is_active': false,
      'created_at': '2026-11-29T10:00:00+05:00',
      'specialization': 'Cardiology',
      'license_number': 'L-1',
      'upcoming_appointments': 2,
    }),
  ];
}

Future<void> pumpInUrdu(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  L10n.use('ur');
  await tester.pumpWidget(
    Provider<ApiService>.value(
      value: FakeApi(),
      child: MaterialApp(
        locale: const Locale('ur'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(body: page),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() => L10n.use('en'));

  test('every sentence exists in both English and Urdu', () {
    final en = readArb('app_en.arb');
    final ur = readArb('app_ur.arb');
    Set<String> keys(Map<String, dynamic> m) =>
        m.keys.where((k) => !k.startsWith('@')).toSet();
    expect(keys(ur).difference(keys(en)), isEmpty, reason: 'only in Urdu');
    expect(keys(en).difference(keys(ur)), isEmpty, reason: 'missing in Urdu');
    // Every placeholder of the English sentence is used in the Urdu one.
    for (final key in keys(en)) {
      final meta = en['@$key'] as Map<String, dynamic>?;
      final placeholders =
          (meta?['placeholders'] as Map<String, dynamic>?)?.keys ?? const [];
      for (final p in placeholders) {
        expect(
          (ur[key] as String).contains('{$p'),
          isTrue,
          reason: '$key: Urdu text does not use {$p}',
        );
      }
    }
  });

  testWidgets('admin log viewer in Urdu, right to left', (tester) async {
    await pumpInUrdu(tester, const LogsPage());
    expect(find.text('صرف رد شدہ کوششیں'), findsOneWidget);
    // The row sentence comes from the action code, not the English text.
    expect(find.textContaining('نے ریکارڈ کھولا', findRichText: true),
        findsOneWidget);
    expect(find.textContaining('opened the record', findRichText: true),
        findsNothing);
    final direction = Directionality.of(tester.element(find.byType(LogsPage)));
    expect(direction, TextDirection.rtl);
  });

  testWidgets('admin staff list in Urdu', (tester) async {
    await pumpInUrdu(tester, const StaffPage());
    expect(find.text('عملہ شامل کریں'), findsOneWidget);
    expect(find.textContaining('ڈاکٹر'), findsWidgets);
    expect(find.textContaining('غیر فعال'), findsOneWidget);
    expect(find.textContaining('DEACTIVATED'), findsNothing);
  });

  test('admin server messages are translated in Urdu', () {
    L10n.use('ur');
    expect(L10n.server('The doctor is on leave that day'), 'ڈاکٹر اس دن چھٹی پر ہیں');
    expect(
      L10n.server("Complete this doctor's specialization and licence first (Edit)."),
      'پہلے اس ڈاکٹر کا شعبہ اور لائسنس مکمل کریں (ترمیم)۔',
    );
  });
}
