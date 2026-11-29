// Made-up data for the screenshot tool, shaped like the backend's JSON.

String _iso(DateTime d) => d.toUtc().toIso8601String();

/// A time on the half hour, [hoursFromNow] hours from now.
DateTime _slot(int hoursFromNow) {
  final t = DateTime.now().add(Duration(hours: hoursFromNow));
  return DateTime(t.year, t.month, t.day, t.hour, t.minute < 30 ? 30 : 0)
      .add(Duration(hours: t.minute < 30 ? 0 : 1));
}

Map<String, dynamic> userJson(String role) => {
  'id': 3,
  'full_name': switch (role) {
    'doctor' => 'Ayesha Khan',
    'admin' => 'Admin User',
    _ => 'Amina Siddiqui',
  },
  'email': 'amina@example.com',
  'phone': '03001234567',
  'role': role == 'none' ? 'patient' : role,
  'preferred_language': 'en',
  'text_scale': 1.0,
};

Map<String, dynamic> recordJson() => {
  'profile': {
    'id': 7,
    'patient_code': 'PT-000045',
    'user_id': 3,
    'full_name': 'Amina Siddiqui',
    'date_of_birth': '1962-03-07',
    'age': 64,
    'gender': 'female',
    'blood_group': 'O+',
    'phone': '03001234567',
    'email': 'amina@example.com',
    'address': 'Gulshan-e-Iqbal, Karachi',
    'is_archived': false,
    'created_at': '2026-11-20T10:00:00+05:00',
    'updated_at': '2026-11-20T10:00:00+05:00',
    'registered_by_name': 'Amina Siddiqui',
    'updated_by_name': null,
  },
  'conditions': [
    {
      'id': 1,
      'condition_name': 'Hypertension',
      'diagnosed_on': '2015-06-01',
      'notes': null,
      'entered_by': 3,
      'entered_by_name': 'Amina Siddiqui',
      'created_at': '2026-11-20T10:05:00+05:00',
      'updated_at': null,
    },
    {
      'id': 2,
      'condition_name': 'Type 2 diabetes',
      'diagnosed_on': '2019-02-11',
      'notes': 'Diet controlled at first',
      'entered_by': 4,
      'entered_by_name': 'Ayesha Khan',
      'created_at': '2026-11-21T10:05:00+05:00',
      'updated_at': null,
    },
  ],
  'allergies': [
    {
      'id': 3,
      'allergen': 'Penicillin',
      'reaction': 'Rash',
      'severity': 'severe',
      'entered_by': 3,
      'entered_by_name': 'Amina Siddiqui',
      'created_at': '2026-11-21T09:00:00+05:00',
      'updated_at': null,
    },
  ],
  'medications': [
    {
      'id': 4,
      'name': 'Metformin',
      'dosage': '500 mg',
      'frequency': 'Twice daily',
      'start_date': '2019-02-11',
      'end_date': null,
      'notes': null,
      'entered_by': 3,
      'entered_by_name': 'Amina Siddiqui',
      'created_at': '2026-11-21T09:00:00+05:00',
      'updated_at': null,
    },
    {
      'id': 5,
      'name': 'Amlodipine',
      'dosage': '5 mg',
      'frequency': 'Once daily',
      'start_date': '2015-06-01',
      'end_date': null,
      'notes': null,
      'entered_by': 3,
      'entered_by_name': 'Amina Siddiqui',
      'created_at': '2026-11-21T09:00:00+05:00',
      'updated_at': null,
    },
  ],
  'reports': [
    {
      'id': 1,
      'title': 'Blood test',
      'file_type': 'pdf',
      'file_size_bytes': 245000,
      'uploaded_by_name': 'Amina Siddiqui',
      'uploaded_at': '2026-11-12T09:00:00+05:00',
    },
    {
      'id': 2,
      'title': 'ECG report',
      'file_type': 'png',
      'file_size_bytes': 1200000,
      'uploaded_by_name': 'Ayesha Khan',
      'uploaded_at': '2026-10-28T09:00:00+05:00',
    },
  ],
};

List<Map<String, dynamic>> visitsJson() => [
  {
    'id': 11,
    'visit_date': _iso(DateTime.now().subtract(const Duration(days: 12))),
    'doctor_id': 4,
    'doctor_name': 'Ayesha Khan',
    'doctor_specialization': 'Cardiology',
    'diagnosis': 'Blood pressure review',
    'notes': 'BP stable; review in four weeks.',
    'prescriptions': [
      {
        'id': 1,
        'medicine_name': 'Amlodipine',
        'dosage': '5 mg',
        'frequency': 'Once daily',
        'duration_days': 30,
        'instructions': null,
      },
    ],
    'conditions': [
      {'id': 1, 'condition_name': 'Hypertension'},
    ],
    'corrects_visit_id': null,
    'corrected_by_visit_ids': [],
    'feedback': null,
  },
  {
    'id': 10,
    'visit_date': _iso(DateTime.now().subtract(const Duration(days: 70))),
    'doctor_id': 4,
    'doctor_name': 'Ayesha Khan',
    'doctor_specialization': 'Cardiology',
    'diagnosis': 'Type 2 diabetes follow-up',
    'notes': 'Fasting glucose improving.',
    'prescriptions': [
      {
        'id': 2,
        'medicine_name': 'Metformin',
        'dosage': '500 mg',
        'frequency': 'Twice daily',
        'duration_days': 60,
        'instructions': 'After meals',
      },
    ],
    'conditions': [
      {'id': 2, 'condition_name': 'Type 2 diabetes'},
    ],
    'corrects_visit_id': null,
    'corrected_by_visit_ids': [],
    'feedback': {
      'rating': 5,
      'comment': null,
      'created_at': '2026-09-22T10:00:00+05:00',
    },
  },
];

Map<String, dynamic> appointmentJson(
  int id, {
  required int hoursFromNow,
  String status = 'booked',
}) {
  final start = _slot(hoursFromNow);
  return {
    'id': id,
    'patient_id': 7,
    'patient_code': 'PT-000045',
    'patient_name': id == 2 ? 'Bilal Ahmed' : 'Amina Siddiqui',
    'doctor_id': 4,
    'doctor_name': 'Ayesha Khan',
    'start_time': _iso(start),
    'end_time': _iso(start.add(const Duration(minutes: 30))),
    'status': status,
    'reason': id == 1 ? 'Blood pressure follow-up' : 'Check-up',
    'booked_by_name': 'Amina Siddiqui',
  };
}

List<Map<String, dynamic>> doctorsJson() => [
  for (final (id, name, spec) in [
    (4, 'Ayesha Khan', 'Cardiology'),
    (5, 'Hamza Malik', 'General medicine'),
    (6, 'Sana Tariq', 'Endocrinology'),
  ])
    {
      'id': id,
      'full_name': name,
      'specialization': spec,
      'license_number': 'PMDC-$id$id$id',
      'hours': [
        for (var d = 0; d < 5; d++)
          {'weekday': d, 'start_time': '09:00:00', 'end_time': '17:00:00'},
      ],
      'upcoming_leaves': [],
    },
];

List<Map<String, dynamic>> caregiverLinksJson() => [
  {
    'id': 1,
    'status': 'pending',
    'relationship': 'Daughter',
    'requested_at': _iso(DateTime.now().subtract(const Duration(days: 1))),
    'responded_at': null,
    'patient_id': 7,
    'patient_code': 'PT-000045',
    'patient_name': 'Amina Siddiqui',
    'caregiver_name': 'Nadia Ali',
    'caregiver_email': 'nadia@example.com',
    'caregiver_phone': null,
  },
  {
    'id': 2,
    'status': 'approved',
    'relationship': 'Son',
    'requested_at': _iso(DateTime.now().subtract(const Duration(days: 40))),
    'responded_at': _iso(DateTime.now().subtract(const Duration(days: 39))),
    'patient_id': 7,
    'patient_code': 'PT-000045',
    'patient_name': 'Amina Siddiqui',
    'caregiver_name': 'Usman Siddiqui',
    'caregiver_email': null,
    'caregiver_phone': '03111234567',
  },
];
