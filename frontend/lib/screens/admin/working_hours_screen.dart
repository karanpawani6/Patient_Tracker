import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/doctor.dart';
import '../../models/staff.dart';
import '../../services/api_service.dart';
import '../../widgets/auth_form_layout.dart' show MessageBox;

/// The admin sets a doctor's working days and hours (Step 8D). Patients
/// see these hours and can book the free 30-minute slots inside them.
/// Bookings already made are not changed: any that fall outside the new
/// hours show up under Appointments for the admin to cancel or move.
/// Pops true when saved.
class WorkingHoursScreen extends StatefulWidget {
  final Staff doctor;
  const WorkingHoursScreen({super.key, required this.doctor});

  @override
  State<WorkingHoursScreen> createState() => _WorkingHoursScreenState();
}

class _Day {
  bool works;
  TimeOfDay start;
  TimeOfDay end;
  _Day(this.works, this.start, this.end);
}

class _WorkingHoursScreenState extends State<WorkingHoursScreen> {
  static const _defaultStart = TimeOfDay(hour: 9, minute: 0);
  static const _defaultEnd = TimeOfDay(hour: 17, minute: 0);

  late Future<void> _loading;
  final _days = List.generate(
    7,
    (_) => _Day(false, _defaultStart, _defaultEnd),
  );
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loading = _load();
  }

  Future<void> _load() async {
    final hours = await context.read<ApiService>().getDoctorHours(
      widget.doctor.id,
    );
    for (final h in hours) {
      _days[h.weekday] = _Day(true, h.start, h.end);
    }
  }

  int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  Future<void> _pickTime(int day, bool isStart) async {
    final current = isStart ? _days[day].start : _days[day].end;
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
      helpText: '${weekdayName(day)}: ${isStart ? 'starts at' : 'ends at'}',
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _days[day].start = picked;
      } else {
        _days[day].end = picked;
      }
    });
  }

  Future<void> _save() async {
    for (var day = 0; day < 7; day++) {
      final d = _days[day];
      if (d.works && _minutes(d.end) <= _minutes(d.start)) {
        setState(() {
          _error =
              '${weekdayName(day)}: the end time must be after the '
              'start time.';
        });
        return;
      }
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<ApiService>().setDoctorHours(widget.doctor.id, [
        for (var day = 0; day < 7; day++)
          if (_days[day].works)
            WorkingHours(day, _days[day].start, _days[day].end),
      ]);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Working hours: ${widget.doctor.displayName}'),
      ),
      body: FutureBuilder<void>(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) MessageBox(message: _error!),
                  Text(
                    'Patients can book 30-minute appointments inside these '
                    'hours. Bookings already made are not changed; any '
                    'outside the new hours appear under Appointments.',
                    style: TextStyle(color: theme.colorScheme.outline),
                  ),
                  const SizedBox(height: 12),
                  for (var day = 0; day < 7; day++)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            Switch(
                              value: _days[day].works,
                              onChanged: _saving
                                  ? null
                                  : (v) {
                                      setState(() {
                                        _days[day].works = v;
                                      });
                                    },
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(weekdayName(day))),
                            if (_days[day].works) ...[
                              TextButton(
                                onPressed: () => _pickTime(day, true),
                                child: Text(formatTime(_days[day].start)),
                              ),
                              const Text('–'),
                              TextButton(
                                onPressed: () => _pickTime(day, false),
                                child: Text(formatTime(_days[day].end)),
                              ),
                            ] else
                              Text(
                                'Not working',
                                style: TextStyle(
                                  color: theme.colorScheme.outline,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Save working hours'),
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
}
