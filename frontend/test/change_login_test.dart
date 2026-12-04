// Changing the login email (with a code) and phone, from the Profile page.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/l10n/l10n.dart';
import 'package:patient_tracker/models/user.dart';
import 'package:patient_tracker/screens/account/change_login_dialogs.dart';
import 'package:patient_tracker/services/api_service.dart';
import 'package:patient_tracker/services/token_storage.dart';
import 'package:patient_tracker/state/auth_provider.dart';
import 'package:provider/provider.dart';

User user({String email = 'old@test.com', String phone = '03001234567'}) =>
    User(
      id: 1,
      fullName: 'Sana Ali',
      email: email,
      phone: phone,
      role: 'patient',
      preferredLanguage: 'en',
      textScale: 1.0,
    );

class FakeApi extends ApiService {
  final requests = <String>[];

  @override
  Future<String> requestEmailChange({
    required String newEmail,
    required String password,
  }) async {
    if (password != 'password123') {
      throw const ApiException(
        'Your current password is wrong',
        statusCode: 400,
      );
    }
    requests.add(newEmail);
    return 'We have sent a 6-digit code to $newEmail. It is valid for 10 minutes.';
  }

  @override
  Future<User> confirmEmailChange(String code) async {
    if (code != '123456') {
      throw const ApiException(
        'The code is wrong or has expired. Request a new code.',
        statusCode: 400,
      );
    }
    return user(email: requests.last);
  }

  @override
  Future<User> changePhone({
    required String newPhone,
    required String password,
  }) async => user(phone: newPhone);
}

Future<(FakeApi, AuthProvider)> pump(WidgetTester tester, Widget dialog) async {
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = FakeApi();
  final auth = AuthProvider(api, TokenStorage());
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiService>.value(value: api),
        ChangeNotifierProvider.value(value: auth),
      ],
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
              onPressed: () =>
                  showDialog<void>(context: context, builder: (_) => dialog),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return (api, auth);
}

void main() {
  testWidgets('change email: password, then the code from the new address', (
    tester,
  ) async {
    final (api, auth) = await pump(tester, const ChangeEmailDialog());
    expect(find.text('Change login email'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'new@test.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong-pass');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(find.text('Your current password is wrong'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(api.requests, ['new@test.com']);
    expect(
      find.textContaining('sent a 6-digit code to new@test.com'),
      findsOneWidget,
    );
    expect(find.text('Resend code in 60 s'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), '000000');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.textContaining('wrong or has expired'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(auth.user?.email, 'new@test.com');
    expect(find.text('Change login email'), findsNothing); // closed
    expect(find.text('Your login email is now new@test.com'), findsOneWidget);
  });

  testWidgets('change phone with the password', (tester) async {
    final (_, auth) = await pump(tester, const ChangePhoneDialog());
    await tester.enterText(find.byType(TextFormField).at(0), '0300-765 4321');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(auth.user?.phone, '03007654321');
  });

  test('the "code sent" message is translated into Urdu', () {
    L10n.use('ur');
    addTearDown(() => L10n.use('en'));
    expect(
      L10n.server(
        'We have sent a 6-digit code to a@b.com. It is valid for 10 minutes.',
      ),
      contains('a@b.com'),
    );
    expect(
      L10n.server(
        'We have sent a 6-digit code to a@b.com. It is valid for 10 minutes.',
      ),
      isNot(contains('We have sent')),
    );
  });
}
