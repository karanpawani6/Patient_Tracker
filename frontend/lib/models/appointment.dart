import '../l10n/l10n.dart';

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
    'booked' =>
      isUpcoming ? L10n.current.statusBooked : L10n.current.statusNotAttended,
    'completed' => L10n.current.statusCompleted,
    'cancelled' => L10n.current.statusCancelled,
    _ => L10n.current.statusNoShow,
  };
}

/// One doctor's free slots on one day (`SlotsOut`).
class Slots {
  final int doctorId;
  final String doctorName;
  final int slotMinutes;

  /// The doctor's hours that day, "10:00:00"; null on a day off.
  final String? startTime;
  final String? endTime;
  final bool onLeave;
  final List<DateTime> free;

  const Slots({
    required this.doctorId,
    required this.doctorName,
    required this.slotMinutes,
    this.startTime,
    this.endTime,
    required this.onLeave,
    required this.free,
  });

  factory Slots.fromJson(Map<String, dynamic> json) => Slots(
    doctorId: json['doctor_id'] as int,
    doctorName: json['doctor_name'] as String,
    slotMinutes: json['slot_minutes'] as int,
    startTime: json['start_time'] as String?,
    endTime: json['end_time'] as String?,
    onLeave: json['on_leave'] as bool,
    free: [for (final s in json['free'] as List) DateTime.parse(s as String)],
  );

  bool get isDayOff => startTime == null;
}

/// An upcoming booking its doctor can no longer keep (Step 8D), with why.
class AffectedAppointment {
  final Appointment appointment;

  /// e.g. "The doctor is on leave that day".
  final String problem;

  const AffectedAppointment(this.appointment, this.problem);

  factory AffectedAppointment.fromJson(Map<String, dynamic> json) =>
      AffectedAppointment(
        Appointment.fromJson(json),
        json['problem'] as String,
      );
}
