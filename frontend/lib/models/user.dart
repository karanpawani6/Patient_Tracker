/// The logged-in user, as returned by the backend (`UserOut` in schemas.py).
class User {
  final int id;
  final String fullName;
  final String? email;
  final String? phone;

  /// One of: patient, caregiver, doctor, receptionist, admin.
  final String role;
  final String preferredLanguage;
  final double textScale;

  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.preferredLanguage,
    required this.textScale,
  });

  /// Builds a User from the JSON map the API sends.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      fullName: json['full_name'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      role: json['role'] as String,
      preferredLanguage: (json['preferred_language'] as String?) ?? 'en',
      textScale: ((json['text_scale'] as num?) ?? 1.0).toDouble(),
    );
  }

  /// Role with a capital first letter, for display ("Doctor").
  String get roleLabel => role[0].toUpperCase() + role.substring(1);
}
