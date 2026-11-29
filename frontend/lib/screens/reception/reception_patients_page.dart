import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/patient_summary.dart';
import '../../services/api_service.dart';
import '../../state/auth_provider.dart';
import '../../utils/dates.dart';
import '../appointments/appointments_panel.dart';
import '../records/profile_form_screen.dart';

/// The receptionist's patient list (US-12, FR-09, FR-10): find patients by
/// ID, name or phone, and register walk-ins who do not use the app.
/// Only who the patient is is shown, never medical data (NFR-03).
///
/// [forAppointments] true: the receptionist's Appointments tab (US-13).
/// Tapping a patient opens their appointments instead of their details.
class ReceptionPatientsPage extends StatefulWidget {
  final bool forAppointments;
  const ReceptionPatientsPage({super.key, this.forAppointments = false});

  @override
  State<ReceptionPatientsPage> createState() => _ReceptionPatientsPageState();
}

class _ReceptionPatientsPageState extends State<ReceptionPatientsPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  late Future<List<PatientSummary>> _future;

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

  Future<List<PatientSummary>> _load() =>
      context.read<ApiService>().searchPatients(_search.text.trim());

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  /// Search shortly after the user stops typing, not on every key press,
  /// so typing "Nasreen" sends one request instead of seven.
  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  Future<void> _registerWalkIn() async {
    final created = await Navigator.of(context).push<PatientSummary>(
      MaterialPageRoute(builder: (_) => const ProfileFormScreen(walkIn: true)),
    );
    if (created == null || !mounted) return;
    _search.clear();
    _reload();
    await _showPatient(created, justRegistered: true);
  }

  /// A receptionist may correct a walk-in they registered (the backend
  /// checks this too; the button is only hidden here for clarity).
  bool _canEdit(PatientSummary p) =>
      !p.hasAccount && p.registeredBy == context.read<AuthProvider>().user?.id;

  Future<void> _editWalkIn(PatientSummary p) async {
    final updated = await Navigator.of(context).push<PatientSummary>(
      MaterialPageRoute(builder: (_) => ProfileFormScreen(walkInPatient: p)),
    );
    if (updated == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved changes for ${updated.fullName}')),
    );
    _reload();
  }

  void _openAppointments(PatientSummary p) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text('Appointments: ${p.fullName}')),
          body: AppointmentsPanel(patientId: p.id, patientName: p.fullName),
        ),
      ),
    );
  }

  /// Details of one patient. After registering, this is where the
  /// receptionist reads out or writes down the new Patient ID (FR-09).
  Future<void> _showPatient(PatientSummary p, {bool justRegistered = false}) {
    final theme = Theme.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: justRegistered
            ? Icon(Icons.check_circle_outline, color: theme.colorScheme.primary)
            : null,
        title: Text(justRegistered ? 'Patient registered' : p.fullName),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (justRegistered)
                Text(p.fullName, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('Patient ID: ', style: theme.textTheme.titleMedium),
                  SelectableText(
                    p.patientCode,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy',
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: p.patientCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Patient ID copied')),
                      );
                    },
                  ),
                ],
              ),
              if (justRegistered)
                const Text('Give this ID to the patient for future visits.'),
              const Divider(height: 24),
              Text(
                'Date of birth: ${Dates.display(p.dateOfBirth)} '
                '(${p.shortInfo})',
              ),
              if (p.email != null) Text('Email: ${p.email}'),
              if (p.address != null) Text('Address: ${p.address}'),
              Text(
                p.hasAccount
                    ? 'Uses the app'
                    : 'Walk-in patient (no app account)',
              ),
              Text(
                'Registered by ${p.registeredByName} on '
                '${Dates.displayDateTime(p.createdAt)}',
              ),
            ],
          ),
        ),
        actions: [
          if (_canEdit(p))
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _editWalkIn(p);
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit details'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      floatingActionButton: widget.forAppointments
          ? null
          : FloatingActionButton.extended(
              onPressed: _registerWalkIn,
              icon: const Icon(Icons.person_add_alt),
              label: const Text('Register walk-in'),
            ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _search,
                  onChanged: _onSearchChanged,
                  onSubmitted: (_) => _reload(),
                  decoration: InputDecoration(
                    labelText: widget.forAppointments
                        ? 'Find the patient to book for'
                        : 'Search patients',
                    hintText: 'Patient ID, name or phone number',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _search.clear();
                        _reload();
                      },
                    ),
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder<List<PatientSummary>>(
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
                      return Center(
                        child: Text(
                          _search.text.trim().isEmpty
                              ? 'No patients registered yet.'
                              : 'No patient found. Check the spelling, or '
                                    'register them as a walk-in.',
                        ),
                      );
                    }
                    return ListView.separated(
                      // Bottom padding so the button never covers the last item.
                      padding: const EdgeInsets.only(bottom: 96),
                      itemCount: patients.length + 1,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: Text(
                              _search.text.trim().isEmpty
                                  ? 'Recently registered'
                                  : '${patients.length} found',
                              style: theme.textTheme.labelLarge,
                            ),
                          );
                        }
                        final p = patients[i - 1];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text(p.fullName[0].toUpperCase()),
                          ),
                          title: Text(p.fullName),
                          subtitle: Text('${p.patientCode} · ${p.shortInfo}'),
                          trailing: p.hasAccount
                              ? null
                              : const Chip(label: Text('Walk-in')),
                          onTap: () => widget.forAppointments
                              ? _openAppointments(p)
                              : _showPatient(p),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
