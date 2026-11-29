import 'package:flutter/material.dart' show TimeOfDay;

/// Day names in the backend's numbering: 0 = Monday ... 6 = Sunday.
const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// "10:00:00" (the backend's time format) to a TimeOfDay.
TimeOfDay parseTime(String text) {
  final parts = text.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

/// A TimeOfDay as "10:00", also the format the backend accepts.
String formatTime(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// A doctor's hours on one day of the week (`WorkingHours`).
class WorkingHours {
  /// 0 = Monday ... 6 = Sunday.
  final int weekday;
  final TimeOfDay start;
  final TimeOfDay end;

  const WorkingHours(this.weekday, this.start, this.end);

  factory WorkingHours.fromJson(Map<String, dynamic> json) => WorkingHours(
        json['weekday'] as int,
        parseTime(json['start_time'] as String),
        parseTime(json['end_time'] as String),
      );

  Map<String, dynamic> toJson() => {
        'weekday': weekday,
        'start_time': formatTime(start),
        'end_time': formatTime(end),
      };

  String get dayName => weekdayNames[weekday];

  /// "10:00 – 14:00".
  String get timeRange => '${formatTime(start)} – ${formatTime(end)}';
}

/// A period a doctor is away (`LeaveOut`). [reason] and [id] only reach the
/// admin; patients see the dates.
class Leave {
  final int? id;
  final DateTime startDate;
  final DateTime endDate;
  final String? reason;

  const Leave({this.id, required this.startDate, required this.endDate, this.reason});

  factory Leave.fromJson(Map<String, dynamic> json) => Leave(
        id: json['id'] as int?,
        startDate: DateTime.parse(json['start_date'] as String),
        endDate: DateTime.parse(json['end_date'] as String),
        reason: json['reason'] as String?,
      );

  /// True if [day] (a date) falls inside this leave.
  bool covers(DateTime day) =>
      !day.isBefore(startDate) && !day.isAfter(endDate);
}

/// A doctor as patients see them (`DoctorPublic`, Step 8D): no contact
/// details, but the profile, weekly hours and coming leave.
class DoctorProfile {
  final int id;
  final String fullName;
  final String specialization;
  final String licenseNumber;
  final List<WorkingHours> hours;
  final List<Leave> upcomingLeaves;

  const DoctorProfile({
    required this.id,
    required this.fullName,
    required this.specialization,
    required this.licenseNumber,
    required this.hours,
    required this.upcomingLeaves,
  });

  factory DoctorProfile.fromJson(Map<String, dynamic> json) => DoctorProfile(
        id: json['id'] as int,
        fullName: json['full_name'] as String,
        specialization: json['specialization'] as String,
        licenseNumber: json['license_number'] as String,
        hours: [
          for (final h in json['hours'] as List)
            WorkingHours.fromJson(h as Map<String, dynamic>),
        ],
        upcomingLeaves: [
          for (final l in json['upcoming_leaves'] as List)
            Leave.fromJson(l as Map<String, dynamic>),
        ],
      );

  String get displayName => 'Dr. $fullName';

  /// Hours for a Dart weekday (DateTime.monday = 1 ... sunday = 7), or null
  /// on a day off.
  WorkingHours? hoursOn(DateTime day) {
    for (final h in hours) {
      if (h.weekday == day.weekday - 1) return h;
    }
    return null;
  }

  /// A day the doctor works and is not on leave.
  bool worksOn(DateTime day) =>
      hoursOn(day) != null && !upcomingLeaves.any((l) => l.covers(day));

  /// "Mon, Wed, Fri" for a short summary.
  String get workingDaysShort => hours.isEmpty
      ? 'No working days set'
      : hours.map((h) => h.dayName.substring(0, 3)).join(', ');
}

/// A doctor the admin can move an affected appointment to (`DoctorChoice`).
class DoctorChoice {
  final int id;
  final String fullName;
  final String specialization;
  final bool sameSpecialization;

  const DoctorChoice(
      this.id, this.fullName, this.specialization, this.sameSpecialization);

  factory DoctorChoice.fromJson(Map<String, dynamic> json) => DoctorChoice(
        json['id'] as int,
        json['full_name'] as String,
        json['specialization'] as String,
        json['same_specialization'] as bool,
      );
}
