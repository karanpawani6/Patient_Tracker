import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/doctor.dart';
import '../../models/patient.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';
import '../appointments/book_appointment_screen.dart';

/// The patient's Doctors tab (Step 8D): every doctor in the hospital with
/// their profile and weekly schedule. The patient opens one and books with
/// them directly; no admin is involved.
class DoctorsPage extends StatefulWidget {
  const DoctorsPage({super.key});

  @override
  State<DoctorsPage> createState() => _DoctorsPageState();
}

class _DoctorsPageState extends State<DoctorsPage> {
  late Future<List<DoctorProfile>> _future = _load();
  final _search = TextEditingController();

  Future<List<DoctorProfile>> _load() =>
      context.read<ApiService>().getDoctors();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: (_) {
                  setState(() {});
                },
                decoration: InputDecoration(
                  labelText: context.t.findDoctor,
                  hintText: context.t.findDoctorHint,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<DoctorProfile>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text(snapshot.error.toString()));
                  }
                  final q = _search.text.trim().toLowerCase();
                  final doctors = snapshot.data!
                      .where(
                        (d) =>
                            q.isEmpty ||
                            d.fullName.toLowerCase().contains(q) ||
                            d.specialization.toLowerCase().contains(q),
                      )
                      .toList();
                  if (doctors.isEmpty) {
                    return Center(child: Text(context.t.noDoctorsFound));
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      setState(() {
                        _future = _load();
                      });
                      await _future;
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: doctors.length,
                      itemBuilder: (context, i) => _DoctorCard(doctors[i]),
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

class _DoctorCard extends StatelessWidget {
  final DoctorProfile d;
  const _DoctorCard(this.d);

  @override
  Widget build(BuildContext context) {
    final onLeaveToday = d.upcomingLeaves.any(
      (l) => l.covers(DateUtils.dateOnly(DateTime.now())),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(d.fullName.isEmpty ? '?' : d.fullName[0].toUpperCase()),
        ),
        title: Text(d.displayName),
        subtitle: Text(
          [
            L10n.iso(d.specialization),
            d.workingDaysShort,
            if (onLeaveToday) context.t.onLeaveToday,
          ].join('\n'),
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DoctorProfileScreen(doctor: d)),
        ),
      ),
    );
  }
}

/// One doctor's complete profile: specialization, licence, the hours of
/// every day of the week and leave to come, with "Book appointment".
class DoctorProfileScreen extends StatelessWidget {
  final DoctorProfile doctor;
  const DoctorProfileScreen({super.key, required this.doctor});

  Future<void> _book(BuildContext context) async {
    final api = context.read<ApiService>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    // The patient's own profile: appointments belong to it.
    PatientRecord? record;
    try {
      record = await api.getMyRecord();
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (record == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(L10n.current.createProfileFirst)),
      );
      return;
    }
    final booked = await navigator.push<bool>(
      MaterialPageRoute(
        builder: (_) => BookAppointmentScreen(
          patientId: record!.profile.id,
          patientName: record.profile.fullName,
          initialDoctorId: doctor.id,
        ),
      ),
    );
    if (booked == true) {
      messenger.showSnackBar(
        SnackBar(content: Text(L10n.current.appointmentBookedSeeTab)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.t;
    final muted = TextStyle(color: theme.colorScheme.outline);
    return Scaffold(
      appBar: AppBar(title: Text(doctor.displayName)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(doctor.displayName, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(doctor.specialization, style: theme.textTheme.titleMedium),
              Text(t.licenceNo(L10n.iso(doctor.licenseNumber)), style: muted),
              const SizedBox(height: 24),
              Text(t.weeklySchedule, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var day = 0; day < 7; day++)
                      ListTile(
                        dense: true,
                        title: Text(weekdayName(day)),
                        trailing: Text(
                          doctor.hours
                                  .where((h) => h.weekday == day)
                                  .firstOrNull
                                  ?.timeRange ??
                              t.notWorking,
                          style: doctor.hours.any((h) => h.weekday == day)
                              ? null
                              : muted,
                        ),
                      ),
                  ],
                ),
              ),
              if (doctor.upcomingLeaves.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(t.onLeave, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                for (final l in doctor.upcomingLeaves)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.event_busy_outlined,
                          size: 18,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l.startDate == l.endDate
                              ? Dates.displayWithWeekday(l.startDate)
                              : t.dateRange(
                                  Dates.displayWithWeekday(l.startDate),
                                  Dates.displayWithWeekday(l.endDate),
                                ),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: doctor.hours.isEmpty ? null : () => _book(context),
                icon: const Icon(Icons.event_available_outlined),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(t.bookAppointment),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
