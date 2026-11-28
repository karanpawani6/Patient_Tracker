import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/caregiver_link.dart';
import '../../models/patient.dart';
import '../../services/api_service.dart';
import 'appointments_panel.dart';

/// The patient's Appointments tab: their own appointments (US-05).
class MyAppointmentsPage extends StatefulWidget {
  const MyAppointmentsPage({super.key});

  @override
  State<MyAppointmentsPage> createState() => _MyAppointmentsPageState();
}

class _MyAppointmentsPageState extends State<MyAppointmentsPage> {
  late final Future<PatientRecord?> _record =
      context.read<ApiService>().getMyRecord();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PatientRecord?>(
      future: _record,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        }
        final profile = snapshot.data?.profile;
        if (profile == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Create your profile on the Records page first, then you can '
                'book appointments.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return AppointmentsPanel(
          patientId: profile.id,
          patientName: profile.fullName,
        );
      },
    );
  }
}

/// The caregiver's Appointments tab: appointments of the patients they
/// care for (approved links only), one patient at a time.
class CaregiverAppointmentsPage extends StatefulWidget {
  const CaregiverAppointmentsPage({super.key});

  @override
  State<CaregiverAppointmentsPage> createState() =>
      _CaregiverAppointmentsPageState();
}

class _CaregiverAppointmentsPageState extends State<CaregiverAppointmentsPage> {
  late final Future<List<CaregiverLink>> _links =
      context.read<ApiService>().getCaregiverLinks();
  CaregiverLink? _selected;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CaregiverLink>>(
      future: _links,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        }
        final approved = snapshot.data!.where((l) => l.isApproved).toList();
        if (approved.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Once a patient approves your link request (Patients tab), '
                'you can book their appointments here.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        final selected = _selected ?? approved.first;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 688),
                child: DropdownButtonFormField<int>(
                  initialValue: selected.id,
                  decoration: const InputDecoration(
                    labelText: 'Patient',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final l in approved)
                      DropdownMenuItem(
                        value: l.id,
                        child: Text('${l.patientName} (${l.patientCode})'),
                      ),
                  ],
                  onChanged: (id) => setState(() {
                    _selected = approved.firstWhere((l) => l.id == id);
                  }),
                ),
              ),
            ),
            Expanded(
              child: AppointmentsPanel(
                patientId: selected.patientId,
                patientName: selected.patientName ?? selected.patientCode,
              ),
            ),
          ],
        );
      },
    );
  }
}
