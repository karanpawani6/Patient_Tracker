import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:patient_tracker/l10n/l10n.dart';
import 'package:patient_tracker/screens/login_screen.dart';
import 'package:patient_tracker/services/api_service.dart';
import 'package:patient_tracker/services/token_storage.dart';
import 'package:patient_tracker/state/auth_provider.dart';
import 'package:patient_tracker/state/settings_provider.dart';
import 'package:patient_tracker/utils/validators.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The login screen inside an app set to [language], like main.dart does.
Future<SettingsProvider> pumpLogin(WidgetTester tester, String language) async {
  SharedPreferences.setMockInitialValues({'language': language});
  final api = ApiService();
  final settings = SettingsProvider(api);
  await settings.load();
  final auth = AuthProvider(api, TokenStorage(), settings);
  await tester.pumpWidget(MultiProvider(
    providers: [
      Provider<ApiService>.value(value: api),
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ChangeNotifierProvider<SettingsProvider>.value(value: settings),
    ],
    child: Consumer<SettingsProvider>(
      builder: (context, s, _) => MaterialApp(
        locale: Locale(s.language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const LoginScreen(),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return settings;
}

void main() {
  tearDown(() => L10n.use('en'));

  testWidgets('Urdu: login screen is right to left and in Urdu',
      (tester) async {
    await pumpLogin(tester, 'ur');
    expect(find.text('لاگ اِن'), findsOneWidget);
    expect(find.text('پاس ورڈ بھول گئے؟'), findsOneWidget);
    final direction = Directionality.of(tester.element(find.byType(Form)));
    expect(direction, TextDirection.rtl);
  });

  testWidgets('English: left to right and in English', (tester) async {
    await pumpLogin(tester, 'en');
    expect(find.text('Log in'), findsOneWidget);
    final direction = Directionality.of(tester.element(find.byType(Form)));
    expect(direction, TextDirection.ltr);
  });

  testWidgets('the switch on the login screen changes the language at once',
      (tester) async {
    final settings = await pumpLogin(tester, 'en');
    await tester.tap(find.text('اردو'));
    await tester.pumpAndSettle();
    expect(settings.language, 'ur');
    expect(find.text('لاگ اِن'), findsOneWidget);
  });

  testWidgets('Urdu: form errors are in Urdu', (tester) async {
    await pumpLogin(tester, 'ur');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('اپنا ای میل یا فون نمبر درج کریں'), findsOneWidget);
    expect(find.text('اپنا پاس ورڈ درج کریں'), findsOneWidget);
  });

  test('server messages are translated in Urdu, unknown ones stay', () {
    L10n.use('ur');
    expect(L10n.server('Incorrect email/phone or password'),
        'ای میل/فون نمبر یا پاس ورڈ غلط ہے');
    expect(L10n.server('Too many failed attempts. Account locked for 15 minutes.'),
        contains('15 منٹ'));
    expect(L10n.server('Some new message'), 'Some new message');
    L10n.use('en');
    expect(L10n.server('Incorrect email/phone or password'),
        'Incorrect email/phone or password');
  });

  test('validators follow the language', () {
    L10n.use('ur');
    expect(Validators.password('short'), 'پاس ورڈ کم از کم 8 حروف کا ہونا چاہیے');
    expect(Validators.phone('123'), contains('3'));
    L10n.use('en');
    expect(Validators.password('short'), 'Password must be at least 8 characters');
  });
}
