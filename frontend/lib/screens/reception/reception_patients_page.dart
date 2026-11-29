import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';
import '../../l10n/l10n.dart';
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
      SnackBar(
        content: Text(context.t.savedChangesFor(L10n.iso(updated.fullName))),
      ),
    );
    _reload();
  }

  void _openAppointments(PatientSummary p) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(context.t.appointmentsFor(L10n.iso(p.fullName))),
          ),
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
        title: Text(justRegistered ? context.t.patientRegistered : p.fullName),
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
                  Text(
                    '${context.t.patientIdField}: ',
                    style: theme.textTheme.titleMedium,
                  ),
                  SelectableText(
                    p.patientCode,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  IconButton(
                    tooltip: context.t.copy,
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: p.patientCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.t.patientIdCopied)),
                      );
                    },
                  ),
                ],
              ),
              if (justRegistered) Text(context.t.giveIdToPatient),
              const Divider(height: 24),
              Text(
                context.t.dobLine(Dates.display(p.dateOfBirth), p.shortInfo),
              ),
              if (p.email != null) Text(context.t.emailLine(L10n.iso(p.email))),
              if (p.address != null) Text(context.t.addressLine(p.address!)),
              Text(
                p.hasAccount ? context.t.usesApp : context.t.walkInPatientNoApp,
              ),
              Text(
                context.t.registeredByOn(
                  L10n.iso(p.registeredByName),
                  Dates.displayDateTime(p.createdAt),
                ),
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
              label: Text(context.t.editDetails),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.t.close),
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
              label: Text(context.t.registerWalkIn),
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
                        ? context.t.findPatientToBook
                        : context.t.searchPatients,
                    hintText: context.t.searchPatientHintPhone,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: context.t.clear,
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
                              ? context.t.noPatientsRegistered
                              : context.t.noPatientFoundWalkIn,
                        ),
                      );
                    }
                    return ListView.separated(
                      // Bottom padding so the button never covers the last item.
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: patients.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: Text(
                              _search.text.trim().isEmpty
                                  ? context.t.recentlyRegistered
                                  : context.t.foundCount(patients.length),
                              style: theme.textTheme.labelLarge,
                            ),
                          );
                        }
                        final p = patients[i - 1];
                        return ListTile(
                          tileColor: tileColor(context),
                          shape: tileShape(context),
                          leading: CircleAvatar(
                            child: Text(p.fullName[0].toUpperCase()),
                          ),
                          title: Text(p.fullName),
                          subtitle: Text(
                            '${L10n.iso(p.patientCode)} · ${p.shortInfo}',
                          ),
                          trailing: p.hasAccount
                              ? null
                              : Chip(label: Text(context.t.walkIn)),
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
