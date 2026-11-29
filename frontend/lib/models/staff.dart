import '../l10n/l10n.dart';

/// A doctor or receptionist account, as the admin sees it (`StaffOut` in
/// backend/schemas.py). FR-23.
class Staff {
  final int id;
  final String fullName;
  final String? email;
  final String? phone;

  /// 'doctor' or 'receptionist'.
  final String role;
  final bool isActive;
  final DateTime createdAt;
  final String? specialization;
  final String? licenseNumber;

  /// Doctors: booked appointments still to come.
  final int upcomingAppointments;

  const Staff({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    required this.role,
    required this.isActive,
    required this.createdAt,
    this.specialization,
    this.licenseNumber,
    required this.upcomingAppointments,
  });

  factory Staff.fromJson(Map<String, dynamic> json) => Staff(
    id: json['id'] as int,
    fullName: json['full_name'] as String,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    role: json['role'] as String,
    isActive: json['is_active'] as bool,
    createdAt: DateTime.parse(json['created_at'] as String),
    specialization: json['specialization'] as String?,
    licenseNumber: json['license_number'] as String?,
    upcomingAppointments: json['upcoming_appointments'] as int,
  );

  bool get isDoctor => role == 'doctor';

  /// "Doctor" or "Receptionist" in the language in use.
  String get roleLabel => L10n.current.roleName(role);

  /// "Dr. Ahmed Raza" for doctors, the plain name otherwise. The name keeps
  /// its own order inside Urdu text (L10n.iso).
  String get displayName => isDoctor
      ? L10n.current.doctorName(L10n.iso(fullName))
      : L10n.iso(fullName);

  /// How to reach them: "ahmed@x.com · 03001234567".
  String get contact => [?email, ?phone].join(' · ');
}
