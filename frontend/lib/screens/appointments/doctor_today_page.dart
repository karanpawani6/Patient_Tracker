import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/appointment.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';
import '../records/patient_record_view.dart';

/// The doctor's Today tab: appointments of one day in time order (US-18,
/// FR-19). Arrows move to other days. Tapping an appointment opens the
/// patient's record, where the doctor adds the visit; that marks the
/// appointment completed.
class DoctorTodayPage extends StatefulWidget {
  const DoctorTodayPage({super.key});

  @override
  State<DoctorTodayPage> createState() => _DoctorTodayPageState();
}

class _DoctorTodayPageState extends State<DoctorTodayPage> {
  DateTime _day = DateUtils.dateOnly(DateTime.now());
  late Future<List<Appointment>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Appointment>> _load() =>
      context.read<ApiService>().getDoctorDay(_day);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  void _moveDays(int days) {
    _day = _day.add(Duration(days: days));
    _reload();
  }

  Future<void> _openRecord(Appointment a) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text('${a.patientName} · ${a.patientCode}')),
          body: PatientRecordView(patientId: a.patientId),
        ),
      ),
    );
    // The doctor may have added a visit: the status may now be completed.
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isToday = DateUtils.isSameDay(_day, DateTime.now());

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: context.t.previousDay,
                    onPressed: () => _moveDays(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          isToday
                              ? context.t.navToday
                              : Dates.displayWithWeekday(_day),
                          style: theme.textTheme.titleMedium,
                        ),
                        if (isToday)
                          Text(
                            Dates.displayWithWeekday(_day),
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  if (!isToday)
                    TextButton(
                      onPressed: () {
                        _day = DateUtils.dateOnly(DateTime.now());
                        _reload();
                      },
                      child: Text(context.t.navToday),
                    ),
                  IconButton(
                    tooltip: context.t.nextDay,
                    onPressed: () => _moveDays(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<List<Appointment>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text(snapshot.error.toString()));
                  }
                  final list = snapshot.data!;
                  if (list.isEmpty) {
                    return Center(child: Text(context.t.noAppointmentsDay));
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      _reload();
                      await _future;
                    },
                    child: ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final a = list[i];
                        final done = a.status == 'completed';
                        return ListTile(
                          leading: SizedBox(
                            width: 56,
                            child: Text(
                              Dates.time(a.startTime),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: done ? theme.colorScheme.outline : null,
                              ),
                            ),
                          ),
                          title: Text(
                            '${L10n.iso(a.patientName)} · '
                            '${L10n.iso(a.patientCode)}',
                          ),
                          subtitle: Text(
                            [a.statusLabel, ?a.reason].join(' · '),
                          ),
                          trailing: done
                              ? Icon(
                                  Icons.check_circle,
                                  color: theme.colorScheme.primary,
                                )
                              : const Icon(Icons.chevron_right),
                          onTap: () => _openRecord(a),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
