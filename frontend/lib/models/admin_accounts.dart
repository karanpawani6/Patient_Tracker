import 'patient_summary.dart';

/// A patient in the admin's Patients tab (`AdminPatientOut` in
/// backend/schemas.py, Step 8E): who they are, without medical data, plus
/// whether the record is archived (FR-27) and whether they can log in.
class AdminPatient {
  final PatientSummary summary;
  final bool isArchived;

  /// The patient's login account; null for walk-ins without the app.
  final int? userId;

  /// Whether that account can log in; null for walk-ins.
  final bool? accountActive;

  /// Booked appointments still to come (archiving cancels them).
  final int upcomingAppointments;

  const AdminPatient({
    required this.summary,
    required this.isArchived,
    this.userId,
    this.accountActive,
    required this.upcomingAppointments,
  });

  factory AdminPatient.fromJson(Map<String, dynamic> json) => AdminPatient(
        summary: PatientSummary.fromJson(json),
        isArchived: json['is_archived'] as bool,
        userId: json['user_id'] as int?,
        accountActive: json['account_active'] as bool?,
        upcomingAppointments: json['upcoming_appointments'] as int,
      );

  int get id => summary.id;
  String get fullName => summary.fullName;
  bool get hasAccount => userId != null;
}

/// A caregiver account, as the admin sees it (`CaregiverAccountOut`).
class CaregiverAccount {
  final int id;
  final String fullName;
  final String? email;
  final String? phone;
  final bool isActive;
  final DateTime createdAt;

  /// Patients who approved this caregiver.
  final int approvedPatients;

  const CaregiverAccount({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    required this.isActive,
    required this.createdAt,
    required this.approvedPatients,
  });

  factory CaregiverAccount.fromJson(Map<String, dynamic> json) =>
      CaregiverAccount(
        id: json['id'] as int,
        fullName: json['full_name'] as String,
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        isActive: json['is_active'] as bool,
        createdAt: DateTime.parse(json['created_at'] as String),
        approvedPatients: json['approved_patients'] as int,
      );

  /// "ali@x.com · 03001234567".
  String get contact => [?email, ?phone].join(' · ');
}
