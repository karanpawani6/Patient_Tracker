import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/appointment.dart';
import '../../models/doctor.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';

/// When an appointment is, for the admin's lists: "Mon 30 Nov 2026, 10:30 AM".
String appointmentWhen(Appointment a) =>
    '${Dates.displayWithWeekday(a.startTime)}${L10n.isUrdu ? '،' : ','} '
    '${Dates.time(a.startTime)}';

/// Asks "Cancel this appointment?" and cancels it if the admin agrees.
/// The server frees the time slot and emails the patient. Shows the result
/// in a snackbar; returns true if something may have changed (reload).
/// Used by both tabs, "Today" and "Needs attention".
Future<bool> confirmAndCancel(BuildContext context, Appointment a) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.t.cancelAppointmentTitle),
      content: Text(
        context.t.adminCancelBody(
          L10n.iso(a.patientName),
          L10n.iso(a.patientCode),
          L10n.iso(a.doctorName),
          appointmentWhen(a),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.t.keepIt),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(context.t.cancelAppointment),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;
  final messenger = ScaffoldMessenger.of(context);
  final done = context.t.appointmentCancelled;
  try {
    await context.read<ApiService>().cancelAppointment(a.id);
    messenger.showSnackBar(SnackBar(content: Text(done)));
  } on ApiException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  }
  return true;
}

/// The "Needs attention" tab of the admin's Appointments (Step 8D). Patients book doctors themselves;
/// the admin only steps in when a booked doctor becomes unavailable: on
/// leave that day, deactivated, or no longer working at that time. Each
/// such booking is listed with the reason, and the admin either cancels it
/// or gives it, at the same time, to another doctor who is free then.
class AffectedAppointmentsPage extends StatefulWidget {
  const AffectedAppointmentsPage({super.key});

  @override
  State<AffectedAppointmentsPage> createState() =>
      _AffectedAppointmentsPageState();
}

class _AffectedAppointmentsPageState extends State<AffectedAppointmentsPage> {
  late Future<List<AffectedAppointment>> _future = _load();

  Future<List<AffectedAppointment>> _load() =>
      context.read<ApiService>().getAffectedAppointments();

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  void _show(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _cancel(Appointment a) async {
    if (await confirmAndCancel(context, a) && mounted) _reload();
  }

  Future<void> _move(Appointment a) async {
    final moved = await showDialog<String>(
      context: context,
      builder: (_) => _MoveDialog(appointment: a),
    );
    if (moved == null || !mounted) return;
    _show(context.t.movedTo(L10n.iso(moved)));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<List<AffectedAppointment>>(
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
                OutlinedButton(
                  onPressed: _reload,
                  child: Text(context.t.tryAgain),
                ),
              ],
            ),
          );
        }
        final list = snapshot.data!;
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
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    context.t.needAttention,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.t.needAttentionHelp,
                    style: TextStyle(color: theme.colorScheme.outline),
                  ),
                  const SizedBox(height: 12),
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 48,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 8),
                          Text(context.t.nothingToDo),
                        ],
                      ),
                    ),
                  for (final item in list)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: theme.colorScheme.error,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    L10n.server(item.problem),
                                    style: TextStyle(
                                      color: theme.colorScheme.error,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              appointmentWhen(item.appointment),
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              context.t.patientWithDoctor(
                                L10n.iso(item.appointment.patientName),
                                L10n.iso(item.appointment.patientCode),
                                L10n.iso(item.appointment.doctorName),
                              ),
                            ),
                            if (item.appointment.reason != null)
                              Text(
                                context.t.reasonLine(item.appointment.reason!),
                                style: TextStyle(
                                  color: theme.colorScheme.outline,
                                ),
                              ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: () => _move(item.appointment),
                                  icon: const Icon(Icons.swap_horiz),
                                  label: Text(context.t.moveToAnotherDoctor),
                                ),
                                OutlinedButton(
                                  onPressed: () => _cancel(item.appointment),
                                  child: Text(context.t.cancel),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Lists the doctors free at exactly that time (same specialization
/// first) and moves the appointment to the chosen one. Pops the new
/// doctor's name, or null if nothing was moved.
class _MoveDialog extends StatefulWidget {
  final Appointment appointment;
  const _MoveDialog({required this.appointment});

  @override
  State<_MoveDialog> createState() => _MoveDialogState();
}

class _MoveDialogState extends State<_MoveDialog> {
  late final Future<List<DoctorChoice>> _choices = context
      .read<ApiService>()
      .getAlternativeDoctors(widget.appointment.id);
  DoctorChoice? _chosen;
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    final chosen = _chosen;
    if (chosen == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<ApiService>().moveAppointment(
        widget.appointment.id,
        chosen.id,
      );
      if (!mounted) return;
      Navigator.of(context).pop(chosen.fullName);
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
    final a = widget.appointment;
    return AlertDialog(
      title: Text(context.t.moveToAnotherDoctor),
      content: SizedBox(
        width: 420,
        child: FutureBuilder<List<DoctorChoice>>(
          future: _choices,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) return Text(snapshot.error.toString());
            final choices = snapshot.data!;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t.moveDialogIntro(
                    L10n.iso(a.patientName),
                    Dates.displayWithWeekday(a.startTime),
                    Dates.time(a.startTime),
                  ),
                ),
                const SizedBox(height: 12),
                if (choices.isEmpty)
                  Text(
                    context.t.noOtherDoctorFree,
                    style: TextStyle(color: theme.colorScheme.error),
                  )
                else
                  RadioGroup<int>(
                    groupValue: _chosen?.id,
                    onChanged: (id) {
                      if (_saving) return;
                      setState(() {
                        _chosen = choices.firstWhere((c) => c.id == id);
                      });
                    },
                    child: Column(
                      children: [
                        for (final c in choices)
                          RadioListTile<int>(
                            value: c.id,
                            title: Text(
                              context.t.doctorName(L10n.iso(c.fullName)),
                            ),
                            subtitle: Text(
                              c.sameSpecialization
                                  ? context.t.sameAsBefore(c.specialization)
                                  : c.specialization,
                            ),
                          ),
                      ],
                    ),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(context.t.cancel),
        ),
        FilledButton(
          onPressed: _chosen == null || _saving ? null : _save,
          child: Text(context.t.move),
        ),
      ],
    );
  }
}
