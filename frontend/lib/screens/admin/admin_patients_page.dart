import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/admin_patient.dart';
import '../../models/staff.dart';
import '../../services/api_service.dart';
import '../records/patient_record_view.dart';

/// The admin's Patients tab (FR-24, US-20): every patient and their doctor.
/// Patients without a doctor come first, because they cannot book
/// appointments until one is assigned. Tap a patient to assign or change
/// their doctor; the record icon opens the full record.
class AdminPatientsPage extends StatefulWidget {
  const AdminPatientsPage({super.key});

  @override
  State<AdminPatientsPage> createState() => _AdminPatientsPageState();
}

class _AdminPatientsPageState extends State<AdminPatientsPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  bool _onlyUnassigned = false;
  late Future<List<AdminPatient>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<List<AdminPatient>> _load() => context
      .read<ApiService>()
      .getAdminPatients(query: _search.text.trim(), unassigned: _onlyUnassigned);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _reload);
  }

  Future<void> _assign(AdminPatient p) async {
    final messenger = ScaffoldMessenger.of(context);
    final cancelled = await showDialog<int>(
      context: context,
      builder: (_) => _AssignDoctorDialog(patient: p),
    );
    if (cancelled == null || !mounted) return;
    messenger.showSnackBar(SnackBar(
      content: Text(cancelled == 0
          ? 'Doctor assigned to ${p.summary.fullName}'
          : 'Doctor changed. $cancelled upcoming appointment'
              '${cancelled == 1 ? ' was' : 's were'} cancelled.'),
    ));
    _reload();
  }

  void _openRecord(AdminPatient p) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: Text('${p.summary.fullName} · ${p.summary.patientCode}'),
        ),
        body: PatientRecordView(patientId: p.summary.id),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                  labelText: 'Search patients',
                  hintText: 'Patient ID, name or phone number',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FilterChip(
                  label: const Text('Only patients without a doctor'),
                  selected: _onlyUnassigned,
                  onSelected: (value) {
                    _onlyUnassigned = value;
                    _reload();
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<List<AdminPatient>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text(snapshot.error.toString()));
                  }
                  final patients = snapshot.data!;
                  if (patients.isEmpty) {
                    return const Center(child: Text('No patients found.'));
                  }
                  return ListView.separated(
                    itemCount: patients.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final p = patients[i];
                      final s = p.summary;
                      return ListTile(
                        title: Text('${s.fullName} · ${s.patientCode}'),
                        subtitle: Text(p.hasDoctor
                            ? 'Dr. ${p.assignedDoctorName}'
                            : 'No doctor yet: tap to assign'),
                        leading: Icon(
                          p.hasDoctor
                              ? Icons.person_outline
                              : Icons.person_off_outlined,
                          color: p.hasDoctor
                              ? theme.colorScheme.primary
                              : theme.colorScheme.error,
                        ),
                        trailing: IconButton(
                          tooltip: 'Open record',
                          icon: const Icon(Icons.folder_open_outlined),
                          onPressed: () => _openRecord(p),
                        ),
                        onTap: () => _assign(p),
                      );
                    },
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

/// Choose the patient's doctor among the active doctors. When the patient
/// moves away from a doctor, their upcoming appointments with that doctor
/// are cancelled; the dialog says so before saving. Pops the number of
/// cancelled appointments, or null if nothing was saved.
class _AssignDoctorDialog extends StatefulWidget {
  final AdminPatient patient;
  const _AssignDoctorDialog({required this.patient});

  @override
  State<_AssignDoctorDialog> createState() => _AssignDoctorDialogState();
}

class _AssignDoctorDialogState extends State<_AssignDoctorDialog> {
  late final Future<List<Staff>> _doctors =
      context.read<ApiService>().getStaff(role: 'doctor');
  late int? _chosen = widget.patient.assignedDoctorId;
  bool _saving = false;
  String? _error;

  bool get _isChange =>
      widget.patient.hasDoctor && _chosen != widget.patient.assignedDoctorId;

  Future<void> _save() async {
    final doctorId = _chosen;
    if (doctorId == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final cancelled = await context
          .read<ApiService>()
          .assignDoctor(widget.patient.summary.id, doctorId);
      if (!mounted) return;
      Navigator.of(context).pop(cancelled);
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
    final p = widget.patient;
    final upcoming = p.upcomingAppointments;

    return AlertDialog(
      title: Text('Doctor for ${p.summary.fullName}'),
      content: SizedBox(
        width: 420,
        child: FutureBuilder<List<Staff>>(
          future: _doctors,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) return Text(snapshot.error.toString());
            // Only active doctors can be chosen.
            final doctors = snapshot.data!.where((d) => d.isActive).toList();
            if (doctors.isEmpty) {
              return const Text('There are no active doctor accounts. Add '
                  'one in the Staff tab first.');
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.hasDoctor
                    ? 'Current doctor: Dr. ${p.assignedDoctorName}'
                    : 'No doctor assigned yet.'),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue:
                      doctors.any((d) => d.id == _chosen) ? _chosen : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Doctor',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final d in doctors)
                      DropdownMenuItem(
                        value: d.id,
                        child: Text(
                          '${d.displayName} · ${d.specialization ?? ''} '
                          '(${d.patientCount} patients)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (id) {
                          setState(() {
                            _chosen = id;
                          });
                        },
                ),
                if (_isChange) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Dr. ${p.assignedDoctorName} will no longer be able to '
                    'open this record.'
                    '${upcoming > 0 ? ' $upcoming upcoming appointment'
                        '${upcoming == 1 ? '' : 's'} with them will be '
                        'cancelled; the patient books again with the new '
                        'doctor.' : ''}',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!,
                      style: TextStyle(color: theme.colorScheme.error)),
                ],
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ||
                  _chosen == null ||
                  _chosen == p.assignedDoctorId
              ? null
              : _save,
          child: Text(p.hasDoctor ? 'Change doctor' : 'Assign doctor'),
        ),
      ],
    );
  }
}
