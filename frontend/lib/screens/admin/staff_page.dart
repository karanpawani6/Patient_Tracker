import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/staff.dart';
import '../../services/api_service.dart';
import '../../utils/validators.dart';
import 'leaves_screen.dart';
import 'staff_form_screen.dart';
import 'working_hours_screen.dart';

/// The admin's Staff tab (FR-23, US-19): doctor and receptionist accounts.
/// Add, edit, deactivate or activate, and set a new password.
/// Deactivated accounts stay in the list (greyed), because nothing is
/// deleted (FR-27).
class StaffPage extends StatefulWidget {
  const StaffPage({super.key});

  @override
  State<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends State<StaffPage> {
  String? _role; // null = doctors and receptionists
  final _search = TextEditingController();
  Timer? _debounce;
  late Future<List<Staff>> _future;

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

  Future<List<Staff>> _load() => context
      .read<ApiService>()
      .getStaff(role: _role, query: _search.text.trim());

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  /// Search 300 ms after the admin stops typing, not on every key.
  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _reload);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openForm({Staff? existing}) async {
    final saved = await Navigator.of(context).push<Staff>(MaterialPageRoute(
      builder: (_) => StaffFormScreen(existing: existing),
    ));
    if (saved == null || !mounted) return;
    _showMessage(existing == null
        ? '${saved.roleLabel} account created for ${saved.fullName}'
        : 'Changes saved');
    _reload();
  }

  Future<void> _toggleActive(Staff s) async {
    final deactivate = s.isActive;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(deactivate
            ? 'Deactivate ${s.displayName}?'
            : 'Activate ${s.displayName}?'),
        content: Text(deactivate
            ? [
                '${s.fullName} will be logged out and cannot log in. Nothing '
                    'they entered is deleted, and you can activate the '
                    'account again later.',
                if (s.isDoctor && s.upcomingAppointments > 0)
                  '\n\nThis doctor has ${s.upcomingAppointments} upcoming '
                      'appointment${s.upcomingAppointments == 1 ? '' : 's'}. '
                      'They will appear under Appointments, where you can '
                      'cancel them or move them to another doctor.',
              ].join()
            : '${s.fullName} will be able to log in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(deactivate ? 'Deactivate' : 'Activate'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await context.read<ApiService>().setStaffActive(s.id, !deactivate);
      _showMessage(deactivate
          ? '${s.fullName} is deactivated'
          : '${s.fullName} is active again');
    } on ApiException catch (e) {
      _showMessage(e.message);
    }
    if (mounted) _reload();
  }

  Future<void> _openHours(Staff s) async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => WorkingHoursScreen(doctor: s),
    ));
    if (saved == true && mounted) {
      _showMessage('Working hours saved for ${s.displayName}. Any bookings '
          'outside them appear under Appointments.');
    }
  }

  void _openLeaves(Staff s) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => LeavesScreen(doctor: s),
    ));
  }

  Future<void> _setPassword(Staff s) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _PasswordDialog(staff: s),
    );
    if (saved == true && mounted) {
      _showMessage('New password set for ${s.fullName}. Give it to them in '
          'person.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Add staff'),
      ),
      body: Align(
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
                    labelText: 'Search staff',
                    hintText: 'Name, email or phone',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final (value, label) in const [
                      (null, 'All'),
                      ('doctor', 'Doctors'),
                      ('receptionist', 'Receptionists'),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: _role == value,
                        onSelected: (_) {
                          _role = value;
                          _reload();
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: FutureBuilder<List<Staff>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text(snapshot.error.toString()));
                    }
                    final staff = snapshot.data!;
                    if (staff.isEmpty) {
                      return const Center(child: Text('No staff accounts found.'));
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: staff.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final s = staff[i];
                        final muted = s.isActive ? null : theme.colorScheme.outline;
                        return ListTile(
                          leading: Icon(
                            s.isDoctor
                                ? Icons.medical_services_outlined
                                : Icons.support_agent_outlined,
                            color: muted ?? theme.colorScheme.primary,
                          ),
                          title: Text(s.displayName,
                              style: TextStyle(color: muted)),
                          subtitle: Text([
                            [
                              s.roleLabel,
                              ?s.specialization,
                              if (s.isDoctor)
                                '${s.upcomingAppointments} upcoming',
                              if (!s.isActive) 'DEACTIVATED',
                            ].join(' · '),
                            s.contact,
                          ].join('\n')),
                          isThreeLine: true,
                          onTap: () => _openForm(existing: s),
                          trailing: PopupMenuButton<String>(
                            tooltip: 'Options',
                            onSelected: (choice) => switch (choice) {
                              'edit' => _openForm(existing: s),
                              'hours' => _openHours(s),
                              'leave' => _openLeaves(s),
                              'password' => _setPassword(s),
                              _ => _toggleActive(s),
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                  value: 'edit', child: Text('Edit')),
                              if (s.isDoctor) ...const [
                                PopupMenuItem(
                                    value: 'hours',
                                    child: Text('Working hours')),
                                PopupMenuItem(
                                    value: 'leave', child: Text('Leave')),
                              ],
                              const PopupMenuItem(
                                  value: 'password',
                                  child: Text('Set new password')),
                              PopupMenuItem(
                                value: 'active',
                                child: Text(
                                    s.isActive ? 'Deactivate' : 'Activate'),
                              ),
                            ],
                          ),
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

/// The admin types a new password for a staff member (it also unlocks an
/// account locked after wrong passwords). Pops true when saved.
class _PasswordDialog extends StatefulWidget {
  final Staff staff;
  const _PasswordDialog({required this.staff});

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context
          .read<ApiService>()
          .setStaffPassword(widget.staff.id, _password.text);
      if (!mounted) return;
      Navigator.of(context).pop(true);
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
    return AlertDialog(
      title: Text('New password for ${widget.staff.fullName}'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _password,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'New password',
                helperText: 'At least 8 characters. Also unlocks the account.',
                border: OutlineInputBorder(),
              ),
              validator: Validators.password,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Set password'),
        ),
      ],
    );
  }
}
