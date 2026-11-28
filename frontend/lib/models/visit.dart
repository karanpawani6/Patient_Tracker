/// A checkup and what the doctor wrote (`VisitOut` in backend/schemas.py).
/// Visits are never edited or deleted (FR-15); a correction is a new visit
/// with [correctsVisitId] set.
class Visit {
  final int id;
  final DateTime visitDate;
  final int doctorId;
  final String doctorName;
  final String doctorSpecialization;
  final String diagnosis;
  final String? notes;
  final List<Prescription> prescriptions;

  /// The patient's long-term conditions this visit dealt with.
  final List<LinkedCondition> conditions;

  /// Set when this visit corrects an earlier one.
  final int? correctsVisitId;

  /// Later visits that correct this one.
  final List<int> correctedByVisitIds;

  /// The patient's rating of this visit (FR-21). Always null for doctors:
  /// the server does not send it to them.
  final VisitFeedback? feedback;

  const Visit({
    required this.id,
    required this.visitDate,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialization,
    required this.diagnosis,
    this.notes,
    required this.prescriptions,
    required this.conditions,
    this.correctsVisitId,
    required this.correctedByVisitIds,
    this.feedback,
  });

  factory Visit.fromJson(Map<String, dynamic> json) {
    return Visit(
      id: json['id'] as int,
      visitDate: DateTime.parse(json['visit_date'] as String),
      doctorId: json['doctor_id'] as int,
      doctorName: json['doctor_name'] as String,
      doctorSpecialization: json['doctor_specialization'] as String,
      diagnosis: json['diagnosis'] as String,
      notes: json['notes'] as String?,
      prescriptions: [
        for (final p in json['prescriptions'] as List)
          Prescription.fromJson(p as Map<String, dynamic>),
      ],
      conditions: [
        for (final c in json['conditions'] as List)
          LinkedCondition.fromJson(c as Map<String, dynamic>),
      ],
      correctsVisitId: json['corrects_visit_id'] as int?,
      correctedByVisitIds: [
        for (final id in json['corrected_by_visit_ids'] as List) id as int,
      ],
      feedback: json['feedback'] == null
          ? null
          : VisitFeedback.fromJson(json['feedback'] as Map<String, dynamic>),
    );
  }

  bool get isCorrected => correctedByVisitIds.isNotEmpty;

  /// FR-21: an original visit (not a correction) that has no rating yet.
  bool get canBeRated => correctsVisitId == null && feedback == null;
}

/// A 1 to 5 star rating of a visit, with an optional comment (FR-21).
class VisitFeedback {
  final int rating;
  final String? comment;
  final DateTime createdAt;

  const VisitFeedback(this.rating, this.comment, this.createdAt);

  factory VisitFeedback.fromJson(Map<String, dynamic> json) => VisitFeedback(
        json['rating'] as int,
        json['comment'] as String?,
        DateTime.parse(json['created_at'] as String),
      );
}

class Prescription {
  final String medicineName;
  final String dosage;
  final String frequency;
  final int? durationDays;
  final String? instructions;

  const Prescription({
    required this.medicineName,
    required this.dosage,
    required this.frequency,
    this.durationDays,
    this.instructions,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) => Prescription(
        medicineName: json['medicine_name'] as String,
        dosage: json['dosage'] as String,
        frequency: json['frequency'] as String,
        durationDays: json['duration_days'] as int?,
        instructions: json['instructions'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'medicine_name': medicineName,
        'dosage': dosage,
        'frequency': frequency,
        'duration_days': durationDays,
        'instructions': instructions,
      };

  /// "500 mg · twice a day · 7 days · after meals".
  String get details => [
        dosage,
        frequency,
        if (durationDays != null) '$durationDays days',
        ?instructions,
      ].join(' · ');
}

class LinkedCondition {
  final int id;
  final String conditionName;
  const LinkedCondition(this.id, this.conditionName);

  factory LinkedCondition.fromJson(Map<String, dynamic> json) =>
      LinkedCondition(json['id'] as int, json['condition_name'] as String);
}

/// FR-16: a prescribed medicine that matches a recorded allergy.
class AllergyWarning {
  final String medicineName;
  final String allergen;
  final String? severity;
  final String? reaction;

  const AllergyWarning(
      this.medicineName, this.allergen, this.severity, this.reaction);

  factory AllergyWarning.fromJson(Map<String, dynamic> json) => AllergyWarning(
        json['medicine_name'] as String,
        json['allergen'] as String,
        json['severity'] as String?,
        json['reaction'] as String?,
      );
}
