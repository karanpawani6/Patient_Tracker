// Made-up data for the doctor, receptionist and admin screens.

String _iso(DateTime d) => d.toUtc().toIso8601String();

Map<String, dynamic> patientSummaryJson(
  int id,
  String name,
  String code, {
  bool archived = false,
}) => {
  'id': id,
  'patient_code': code,
  'full_name': name,
  'date_of_birth': '1962-03-07',
  'age': 40 + id,
  'gender': id.isEven ? 'male' : 'female',
  'blood_group': 'O+',
  'phone': '0300123456$id',
  'email': null,
  'address': null,
  'has_account': id != 3,
  'registered_by': 1,
  'registered_by_name': id == 3 ? 'Sara Javed' : name,
  'created_at': '2026-11-20T10:00:00+05:00',
  'match_reasons': <String>[],
  'is_archived': archived,
  'user_id': id == 3 ? null : 100 + id,
  'account_active': id == 3 ? null : !archived,
  'upcoming_appointments': id == 1 ? 1 : 0,
};

List<Map<String, dynamic>> patientsJson() => [
  patientSummaryJson(1, 'Amina Siddiqui', 'PT-000045'),
  patientSummaryJson(2, 'Bilal Ahmed', 'PT-000046'),
  patientSummaryJson(3, 'Kashif Raza', 'PT-000047'),
];

Map<String, dynamic> _staff(
  int id,
  String name,
  String role, {
  bool active = true,
  String? specialization,
  int upcoming = 0,
}) => {
  'id': id,
  'full_name': name,
  'email': '${name.split(' ').first.toLowerCase()}@hospital.pk',
  'phone': null,
  'role': role,
  'is_active': active,
  'created_at': '2026-10-01T10:00:00+05:00',
  'specialization': specialization,
  'license_number': specialization == null ? null : 'PMDC-$id$id$id',
  'upcoming_appointments': upcoming,
};

List<Map<String, dynamic>> staffJson() => [
  _staff(4, 'Ayesha Khan', 'doctor', specialization: 'Cardiology', upcoming: 6),
  _staff(
    5,
    'Hamza Malik',
    'doctor',
    active: false,
    specialization: 'General medicine',
  ),
  _staff(8, 'Sara Javed', 'receptionist'),
];

Map<String, dynamic> feedbackJson() => {
  'doctors': [
    {
      'doctor_id': 4,
      'doctor_name': 'Ayesha Khan',
      'specialization': 'Cardiology',
      'is_active': true,
      'ratings': 12,
      'average': 4.6,
    },
    {
      'doctor_id': 5,
      'doctor_name': 'Hamza Malik',
      'specialization': 'General medicine',
      'is_active': false,
      'ratings': 0,
      'average': null,
    },
  ],
  'feedback': [
    {
      'id': 1,
      'rating': 5,
      'comment': 'Very patient and clear.',
      'created_at': '2026-11-22T10:00:00+05:00',
      'visit_date': '2026-11-21T10:00:00+05:00',
      'doctor_id': 4,
      'doctor_name': 'Ayesha Khan',
      'patient_code': 'PT-000045',
      'patient_name': 'Amina Siddiqui',
    },
  ],
};

Map<String, dynamic> _log(
  int i,
  String user,
  String role,
  String action,
  String kind,
  String description,
) => {
  'id': 100 - i,
  'created_at': _iso(DateTime.now().subtract(Duration(hours: i * 3))),
  'user_id': i,
  'user_name': user,
  'user_role': role,
  'patient_id': 7,
  'patient_code': 'PT-000045',
  'patient_name': 'Amina Siddiqui',
  'action': action,
  'kind': kind,
  'description': description,
  'details': i == 2 ? 'Penicillin' : null,
  'ip_address': '127.0.0.1',
};

List<Map<String, dynamic>> logsJson() => [
  _log(1, 'Ayesha Khan', 'doctor', 'view_record', 'view', 'Viewed the record'),
  _log(2, 'Amina Siddiqui', 'patient', 'add_allergy', 'change',
      'Added an allergy'),
  _log(3, 'Sara Javed', 'receptionist', 'book_appointment', 'change',
      'Booked an appointment'),
  _log(4, 'Hamza Malik', 'doctor', 'denied:view_record', 'denied',
      'Tried to view the record'),
];
