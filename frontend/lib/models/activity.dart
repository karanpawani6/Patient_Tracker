import '../l10n/l10n.dart';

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

  /// "Sara Khan (Caregiver)", the role in the language in use.
  String get who =>
      '${L10n.iso(userName)} (${L10n.current.roleName(userRole)})';

  /// What they did, e.g. "edited an allergy". The server sends it in
  /// English; in Urdu the app words it itself from the action code.
  String get sentence {
    if (!L10n.isUrdu) return description;
    if (action.startsWith('denied:')) return L10n.current.deniedAccess;
    return L10n.current.actionText(action);
  }
}
