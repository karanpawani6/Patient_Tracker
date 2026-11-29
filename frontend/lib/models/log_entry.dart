import '../l10n/l10n.dart';

/// One row of the access log, as the admin sees it (`LogEntryOut` in
/// backend/schemas.py). FR-25, FR-26.
class LogEntry {
  final int id;
  final DateTime createdAt;
  final int userId;
  final String userName;
  final String userRole;
  final int? patientId;
  final String? patientCode;
  final String? patientName;
  final String action;

  /// add, edit, archive, upload, create, update, access, view, denied,
  /// admin or other: picks the icon and colour.
  final String kind;

  /// e.g. "opened the record", "was refused: opened the record".
  final String description;
  final String? details;
  final String? ipAddress;

  const LogEntry({
    required this.id,
    required this.createdAt,
    required this.userId,
    required this.userName,
    required this.userRole,
    this.patientId,
    this.patientCode,
    this.patientName,
    required this.action,
    required this.kind,
    required this.description,
    this.details,
    this.ipAddress,
  });

  factory LogEntry.fromJson(Map<String, dynamic> json) => LogEntry(
    id: json['id'] as int,
    createdAt: DateTime.parse(json['created_at'] as String),
    userId: json['user_id'] as int,
    userName: json['user_name'] as String,
    userRole: json['user_role'] as String,
    patientId: json['patient_id'] as int?,
    patientCode: json['patient_code'] as String?,
    patientName: json['patient_name'] as String?,
    action: json['action'] as String,
    kind: json['kind'] as String,
    description: json['description'] as String,
    details: json['details'] as String?,
    ipAddress: json['ip_address'] as String?,
  );

  bool get isDenied => kind == 'denied';

  /// "Sana Ali (PT-000007)", or null when no patient is involved.
  String? get patientLabel => patientId == null
      ? null
      : '${L10n.iso(patientName ?? L10n.current.roleName('patient'))} '
            '(${L10n.iso(patientCode ?? '#$patientId')})';

  /// "Sara Khan (Caregiver)", the role in the language in use.
  String get who =>
      '${L10n.iso(userName)} (${L10n.current.roleName(userRole)})';

  /// What they did, e.g. "opened the record". The server sends it in
  /// English; in Urdu the app words it itself from the action code, like
  /// the patient's activity page (models/activity.dart).
  String get sentence {
    if (!L10n.isUrdu) return description;
    if (isDenied) return L10n.current.deniedAccess;
    return L10n.current.actionText(action);
  }
}

/// What the admin filters the log by (FR-26). Ids come from tapping a row
/// ("Only this user"); the texts from the search boxes.
class LogFilter {
  final int? userId;
  final String? userLabel;
  final int? patientId;
  final String? patientLabel;
  final String userText;
  final String patientText;
  final bool onlyDenied;

  const LogFilter({
    this.userId,
    this.userLabel,
    this.patientId,
    this.patientLabel,
    this.userText = '',
    this.patientText = '',
    this.onlyDenied = false,
  });

  Map<String, dynamic> toQuery() => {
    'user_id': ?userId,
    'patient_id': ?patientId,
    if (userText.trim().isNotEmpty) 'user_q': userText.trim(),
    if (patientText.trim().isNotEmpty) 'patient_q': patientText.trim(),
    if (onlyDenied) 'only_denied': true,
  };
}
