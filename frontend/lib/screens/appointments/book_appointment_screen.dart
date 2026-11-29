import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/appointment.dart';
import '../../models/doctor.dart';
import '../../services/api_service.dart';
import '../../services/phone_reminders.dart';
import '../../state/auth_provider.dart';
import '../../utils/dates.dart';
import '../../widgets/auth_form_layout.dart' show MessageBox;

/// Book an appointment with any doctor (US-05, US-13, FR-18, Step 8D).
///
/// The user picks a doctor (or comes here from a doctor's profile with
/// [initialDoctorId]), then a day the doctor works, then one of the free
/// slots the server lists. The server checks the slot again when booking,
/// so if someone else took it a moment earlier the user is told and the
/// list is refreshed. Pops `true` when booked.
class BookAppointmentScreen extends StatefulWidget {
  final int patientId;
  final String patientName;
  final int? initialDoctorId;

  const BookAppointmentScreen({
    super.key,
    required this.patientId,
    required this.patientName,
    this.initialDoctorId,
  });

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  static const _bookAheadDays = 60; // same as BOOK_AHEAD_DAYS in the backend

  late final Future<List<DoctorProfile>> _doctors = context
      .read<ApiService>()
      .getDoctors();
  DoctorProfile? _doctor;
  DateTime? _day;
  Future<Slots>? _slots;
  DateTime? _chosen;
  final _reason = TextEditingController();
  bool _booking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Coming from a doctor's profile: start with that doctor.
    _doctors.then((doctors) {
      final initial = doctors
          .where((d) => d.id == widget.initialDoctorId)
          .firstOrNull;
      if (initial != null && mounted) _chooseDoctor(initial);
    }, onError: (_) {}); // the FutureBuilder shows the error
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  DateTime get _today => DateUtils.dateOnly(DateTime.now());
  DateTime get _lastDay => _today.add(const Duration(days: _bookAheadDays));

  /// The first day from [from] (going [step] days at a time) that the
  /// doctor works, within the booking window; null if there is none.
  DateTime? _workingDayFrom(DoctorProfile doctor, DateTime from, int step) {
    var day = from;
    while (!day.isBefore(_today) && !day.isAfter(_lastDay)) {
      if (doctor.worksOn(day)) return day;
      day = day.add(Duration(days: step));
    }
    return null;
  }

  void _chooseDoctor(DoctorProfile doctor) {
    setState(() {
      _doctor = doctor;
      _chosen = null;
      _error = null;
      _day = _workingDayFrom(doctor, _today, 1);
      _slots = _day == null ? null : _loadSlots();
    });
  }

  Future<Slots> _loadSlots() =>
      context.read<ApiService>().getDoctorSlots(_doctor!.id, _day!);

  void _changeDay(DateTime? day) {
    if (day == null) return;
    setState(() {
      _day = day;
      _chosen = null;
      _slots = _loadSlots();
    });
  }

  Future<void> _pickDay() async {
    final doctor = _doctor!;
    final picked = await showDatePicker(
      context: context,
      initialDate: _day ?? _today,
      firstDate: _today,
      lastDate: _lastDay,
      selectableDayPredicate: doctor.worksOn,
      helpText: context.t.daysDoctorWorks(doctor.displayName),
    );
    _changeDay(picked);
  }

  Future<void> _book() async {
    final chosen = _chosen;
    final doctor = _doctor;
    if (chosen == null || doctor == null) return;
    setState(() {
      _booking = true;
      _error = null;
    });
    try {
      final reason = _reason.text.trim();
      final api = context.read<ApiService>();
      await api.bookAppointment(
        widget.patientId,
        doctor.id,
        chosen,
        reason: reason.isEmpty ? null : reason,
      );
      if (!mounted) return;
      // Step 9F: set the phone reminders for the new appointment now.
      PhoneReminders.refresh(api, context.read<AuthProvider>().user?.role);
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _booking = false;
        // The slot may have just been taken: show the current free slots.
        if (e.statusCode == 409 || e.statusCode == 422) {
          _chosen = null;
          _slots = _loadSlots();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.bookAppointment)),
      body: FutureBuilder<List<DoctorProfile>>(
        future: _doctors,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          final doctors = snapshot.data!;
          if (doctors.isEmpty) {
            return Center(child: Text(t.noDoctorsAvailable));
          }
          final doctor = _doctor;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(widget.patientName, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  if (_error != null) MessageBox(message: _error!),
                  DropdownButtonFormField<int>(
                    initialValue: doctor?.id,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: t.doctor,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final d in doctors)
                        DropdownMenuItem(
                          value: d.id,
                          child: Text(
                            '${d.displayName} · ${L10n.iso(d.specialization)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _booking
                        ? null
                        : (id) => _chooseDoctor(
                            doctors.firstWhere((d) => d.id == id),
                          ),
                  ),
                  const SizedBox(height: 16),
                  if (doctor != null) ..._dayAndSlots(theme, doctor),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _reason,
                    decoration: InputDecoration(
                      labelText: t.reasonOptional,
                      hintText: t.reasonHint,
                      border: const OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 500,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _chosen == null || _booking ? null : _book,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: _booking
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              _chosen == null
                                  ? (doctor == null
                                        ? t.chooseDoctor
                                        : t.chooseTime)
                                  : t.bookAt(
                                      Dates.displayWithWeekday(_chosen!),
                                      Dates.time(_chosen!),
                                    ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _dayAndSlots(ThemeData theme, DoctorProfile doctor) {
    final t = context.t;
    final day = _day;
    if (day == null) {
      return [
        Text(
          t.noWorkingDaysAhead(doctor.displayName, _bookAheadDays),
          style: TextStyle(color: theme.colorScheme.outline),
        ),
      ];
    }
    final previous = _workingDayFrom(
      doctor,
      day.subtract(const Duration(days: 1)),
      -1,
    );
    final next = _workingDayFrom(doctor, day.add(const Duration(days: 1)), 1);
    return [
      // Day: arrows jump to the doctor's previous/next working day.
      Row(
        children: [
          IconButton(
            tooltip: t.previousWorkingDay,
            onPressed: previous == null ? null : () => _changeDay(previous),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _pickDay,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(Dates.displayWithWeekday(day)),
            ),
          ),
          IconButton(
            tooltip: t.nextWorkingDay,
            onPressed: next == null ? null : () => _changeDay(next),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      const SizedBox(height: 16),
      FutureBuilder<Slots>(
        future: _slots,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return MessageBox(message: snapshot.error.toString());
          }
          final slots = snapshot.data!;
          final hours = doctor.hoursOn(day);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hours == null
                    ? t.notWorkingThisDay
                    : t.workingHoursSlots(
                        L10n.iso(hours.timeRange),
                        slots.slotMinutes,
                      ),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              if (slots.onLeave)
                Text(
                  t.onLeaveThisDay(doctor.displayName),
                  style: TextStyle(color: theme.colorScheme.error),
                )
              else if (slots.free.isEmpty)
                Text(
                  t.noFreeTimes,
                  style: TextStyle(color: theme.colorScheme.outline),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in slots.free)
                      ChoiceChip(
                        label: Text(Dates.time(s)),
                        selected: _chosen == s,
                        onSelected: (_) {
                          setState(() {
                            _chosen = s;
                          });
                        },
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    ];
  }
}
