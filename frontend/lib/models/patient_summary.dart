/// Who a patient is, without medical data (`PatientSummary` in
/// backend/schemas.py). What a receptionist sees (NFR-03).
class PatientSummary {
  final int id;
  final String patientCode;
  final String fullName;
  final DateTime dateOfBirth;
  final int age;
  final String gender;
  final String bloodGroup;
  final String? phone;
  final String? email;
  final String? address;

  /// False for walk-ins who do not use the app.
  final bool hasAccount;

  /// The user id of who registered the patient.
  final int registeredBy;
  final String registeredByName;
  final DateTime createdAt;

  /// Only in a duplicate warning: e.g. ["same phone number"].
  final List<String> matchReasons;

  const PatientSummary({
    required this.id,
    required this.patientCode,
    required this.fullName,
    required this.dateOfBirth,
    required this.age,
    required this.gender,
    required this.bloodGroup,
    this.phone,
    this.email,
    this.address,
    required this.hasAccount,
    required this.registeredBy,
    required this.registeredByName,
    required this.createdAt,
    this.matchReasons = const [],
  });

  factory PatientSummary.fromJson(Map<String, dynamic> json) {
    return PatientSummary(
      id: json['id'] as int,
      patientCode: json['patient_code'] as String,
      fullName: json['full_name'] as String,
      dateOfBirth: DateTime.parse(json['date_of_birth'] as String),
      age: json['age'] as int,
      gender: json['gender'] as String,
      bloodGroup: json['blood_group'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      hasAccount: json['has_account'] as bool,
      registeredBy: json['registered_by'] as int,
      registeredByName: json['registered_by_name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      matchReasons: [
        for (final r in (json['match_reasons'] as List? ?? const []))
          r as String,
      ],
    );
  }

  /// "Female, 81 · 03001234567".
  String get shortInfo {
    final g = gender[0].toUpperCase() + gender.substring(1);
    return ['$g, $age', ?phone].join(' · ');
  }
}
