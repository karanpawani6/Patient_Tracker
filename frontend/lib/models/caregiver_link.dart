import '../l10n/l10n.dart';

/// A caregiver's link to a patient (`CaregiverLinkOut` in backend/schemas.py,
/// FR-04). The same object is shown to both sides: the patient sees who
/// the caregiver is, the caregiver sees which patient it is about.
class CaregiverLink {
  final int id;

  /// 'pending', 'approved', 'rejected' or 'removed'.
  final String status;
  final String? relationship;
  final DateTime requestedAt;
  final DateTime? respondedAt;

  final int patientId;
  final String patientCode;

  /// Null for a caregiver until the patient approves (privacy).
  final String? patientName;

  final String caregiverName;
  final String? caregiverEmail;
  final String? caregiverPhone;

  const CaregiverLink({
    required this.id,
    required this.status,
    this.relationship,
    required this.requestedAt,
    this.respondedAt,
    required this.patientId,
    required this.patientCode,
    this.patientName,
    required this.caregiverName,
    this.caregiverEmail,
    this.caregiverPhone,
  });

  factory CaregiverLink.fromJson(Map<String, dynamic> json) {
    final responded = json['responded_at'] as String?;
    return CaregiverLink(
      id: json['id'] as int,
      status: json['status'] as String,
      relationship: json['relationship'] as String?,
      requestedAt: DateTime.parse(json['requested_at'] as String),
      respondedAt: responded == null ? null : DateTime.parse(responded),
      patientId: json['patient_id'] as int,
      patientCode: json['patient_code'] as String,
      patientName: json['patient_name'] as String?,
      caregiverName: json['caregiver_name'] as String,
      caregiverEmail: json['caregiver_email'] as String?,
      caregiverPhone: json['caregiver_phone'] as String?,
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';

  /// "Daughter · ali@test.com · 03001234567", skipping what is missing.
  String get caregiverContact => [
    relationship,
    caregiverEmail,
    caregiverPhone,
  ].whereType<String>().where((s) => s.isNotEmpty).map(L10n.iso).join(' · ');
}
