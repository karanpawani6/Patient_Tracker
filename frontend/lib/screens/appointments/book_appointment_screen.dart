import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/appointment.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';
import '../../widgets/auth_form_layout.dart' show MessageBox;

/// Book an appointment with the patient's doctor (US-05, US-13, FR-18).
/// The user picks a day, then one of the free slots the server lists. The
/// server checks the slot again when booking, so if someone else took it a
/// moment earlier the user is told and the list is refreshed.
/// Pops `true` when booked.
class BookAppointmentScreen extends StatefulWidget {
  final int patientId;
  final String patientName;
  const BookAppointmentScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  static const _bookAheadDays = 60; // same as BOOK_AHEAD_DAYS in the backend

  late DateTime _day;
  late Future<Slots> _slots;
  DateTime? _chosen;
  final _reason = TextEditingController();
  bool _booking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _day = _nextWorkingDay(DateUtils.dateOnly(DateTime.now()));
    _slots = _loadSlots();
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  /// The clinic is closed on Sundays (WORK_DAYS in the backend).
  static bool _isWorkingDay(DateTime d) => d.weekday != DateTime.sunday;

  static DateTime _nextWorkingDay(DateTime d) {
    var day = d;
    while (!_isWorkingDay(day)) {
      day = day.add(const Duration(days: 1));
    }
    return day;
  }

  Future<Slots> _loadSlots() =>
      context.read<ApiService>().getSlots(widget.patientId, _day);

  void _changeDay(DateTime day) {
    setState(() {
      _day = day;
      _chosen = null;
      _slots = _loadSlots();
    });
  }

  Future<void> _pickDay() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: today,
      lastDate: today.add(const Duration(days: _bookAheadDays)),
      selectableDayPredicate: _isWorkingDay,
      helpText: 'Choose a day (closed on Sundays)',
    );
    if (picked != null) _changeDay(picked);
  }

  Future<void> _book() async {
    final chosen = _chosen;
    if (chosen == null) return;
    setState(() {
      _booking = true;
      _error = null;
    });
    try {
      final reason = _reason.text.trim();
      await context.read<ApiService>().bookAppointment(
            widget.patientId,
            chosen,
            reason: reason.isEmpty ? null : reason,
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _booking = false;
        // The slot may have just been taken: show the current free slots.
        if (e.statusCode == 409) {
          _chosen = null;
          _slots = _loadSlots();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Book appointment')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(widget.patientName, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              if (_error != null) MessageBox(message: _error!),

              // Day: arrows for the next/previous working day, or a calendar.
              Row(
                children: [
                  IconButton(
                    tooltip: 'Previous day',
                    onPressed: _day.isAfter(DateUtils.dateOnly(DateTime.now()))
                        ? () {
                            var d = _day.subtract(const Duration(days: 1));
                            while (!_isWorkingDay(d)) {
                              d = d.subtract(const Duration(days: 1));
                            }
                            if (!d.isBefore(DateUtils.dateOnly(DateTime.now()))) {
                              _changeDay(d);
                            }
                          }
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDay,
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(Dates.displayWithWeekday(_day)),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next day',
                    onPressed: () => _changeDay(
                        _nextWorkingDay(_day.add(const Duration(days: 1)))),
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
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dr. ${slots.doctorName} · '
                          '${slots.slotMinutes} minutes',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      if (slots.free.isEmpty)
                        Text(
                          'No free times on this day. Try another day.',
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
                                onSelected: (_) => setState(() => _chosen = s),
                              ),
                          ],
                        ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),
              TextField(
                controller: _reason,
                decoration: const InputDecoration(
                  labelText: 'Reason (optional)',
                  hintText: 'e.g. Follow-up, fever for 3 days',
                  border: OutlineInputBorder(),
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
                      : Text(_chosen == null
                          ? 'Choose a time'
                          : 'Book ${Dates.displayWithWeekday(_chosen!)}, '
                              '${Dates.time(_chosen!)}'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
