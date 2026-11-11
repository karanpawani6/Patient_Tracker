/// Form checks that run in the app before anything is sent to the server.
/// They mirror the rules in backend/schemas.py, so the user gets instant
/// feedback. The server still checks everything again (never trust the client).
///
/// Each function returns null when the value is fine, or an error message.
class Validators {
  // Same pattern as PHONE_PATTERN in backend/schemas.py.
  static final RegExp _phone = RegExp(r'^\+?[0-9]{11,13}$');
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? fullName(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 2) return 'Enter your full name';
    if (text.length > 100) return 'Name is too long';
    return null;
  }

  /// Optional field: empty is allowed, but if filled it must look like an email.
  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!_email.hasMatch(text)) return 'Enter a valid email address';
    return null;
  }

  /// Removes the spaces, dashes and brackets people naturally type in a phone
  /// number, so "0300-123 4567" becomes "03001234567". The server only
  /// accepts digits (and a leading +), so we clean the number before sending.
  static String normalizePhone(String value) {
    return value.replaceAll(RegExp(r'[\s\-()]'), '');
  }

  /// Optional field: empty is allowed, but if filled it must be 11 to 13 digits.
  static String? phone(String? value) {
    final text = normalizePhone(value ?? '');
    if (text.isEmpty) return null;
    if (!_phone.hasMatch(text)) {
      final digits = text.replaceAll(RegExp(r'[^0-9]'), '').length;
      return 'A phone number needs 11 to 13 digits (you entered $digits). '
          'Example: 03001234567';
    }
    return null;
  }

  /// True when the text should be treated as an email (it contains "@").
  /// Anything else in a combined "email or phone" field is a phone number.
  static bool looksLikeEmail(String value) => value.contains('@');

  /// For a single field that accepts either an email or a phone number.
  /// Required: one of the two must be given.
  static String? emailOrPhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your email or phone number';
    return looksLikeEmail(text) ? email(text) : phone(text);
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.length < 8) return 'Password must be at least 8 characters';
    if (text.length > 128) return 'Password is too long';
    return null;
  }

  static String? required(String? value, String message) {
    if ((value ?? '').trim().isEmpty) return message;
    return null;
  }
}
