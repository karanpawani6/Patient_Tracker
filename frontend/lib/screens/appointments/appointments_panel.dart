import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/appointment.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';
import 'book_appointment_screen.dart';

/// One patient's appointments: upcoming first, then past ones, with Book
/// and Cancel (FR-18). Used by patients, caregivers and receptionists.
class AppointmentsPanel extends StatefulWidget {
  final int patientId;
  final String patientName;
  const AppointmentsPanel({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<AppointmentsPanel> createState() => _AppointmentsPanelState();
}

class _AppointmentsPanelState extends State<AppointmentsPanel> {
  late Future<List<Appointment>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(AppointmentsPanel old) {
    super.didUpdateWidget(old);
    // A caregiver switched to another patient.
    if (old.patientId != widget.patientId) _reload();
  }

  Future<List<Appointment>> _load() =>
      context.read<ApiService>().getAppointments(widget.patientId);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _book() async {
    final booked = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => BookAppointmentScreen(
        patientId: widget.patientId,
        patientName: widget.patientName,
      ),
    ));
    if (booked == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment booked')),
      );
      _reload();
    }
  }

  Future<void> _cancel(Appointment a) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this appointment?'),
        content: Text('${Dates.displayWithWeekday(a.startTime)} at '
            '${Dates.time(a.startTime)} with Dr. ${a.doctorName}. '
            'The time becomes free for other patients.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel appointment'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ApiService>().cancelAppointment(a.id);
      messenger.showSnackBar(const SnackBar(content: Text('Appointment cancelled')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _book,
        icon: const Icon(Icons.event_available_outlined),
        label: const Text('Book appointment'),
      ),
      body: FutureBuilder<List<Appointment>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(snapshot.error.toString()),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: _reload, child: const Text('Try again')),
                ],
              ),
            );
          }
          final all = snapshot.data!;
          // Upcoming: soonest first. Past: newest first (as the server sends).
          final upcoming = all.where((a) => a.isUpcoming).toList()
            ..sort((a, b) => a.startTime.compareTo(b.startTime));
          final past = all.where((a) => !a.isUpcoming).toList();

          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              await _future;
            },
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    Text('Upcoming', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (upcoming.isEmpty)
                      Text('No upcoming appointments.',
                          style: TextStyle(color: theme.colorScheme.outline)),
                    for (final a in upcoming)
                      _AppointmentCard(a, onCancel: () => _cancel(a)),
                    const SizedBox(height: 24),
                    if (past.isNotEmpty) ...[
                      Text('Past and cancelled', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      for (final a in past) _AppointmentCard(a),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Appointment a;
  final VoidCallback? onCancel;
  const _AppointmentCard(this.a, {this.onCancel});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = switch (a.status) {
      'completed' => colors.primary,
      'cancelled' => colors.outline,
      'booked' when a.isUpcoming => colors.tertiary,
      _ => colors.error,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(Icons.event_outlined, color: color),
        title: Text('${Dates.displayWithWeekday(a.startTime)}, '
            '${Dates.time(a.startTime)}–${Dates.time(a.endTime)}'),
        subtitle: Text([
          'Dr. ${a.doctorName} · ${a.statusLabel}',
          if (a.reason != null) 'Reason: ${a.reason}',
          'Booked by ${a.bookedByName}',
        ].join('\n')),
        isThreeLine: true,
        trailing: onCancel == null
            ? null
            : TextButton(onPressed: onCancel, child: const Text('Cancel')),
      ),
    );
  }
}
