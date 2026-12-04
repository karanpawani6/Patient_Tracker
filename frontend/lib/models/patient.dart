import '../l10n/l10n.dart';
import '../utils/dates.dart';
import 'report.dart';

/// A patient's profile, as returned by the backend (`PatientOut` in schemas.py).
class PatientProfile {
  final int id;

  /// The unique patient ID shown to people, e.g. "PT-000001" (FR-09).
  final String patientCode;
  final String fullName;
  final DateTime dateOfBirth;
  final int age;
  final String gender;
  final String bloodGroup;
  final String? phone;
  final String? email;
  final String? address;

  /// Who created the profile and when (the patient, or a receptionist).
  final String registeredByName;
  final DateTime createdAt;

  /// Who last changed it; null if nobody has changed it yet.
  final String? updatedByName;
  final DateTime updatedAt;

  /// FR-27: archived by an admin. Only admins can still open it, read-only.
  final bool isArchived;

  /// The patient's login email, if they have an account with one. The
  /// profile's email is then this one, and the form shows it read-only.
  final String? accountEmail;

  const PatientProfile({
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
    required this.registeredByName,
    required this.createdAt,
    this.updatedByName,
    required this.updatedAt,
    this.isArchived = false,
    this.accountEmail,
  });

  factory PatientProfile.fromJson(Map<String, dynamic> json) {
    return PatientProfile(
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
      registeredByName: json['registered_by_name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedByName: json['updated_by_name'] as String?,
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isArchived: json['is_archived'] as bool? ?? false,
      accountEmail: json['account_email'] as String?,
    );
  }
}

/// The kind of value a form field holds.
enum FieldType { text, longText, date, choice }

/// Describes one field of a record section, so a single form and a single
/// list can serve conditions, allergies and medications alike.
class FieldSpec {
  /// The JSON key the backend uses (see ConditionIn etc. in schemas.py).
  final String key;
  final FieldType type;
  final bool required;
  final List<String> choices;

  const FieldSpec(
    this.key, {
    this.type = FieldType.text,
    this.required = false,
    this.choices = const [],
  });

  /// "Diagnosed on", in the language in use (fieldLabel in the ARB files).
  String get label => L10n.current.fieldLabel(key);

  /// How a stored choice is shown, e.g. 'severe' -> "Severe".
  String choiceLabel(String value) =>
      key == 'severity' ? L10n.current.severityName(value) : value;
}

/// The three lists in a patient record. They mirror SECTIONS in
/// backend/routers/patients.py: same URL names, same fields.
enum RecordSection {
  conditions([
    FieldSpec('condition_name', required: true),
    FieldSpec('diagnosed_on', type: FieldType.date),
    FieldSpec('notes', type: FieldType.longText),
  ]),
  allergies([
    FieldSpec('allergen', required: true),
    FieldSpec('reaction'),
    FieldSpec(
      'severity',
      type: FieldType.choice,
      choices: ['mild', 'moderate', 'severe'],
    ),
  ]),
  medications([
    FieldSpec('name', required: true),
    FieldSpec('dosage', type: FieldType.text),
    FieldSpec('frequency'),
    FieldSpec('start_date', type: FieldType.date),
    FieldSpec('end_date', type: FieldType.date),
  ]);

  final List<FieldSpec> fields;

  const RecordSection(this.fields);

  /// "Medical history", in the language in use.
  String get title => switch (this) {
    conditions => L10n.current.secConditions,
    allergies => L10n.current.secAllergies,
    medications => L10n.current.secMedications,
  };

  /// One item, for labels such as "Add allergy".
  String get singular => switch (this) {
    conditions => L10n.current.itemCondition,
    allergies => L10n.current.itemAllergy,
    medications => L10n.current.itemMedication,
  };

  /// The field shown as the title of each entry in the list.
  FieldSpec get mainField => fields.first;
}

/// One condition, allergy or medication, with who entered it (FR-08).
class HealthEntry {
  final int id;

  /// The section's own fields, keyed like the JSON (e.g. 'allergen').
  final Map<String, dynamic> values;
  final String enteredByName;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Who last edited it; null if never edited.
  final String? updatedByName;

  const HealthEntry({
    required this.id,
    required this.values,
    required this.enteredByName,
    required this.createdAt,
    this.updatedAt,
    this.updatedByName,
  });

  factory HealthEntry.fromJson(
    RecordSection section,
    Map<String, dynamic> json,
  ) {
    return HealthEntry(
      id: json['id'] as int,
      values: {for (final f in section.fields) f.key: json[f.key]},
      enteredByName: json['entered_by_name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      updatedByName: json['updated_by_name'] as String?,
    );
  }

  /// A short line with the non-empty secondary fields, for the list.
  String summary(RecordSection section) {
    final parts = <String>[];
    for (final f in section.fields.skip(1)) {
      final value = values[f.key];
      if (value == null || value.toString().isEmpty) continue;
      final text = switch (f.type) {
        FieldType.date => Dates.display(DateTime.parse(value as String)),
        FieldType.choice => f.choiceLabel(value.toString()),
        _ => L10n.iso(value),
      };
      parts.add('${f.label}: $text');
    }
    return parts.join('  ·  ');
  }
}

/// Everything on one patient's record screen (`PatientRecord` in schemas.py).
class PatientRecord {
  final PatientProfile profile;
  final Map<RecordSection, List<HealthEntry>> entries;

  /// Uploaded reports, newest first (FR-07).
  final List<Report> reports;

  const PatientRecord(this.profile, this.entries, this.reports);

  factory PatientRecord.fromJson(Map<String, dynamic> json) {
    return PatientRecord(
      PatientProfile.fromJson(json['profile'] as Map<String, dynamic>),
      {
        for (final section in RecordSection.values)
          section: [
            for (final item in json[section.name] as List)
              HealthEntry.fromJson(section, item as Map<String, dynamic>),
          ],
      },
      [
        for (final item in json['reports'] as List)
          Report.fromJson(item as Map<String, dynamic>),
      ],
    );
  }
}
