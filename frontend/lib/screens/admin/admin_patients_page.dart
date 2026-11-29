import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/admin_accounts.dart';
import '../../services/api_service.dart';
import '../records/patient_record_view.dart';
import 'password_dialog.dart';

/// The admin's Patients tab (Step 8E).
///
/// - Patients: find any patient, open the record, archive a whole record
///   (FR-27: nothing is deleted) or restore it, and set a new password.
/// - Caregivers: find a caregiver account and set a new password.
///
/// A new password is for people who cannot use "Forgot password", e.g. a
/// phone-only account. The admin checks who the person is first.
class AdminPatientsPage extends StatefulWidget {
  const AdminPatientsPage({super.key});

  @override
  State<AdminPatientsPage> createState() => _AdminPatientsPageState();
}

enum _View { patients, archived, caregivers }

class _AdminPatientsPageState extends State<AdminPatientsPage> {
  _View _view = _View.patients;
  final _search = TextEditingController();
  Timer? _debounce;
  late Future<List<Object>> _future;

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

  Future<List<Object>> _load() {
    final api = context.read<ApiService>();
    final q = _search.text.trim();
    return switch (_view) {
      _View.patients => api.getAdminPatients(query: q),
      _View.archived => api.getAdminPatients(query: q, archived: true),
      _View.caregivers => api.getCaregiverAccounts(query: q),
    };
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _reload);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _openRecord(AdminPatient p) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text('${p.fullName} · ${p.summary.patientCode}'),
          ),
          body: PatientRecordView(patientId: p.id),
        ),
      ),
    );
  }

  Future<void> _setPassword(int userId, String name) async {
    final api = context.read<ApiService>();
    final saved = await showPasswordDialog(
      context,
      name: name,
      save: (password) => api.setAccountPassword(userId, password),
    );
    if (saved && mounted) {
      _showMessage(
        'New password set for $name. Give it to them only after '
        'checking who they are.',
      );
    }
  }

  Future<void> _archive(AdminPatient p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Archive ${p.fullName}\'s record?'),
        content: Text(
          [
            'Nothing is deleted. The record is hidden from everyone except '
                'admins and can no longer be changed.',
            if (p.hasAccount) 'The patient will not be able to log in.',
            if (p.upcomingAppointments > 0)
              'Their ${p.upcomingAppointments} upcoming '
                  'appointment${p.upcomingAppointments == 1 ? '' : 's'} will '
                  'be cancelled.',
            'You can restore the record later.',
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final cancelled = await context.read<ApiService>().archivePatient(p.id);
      if (!mounted) return;
      _showMessage(
        '${p.fullName}\'s record was archived'
        '${cancelled > 0 ? ' and $cancelled appointment${cancelled == 1 ? ' was' : 's were'} cancelled' : ''}.',
      );
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    }
    if (mounted) _reload();
  }

  Future<void> _restore(AdminPatient p) async {
    try {
      await context.read<ApiService>().restorePatient(p.id);
      if (!mounted) return;
      _showMessage(
        '${p.fullName}\'s record was restored'
        '${p.hasAccount ? ' and they can log in again' : ''}. Cancelled '
        'appointments stay cancelled.',
      );
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    }
    if (mounted) _reload();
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
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  labelText: _view == _View.caregivers
                      ? 'Search caregivers'
                      : 'Search patients',
                  hintText: _view == _View.caregivers
                      ? 'Name, email or phone'
                      : 'Patient ID, name, phone or email',
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final (value, label) in const [
                    (_View.patients, 'Patients'),
                    (_View.archived, 'Archived'),
                    (_View.caregivers, 'Caregivers'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _view == value,
                      onSelected: (_) {
                        _view = value;
                        _reload();
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<List<Object>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text(snapshot.error.toString()));
                  }
                  final items = snapshot.data!;
                  if (items.isEmpty) {
                    return Center(
                      child: Text(switch (_view) {
                        _View.patients => 'No patients found.',
                        _View.archived => 'No archived records.',
                        _View.caregivers => 'No caregiver accounts found.',
                      }),
                    );
                  }
                  return ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) => switch (items[i]) {
                      final AdminPatient p => _patientTile(p),
                      final CaregiverAccount c => _caregiverTile(c),
                      _ => const SizedBox.shrink(),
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

  Widget _patientTile(AdminPatient p) {
    final theme = Theme.of(context);
    final muted = p.isArchived ? theme.colorScheme.outline : null;
    return ListTile(
      leading: CircleAvatar(child: Text(p.fullName[0].toUpperCase())),
      title: Text(p.fullName, style: TextStyle(color: muted)),
      subtitle: Text(
        [
          '${p.summary.patientCode} · ${p.summary.shortInfo}',
          [
            if (!p.hasAccount) 'Walk-in, no app account',
            if (p.upcomingAppointments > 0)
              '${p.upcomingAppointments} upcoming',
            if (p.isArchived) 'ARCHIVED',
          ].join(' · '),
        ].where((line) => line.isNotEmpty).join('\n'),
      ),
      onTap: () => _openRecord(p),
      trailing: PopupMenuButton<String>(
        tooltip: 'Options',
        onSelected: (choice) => switch (choice) {
          'open' => _openRecord(p),
          'password' => _setPassword(p.userId!, p.fullName),
          'archive' => _archive(p),
          _ => _restore(p),
        },
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'open', child: Text('Open record')),
          if (p.hasAccount && !p.isArchived)
            const PopupMenuItem(
              value: 'password',
              child: Text('Set new password'),
            ),
          PopupMenuItem(
            value: p.isArchived ? 'restore' : 'archive',
            child: Text(p.isArchived ? 'Restore record' : 'Archive record'),
          ),
        ],
      ),
    );
  }

  Widget _caregiverTile(CaregiverAccount c) {
    final theme = Theme.of(context);
    final muted = c.isActive ? null : theme.colorScheme.outline;
    return ListTile(
      leading: Icon(
        Icons.family_restroom_outlined,
        color: muted ?? theme.colorScheme.primary,
      ),
      title: Text(c.fullName, style: TextStyle(color: muted)),
      subtitle: Text(
        [
          [
            'Caregiver of ${c.approvedPatients} '
                'patient${c.approvedPatients == 1 ? '' : 's'}',
            if (!c.isActive) 'DEACTIVATED',
          ].join(' · '),
          c.contact,
        ].join('\n'),
      ),
      isThreeLine: true,
      trailing: PopupMenuButton<String>(
        tooltip: 'Options',
        onSelected: (_) => _setPassword(c.id, c.fullName),
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'password', child: Text('Set new password')),
        ],
      ),
    );
  }
}
