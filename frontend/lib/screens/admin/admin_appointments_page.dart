import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/appointment.dart';
import '../../services/api_service.dart';
import '../appointments/appointments_panel.dart' show StatusChip;
import 'affected_appointments_page.dart';

/// The admin's Appointments destination, in two tabs:
/// - Today: every appointment of today (GET /admin/appointments/today).
/// - Needs attention: bookings whose doctor is on leave, deactivated or no
///   longer works then (GET /admin/appointments/affected, Step 8D).
/// In both, the admin can cancel a booked appointment that is still to
/// come, after confirming (see confirmAndCancel).
class AdminAppointmentsPage extends StatelessWidget {
  const AdminAppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.today_outlined),
                text: context.t.tabToday,
              ),
              Tab(
                icon: const Icon(Icons.warning_amber_rounded),
                text: context.t.tabNeedsAttention,
              ),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [TodayAppointmentsTab(), AffectedAppointmentsPage()],
            ),
          ),
        ],
      ),
    );
  }
}

/// All of today's appointments, in time order, any status.
class TodayAppointmentsTab extends StatefulWidget {
  const TodayAppointmentsTab({super.key});

  @override
  State<TodayAppointmentsTab> createState() => _TodayAppointmentsTabState();
}

class _TodayAppointmentsTabState extends State<TodayAppointmentsTab> {
  late Future<List<Appointment>> _future = _load();

  Future<List<Appointment>> _load() =>
      context.read<ApiService>().getTodaysAppointments();

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _cancel(Appointment a) async {
    if (await confirmAndCancel(context, a) && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<List<Appointment>>(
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
                    context.t.todaysAppointments,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.t.todaysAppointmentsHelp,
                    style: TextStyle(color: theme.colorScheme.outline),
                  ),
                  const SizedBox(height: 12),
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          Icon(
                            Icons.event_available_outlined,
                            size: 48,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 8),
                          Text(context.t.noAppointmentsToday),
                        ],
                      ),
                    ),
                  for (final a in list)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    appointmentWhen(a),
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                StatusChip(appointment: a),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.t.patientWithDoctor(
                                L10n.iso(a.patientName),
                                L10n.iso(a.patientCode),
                                L10n.iso(a.doctorName),
                              ),
                            ),
                            if (a.reason != null)
                              Text(
                                context.t.reasonLine(a.reason!),
                                style: TextStyle(
                                  color: theme.colorScheme.outline,
                                ),
                              ),
                            if (a.isUpcoming) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: OutlinedButton(
                                  onPressed: () => _cancel(a),
                                  child: Text(context.t.cancelAppointment),
                                ),
                              ),
                            ],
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
