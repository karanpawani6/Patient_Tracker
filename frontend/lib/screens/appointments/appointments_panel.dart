import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/appointment.dart';
import '../../services/api_service.dart';
import '../../services/phone_reminders.dart';
import '../../state/auth_provider.dart';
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
    final booked = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BookAppointmentScreen(
          patientId: widget.patientId,
          patientName: widget.patientName,
        ),
      ),
    );
    if (booked == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.t.appointmentBooked)));
      _reload();
    }
  }

  Future<void> _cancel(Appointment a) async {
    final t = context.t;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.cancelAppointmentTitle),
        content: Text(
          t.cancelAppointmentBody(
            Dates.displayWithWeekday(a.startTime),
            Dates.time(a.startTime),
            L10n.iso(a.doctorName),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.keepIt),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.cancelAppointment),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final api = context.read<ApiService>();
      await api.cancelAppointment(a.id);
      messenger.showSnackBar(SnackBar(content: Text(t.appointmentCancelled)));
      // Step 9F: remove the phone reminders of the cancelled appointment.
      if (mounted) {
        PhoneReminders.refresh(api, context.read<AuthProvider>().user?.role);
      }
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.t;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _book,
        icon: const Icon(Icons.event_available_outlined),
        label: Text(t.bookAppointment),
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
                  OutlinedButton(onPressed: _reload, child: Text(t.tryAgain)),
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
                    Text(t.upcoming, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (upcoming.isEmpty)
                      Text(
                        t.noUpcoming,
                        style: TextStyle(color: theme.colorScheme.outline),
                      ),
                    for (final a in upcoming)
                      _AppointmentCard(a, onCancel: () => _cancel(a)),
                    const SizedBox(height: 24),
                    if (past.isNotEmpty) ...[
                      Text(
                        t.pastAndCancelled,
                        style: theme.textTheme.titleMedium,
                      ),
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

/// One appointment: a small date tile, the time and doctor, a coloured
/// status chip, and the reason and who booked it in smaller text.
class _AppointmentCard extends StatelessWidget {
  final Appointment a;
  final VoidCallback? onCancel;
  const _AppointmentCard(this.a, {this.onCancel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final t = context.t;
    final start = a.startTime.toLocal();
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DateTile(date: start, faded: !a.isUpcoming),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${Dates.shortWeekdayName(start.weekday)} · '
                    '${Dates.time(a.startTime)}–${Dates.time(a.endTime)}',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.doctorName(L10n.iso(a.doctorName)),
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (a.reason != null) ...[
                    const SizedBox(height: 2),
                    Text(t.reasonLine(L10n.iso(a.reason)), style: muted),
                  ],
                  const SizedBox(height: 2),
                  Text(t.bookedBy(L10n.iso(a.bookedByName)), style: muted),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusChip(appointment: a),
                if (onCancel != null)
                  TextButton(onPressed: onCancel, child: Text(t.cancelShort)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "30" over "NOV" in a small rounded square.
class _DateTile extends StatelessWidget {
  final DateTime date;
  final bool faded;
  const _DateTile({required this.date, this.faded = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fg = faded ? colors.onSurfaceVariant : colors.primary;
    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: faded
            ? colors.surfaceContainerHigh
            : colors.primaryContainer.withAlpha(150),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '${date.day}',
            style: theme.textTheme.titleLarge?.copyWith(color: fg, height: 1.1),
          ),
          Text(
            Dates.shortMonth(date),
            style: theme.textTheme.labelSmall?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

/// The appointment's status as a small coloured label: booked in green,
/// completed in teal-grey, cancelled in grey, missed in red.
class StatusChip extends StatelessWidget {
  final Appointment appointment;
  const StatusChip({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final a = appointment;
    final (bg, fg) = switch (a.status) {
      'booked' when a.isUpcoming => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      'completed' => (colors.secondaryContainer, colors.onSecondaryContainer),
      'cancelled' => (colors.surfaceContainerHighest, colors.onSurfaceVariant),
      _ => (colors.errorContainer, colors.onErrorContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        a.statusLabel,
        style: theme.textTheme.labelMedium?.copyWith(color: fg),
      ),
    );
  }
}
