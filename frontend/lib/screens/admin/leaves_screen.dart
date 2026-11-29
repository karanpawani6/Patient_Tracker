import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/doctor.dart';
import '../../models/staff.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';

/// The admin records days a doctor is away (Step 8D). No one can book the
/// doctor on those days; bookings already made on them show up under
/// Appointments, to cancel or move to another doctor. Removing a leave
/// archives it (nothing is deleted, FR-27).
class LeavesScreen extends StatefulWidget {
  final Staff doctor;
  const LeavesScreen({super.key, required this.doctor});

  @override
  State<LeavesScreen> createState() => _LeavesScreenState();
}

class _LeavesScreenState extends State<LeavesScreen> {
  late Future<List<Leave>> _future = _load();

  Future<List<Leave>> _load() =>
      context.read<ApiService>().getLeaves(widget.doctor.id);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  void _show(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _add() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final range = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      helpText: 'Days ${widget.doctor.displayName} is away',
    );
    if (range == null || !mounted) return;
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _ReasonDialog(),
    );
    if (reason == null || !mounted) return; // cancelled
    try {
      await context.read<ApiService>().addLeave(
        widget.doctor.id,
        range.start,
        range.end,
        reason: reason.isEmpty ? null : reason,
      );
      _show('Leave added. Check Appointments for bookings on these days.');
    } on ApiException catch (e) {
      _show(e.message);
    }
    if (mounted) _reload();
  }

  Future<void> _remove(Leave leave) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this leave?'),
        content: Text(
          '${widget.doctor.displayName} can be booked again on '
          '${_range(leave)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await context.read<ApiService>().removeLeave(leave.id!);
      _show('Leave removed');
    } on ApiException catch (e) {
      _show(e.message);
    }
    if (mounted) _reload();
  }

  static String _range(Leave l) => l.startDate == l.endDate
      ? Dates.displayWithWeekday(l.startDate)
      : '${Dates.displayWithWeekday(l.startDate)} to '
            '${Dates.displayWithWeekday(l.endDate)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Leave: ${widget.doctor.displayName}')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.event_busy_outlined),
        label: const Text('Add leave'),
      ),
      body: FutureBuilder<List<Leave>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          final leaves = snapshot.data!;
          if (leaves.isEmpty) {
            return const Center(child: Text('No leave planned.'));
          }
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                children: [
                  for (final l in leaves)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.event_busy_outlined),
                        title: Text(_range(l)),
                        subtitle: l.reason == null ? null : Text(l.reason!),
                        trailing: TextButton(
                          onPressed: () => _remove(l),
                          child: const Text('Remove'),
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
}

/// Asks for an optional reason. Pops the text ('' for none), or null if
/// the admin cancels.
class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog();

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reason (optional)'),
      content: TextField(
        controller: _reason,
        autofocus: true,
        maxLength: 200,
        decoration: const InputDecoration(
          hintText: 'e.g. Sick, conference',
          helperText: 'Only admins see the reason.',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _reason.text.trim()),
          child: const Text('Add leave'),
        ),
      ],
    );
  }
}
