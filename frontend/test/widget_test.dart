import 'package:flutter_test/flutter_test.dart';
import 'package:patient_tracker/models/user.dart';
import 'package:patient_tracker/utils/validators.dart';

void main() {
  group('User.fromJson', () {
    test('reads the fields the backend sends', () {
      final user = User.fromJson({
        'id': 1,
        'full_name': 'Ali Khan',
        'email': 'ali@test.com',
        'phone': null,
        'role': 'patient',
        'preferred_language': 'en',
        'text_scale': 1,
        'created_at': '2026-11-12T10:00:00Z',
      });

      expect(user.id, 1);
      expect(user.fullName, 'Ali Khan');
      expect(user.phone, isNull);
      expect(user.textScale, 1.0);
      expect(user.roleLabel, 'Patient');
    });
  });

  group('Validators', () {
    test('phone accepts 11 to 13 digits with an optional +', () {
      expect(Validators.phone('03001234567'), isNull);
      expect(Validators.phone('+923001234567'), isNull);
      expect(Validators.phone(''), isNull); // optional
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('3001234567'), isNotNull); // only 10 digits
      // Spaces, dashes and brackets are ignored.
      expect(Validators.phone('0300-123 4567'), isNull);
      expect(Validators.normalizePhone('(0300) 123-4567'), '03001234567');
    });

    test('one field accepts an email or a phone number', () {
      expect(Validators.emailOrPhone('03198459347'), isNull);
      expect(Validators.emailOrPhone('ali@test.com'), isNull);
      expect(Validators.emailOrPhone(''), isNotNull); // required
      expect(Validators.emailOrPhone('ali@test'), isNotNull);
      expect(Validators.emailOrPhone('12345'), isNotNull);
    });

    test('email is optional but must be well formed', () {
      expect(Validators.email(''), isNull);
      expect(Validators.email('ali@test.com'), isNull);
      expect(Validators.email('ali@test'), isNotNull);
    });

    test('password needs at least 8 characters', () {
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password('password123'), isNull);
    });

    test('full name needs at least 2 characters', () {
      expect(Validators.fullName(' A '), isNotNull);
      expect(Validators.fullName('Ali Khan'), isNull);
    });
  });
}
