import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/models/user.dart';
import 'package:patient_tracker/services/api_service.dart';
import 'package:patient_tracker/state/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what would be sent to PUT /auth/me/preferences.
class FakeApi extends ApiService {
  final sent = <(String, double)>[];

  @override
  Future<User> updatePreferences({
    required String language,
    required double textScale,
  }) async {
    sent.add((language, textScale));
    return user(language, textScale);
  }
}

User user(String language, double scale) => User(
      id: 1,
      fullName: 'Ali',
      email: 'ali@test.com',
      phone: null,
      role: 'patient',
      preferredLanguage: language,
      textScale: scale,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('loads what this device saved', () async {
    SharedPreferences.setMockInitialValues({'language': 'ur', 'text_scale': 1.3});
    final s = SettingsProvider(FakeApi());
    await s.load();
    expect(s.language, 'ur');
    expect(s.isUrdu, isTrue);
    expect(s.textScale, 1.3);
  });

  test('logged out: changes stay on the device, nothing is sent', () async {
    final api = FakeApi();
    final s = SettingsProvider(api);
    await s.setLanguage('ur');
    expect(api.sent, isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('language'), 'ur');
  });

  test('after login the account settings win, and changes are sent', () async {
    final api = FakeApi();
    final s = SettingsProvider(api);
    s.applyFromUser(user('ur', 1.15));
    expect(s.language, 'ur');
    expect(s.textScale, 1.15);

    await s.setTextScale(1.5);
    expect(api.sent.last, ('ur', 1.5));

    s.signedOut();
    await s.setLanguage('en');
    expect(api.sent, hasLength(1));
  });

  test('a preview while dragging is not saved', () async {
    final api = FakeApi();
    final s = SettingsProvider(api)..applyFromUser(user('en', 1.0));
    await s.setTextScale(1.3, save: false);
    expect(s.textScale, 1.3);
    expect(api.sent, isEmpty);
  });

  test('odd values are made safe', () async {
    final s = SettingsProvider(FakeApi());
    s.applyFromUser(user('fr', 1.27));
    expect(s.language, 'en');
    expect(s.textScale, 1.3);
  });
}
