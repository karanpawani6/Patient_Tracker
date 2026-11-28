/// One line of a patient's activity history (`ActivityOut` in
/// backend/schemas.py): who did what, and when.
class Activity {
  final int id;

  /// The backend's code, e.g. "edit_allergies".
  final String action;

  /// add, edit, archive, upload, create, update, access, view, denied, other.
  final String kind;

  /// "edited an allergy".
  final String description;

  /// "Peanuts: severity: mild → severe", or null.
  final String? details;
  final String userName;
  final String userRole;
  final DateTime createdAt;

  const Activity({
    required this.id,
    required this.action,
    required this.kind,
    required this.description,
    this.details,
    required this.userName,
    required this.userRole,
    required this.createdAt,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] as int,
      action: json['action'] as String,
      kind: json['kind'] as String,
      description: json['description'] as String,
      details: json['details'] as String?,
      userName: json['user_name'] as String,
      userRole: json['user_role'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// "Sara Khan (Caregiver)".
  String get who =>
      '$userName (${userRole[0].toUpperCase()}${userRole.substring(1)})';
}
