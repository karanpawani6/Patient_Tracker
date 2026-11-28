import 'patient_summary.dart';

/// A patient in the admin's list (`AdminPatientOut` in backend/schemas.py):
/// who they are and who their doctor is (FR-24).
class AdminPatient {
  final PatientSummary summary;
  final int? assignedDoctorId;
  final String? assignedDoctorName;

  /// Booked appointments still to come with the current doctor. They are
  /// cancelled if the patient is moved to another doctor.
  final int upcomingAppointments;

  const AdminPatient({
    required this.summary,
    this.assignedDoctorId,
    this.assignedDoctorName,
    required this.upcomingAppointments,
  });

  factory AdminPatient.fromJson(Map<String, dynamic> json) => AdminPatient(
        summary: PatientSummary.fromJson(json),
        assignedDoctorId: json['assigned_doctor_id'] as int?,
        assignedDoctorName: json['assigned_doctor_name'] as String?,
        upcomingAppointments: json['upcoming_appointments'] as int,
      );

  bool get hasDoctor => assignedDoctorId != null;
}
