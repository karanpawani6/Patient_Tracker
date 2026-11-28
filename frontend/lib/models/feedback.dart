/// The admin's feedback page (FR-22): `FeedbackOverview` in
/// backend/schemas.py.
class FeedbackOverview {
  final List<DoctorRating> doctors;
  final List<FeedbackEntry> feedback;
  const FeedbackOverview(this.doctors, this.feedback);

  factory FeedbackOverview.fromJson(Map<String, dynamic> json) =>
      FeedbackOverview(
        [
          for (final d in json['doctors'] as List)
            DoctorRating.fromJson(d as Map<String, dynamic>),
        ],
        [
          for (final f in json['feedback'] as List)
            FeedbackEntry.fromJson(f as Map<String, dynamic>),
        ],
      );
}

/// One doctor's average rating. [average] is null with no ratings yet.
class DoctorRating {
  final int doctorId;
  final String doctorName;
  final String specialization;
  final bool isActive;
  final int ratings;
  final double? average;

  const DoctorRating({
    required this.doctorId,
    required this.doctorName,
    required this.specialization,
    required this.isActive,
    required this.ratings,
    this.average,
  });

  factory DoctorRating.fromJson(Map<String, dynamic> json) => DoctorRating(
        doctorId: json['doctor_id'] as int,
        doctorName: json['doctor_name'] as String,
        specialization: json['specialization'] as String,
        isActive: json['is_active'] as bool,
        ratings: json['ratings'] as int,
        average: (json['average'] as num?)?.toDouble(),
      );
}

/// One patient's rating of one visit.
class FeedbackEntry {
  final int id;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final DateTime visitDate;
  final int doctorId;
  final String doctorName;
  final String patientCode;
  final String patientName;

  const FeedbackEntry({
    required this.id,
    required this.rating,
    this.comment,
    required this.createdAt,
    required this.visitDate,
    required this.doctorId,
    required this.doctorName,
    required this.patientCode,
    required this.patientName,
  });

  factory FeedbackEntry.fromJson(Map<String, dynamic> json) => FeedbackEntry(
        id: json['id'] as int,
        rating: json['rating'] as int,
        comment: json['comment'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
        visitDate: DateTime.parse(json['visit_date'] as String),
        doctorId: json['doctor_id'] as int,
        doctorName: json['doctor_name'] as String,
        patientCode: json['patient_code'] as String,
        patientName: json['patient_name'] as String,
      );
}
