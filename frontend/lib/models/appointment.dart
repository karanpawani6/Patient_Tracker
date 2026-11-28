/// A booked slot with a doctor (`AppointmentOut` in backend/schemas.py).
class Appointment {
  final int id;
  final int patientId;
  final String patientCode;
  final String patientName;
  final int doctorId;
  final String doctorName;
  final DateTime startTime;
  final DateTime endTime;

  /// 'booked', 'cancelled', 'completed' or 'no_show'.
  final String status;
  final String? reason;
  final String bookedByName;

  const Appointment({
    required this.id,
    required this.patientId,
    required this.patientCode,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.reason,
    required this.bookedByName,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] as int,
        patientId: json['patient_id'] as int,
        patientCode: json['patient_code'] as String,
        patientName: json['patient_name'] as String,
        doctorId: json['doctor_id'] as int,
        doctorName: json['doctor_name'] as String,
        startTime: DateTime.parse(json['start_time'] as String),
        endTime: DateTime.parse(json['end_time'] as String),
        status: json['status'] as String,
        reason: json['reason'] as String?,
        bookedByName: json['booked_by_name'] as String,
      );

  /// Still to come and not cancelled: these can be cancelled (FR-18).
  bool get isUpcoming =>
      status == 'booked' && startTime.isAfter(DateTime.now());

  /// What to call the status in the app.
  String get statusLabel => switch (status) {
        'booked' => isUpcoming ? 'Booked' : 'Not attended',
        'completed' => 'Completed',
        'cancelled' => 'Cancelled',
        _ => 'No-show',
      };
}

/// The free slots of the patient's doctor on one day (`SlotsOut`).
class Slots {
  final int doctorId;
  final String doctorName;
  final int slotMinutes;
  final List<DateTime> free;

  const Slots(this.doctorId, this.doctorName, this.slotMinutes, this.free);

  factory Slots.fromJson(Map<String, dynamic> json) => Slots(
        json['doctor_id'] as int,
        json['doctor_name'] as String,
        json['slot_minutes'] as int,
        [for (final s in json['free'] as List) DateTime.parse(s as String)],
      );
}
