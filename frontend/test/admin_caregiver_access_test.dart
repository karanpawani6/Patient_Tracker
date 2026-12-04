// Admin removes a caregiver's access to a patient (added by request).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/l10n/l10n.dart';
import 'package:patient_tracker/models/admin_accounts.dart';
import 'package:patient_tracker/models/caregiver_link.dart';
import 'package:patient_tracker/screens/admin/admin_patients_page.dart';
import 'package:patient_tracker/services/api_service.dart';
import 'package:provider/provider.dart';

Map<String, dynamic> linkJson(int id, String status) => {
  'id': id,
  'status': status,
  'relationship': 'son',
  'requested_at': '2026-12-01T10:00:00+05:00',
  'responded_at': null,
  'patient_id': id,
  'patient_code': 'PT-00000$id',
  'patient_name': 'Patient $id',
  'caregiver_id': 12,
  'caregiver_name': 'Omar',
  'caregiver_email': 'omar@test.com',
  'caregiver_phone': null,
};

class FakeApi extends ApiService {
  final removed = <int>[];
  final edits = <String>[];

  @override
  Future<void> updateCaregiver(
    int caregiverId, {
    required String fullName,
    String? phone,
  }) async {
    edits.add('$caregiverId $fullName $phone');
  }

  List<CaregiverLink> links = [
    CaregiverLink.fromJson(linkJson(1, 'approved')),
    CaregiverLink.fromJson(linkJson(2, 'pending')),
  ];

  @override
  Future<List<CaregiverLink>> getCaregiverLinksForAdmin(
    int caregiverId,
  ) async => links;

  @override
  Future<void> removeCaregiverLinkAsAdmin(int linkId) async {
    removed.add(linkId);
    links = links.where((l) => l.id != linkId).toList();
  }
}

void main() {
  testWidgets('admin removes caregiver access after confirming', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = FakeApi();
    final caregiver = CaregiverAccount.fromJson({
      'id': 12,
      'full_name': 'Omar',
      'email': 'omar@test.com',
      'phone': null,
      'is_active': true,
      'created_at': '2026-11-29T10:00:00+05:00',
      'approved_patients': 1,
    });
    await tester.pumpWidget(
      Provider<ApiService>.value(
        value: api,
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(body: CaregiverAccessDialog(caregiver: caregiver)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Omar's patients"), findsOneWidget);
    expect(find.text('Patient 1 · PT-000001'), findsOneWidget);
    expect(find.text('Approved · son'), findsOneWidget);
    expect(find.text('Waiting for approval · son'), findsOneWidget);

    // "Keep it" changes nothing.
    await tester.tap(find.text('Remove access').first);
    await tester.pumpAndSettle();
    expect(find.text('Remove caregiver access?'), findsOneWidget);
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(api.removed, isEmpty);

    await tester.tap(find.text('Remove access').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove access'));
    await tester.pumpAndSettle();
    expect(api.removed, [1]);
    expect(find.text('Patient 1 · PT-000001'), findsNothing);
    expect(find.text('Caregiver access removed'), findsOneWidget);
  });

  testWidgets('admin corrects a caregiver name and phone', (tester) async {
    final api = FakeApi();
    final caregiver = CaregiverAccount.fromJson({
      'id': 12,
      'full_name': 'Omar Typo',
      'email': 'omar@test.com',
      'phone': null,
      'is_active': true,
      'created_at': '2026-11-29T10:00:00+05:00',
      'approved_patients': 1,
    });
    await tester.pumpWidget(
      Provider<ApiService>.value(
        value: api,
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDialog<bool>(
                  context: context,
                  builder: (_) => CaregiverEditDialog(caregiver: caregiver),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Omar Typo'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Omar Khan');
    await tester.enterText(find.byType(TextFormField).at(1), '0300-123 4567');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(api.edits, ['12 Omar Khan 03001234567']);
    expect(find.text("Omar Khan's details were saved"), findsOneWidget);
  });
}
