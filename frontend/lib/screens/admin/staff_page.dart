import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';
import '../../l10n/l10n.dart';
import '../../models/staff.dart';
import '../../services/api_service.dart';
import 'leaves_screen.dart';
import 'password_dialog.dart';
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

  Future<List<Staff>> _load() => context.read<ApiService>().getStaff(
    role: _role,
    query: _search.text.trim(),
  );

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
    final saved = await Navigator.of(context).push<Staff>(
      MaterialPageRoute(builder: (_) => StaffFormScreen(existing: existing)),
    );
    if (saved == null || !mounted) return;
    _showMessage(
      existing == null
          ? context.t.staffCreated(saved.roleLabel, L10n.iso(saved.fullName))
          : context.t.changesSaved,
    );
    _reload();
  }

  Future<void> _toggleActive(Staff s) async {
    final deactivate = s.isActive;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          deactivate
              ? context.t.deactivateTitle(s.displayName)
              : context.t.activateTitle(s.displayName),
        ),
        content: Text(
          deactivate
              ? [
                  context.t.deactivateBody(L10n.iso(s.fullName)),
                  if (s.isDoctor && s.upcomingAppointments > 0)
                    context.t.deactivateDoctorAppointments(
                      s.upcomingAppointments,
                    ),
                ].join('\n\n')
              : context.t.activateBody(L10n.iso(s.fullName)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(deactivate ? context.t.deactivate : context.t.activate),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final done = deactivate
        ? context.t.isDeactivated(L10n.iso(s.fullName))
        : context.t.isActiveAgain(L10n.iso(s.fullName));
    try {
      await context.read<ApiService>().setStaffActive(s.id, !deactivate);
      _showMessage(done);
    } on ApiException catch (e) {
      _showMessage(e.message);
    }
    if (mounted) _reload();
  }

  Future<void> _openHours(Staff s) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => WorkingHoursScreen(doctor: s)),
    );
    if (saved == true && mounted) {
      _showMessage(context.t.hoursSaved(s.displayName));
    }
  }

  void _openLeaves(Staff s) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => LeavesScreen(doctor: s)));
  }

  Future<void> _setPassword(Staff s) async {
    final api = context.read<ApiService>();
    final saved = await showPasswordDialog(
      context,
      name: s.fullName,
      save: (password) => api.setStaffPassword(s.id, password),
    );
    if (saved && mounted) {
      _showMessage(context.t.staffPasswordSet(L10n.iso(s.fullName)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt),
        label: Text(context.t.addStaff),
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
                  decoration: InputDecoration(
                    labelText: context.t.searchStaff,
                    hintText: context.t.searchStaffHint,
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
                    for (final (value, label) in [
                      (null, context.t.filterAll),
                      ('doctor', context.t.staffDoctors),
                      ('receptionist', context.t.staffReceptionists),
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
                      return Center(child: Text(context.t.noStaffFound));
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                      itemCount: staff.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final s = staff[i];
                        final muted = s.isActive
                            ? null
                            : theme.colorScheme.outline;
                        return ListTile(
                          tileColor: tileColor(context),
                          shape: tileShape(context),
                          leading: Icon(
                            s.isDoctor
                                ? Icons.medical_services_outlined
                                : Icons.support_agent_outlined,
                            color: muted ?? theme.colorScheme.primary,
                          ),
                          title: Text(
                            s.displayName,
                            style: TextStyle(color: muted),
                          ),
                          subtitle: Text(
                            [
                              [
                                s.roleLabel,
                                ?s.specialization,
                                if (s.isDoctor)
                                  context.t.upcomingCount(
                                    s.upcomingAppointments,
                                  ),
                                if (!s.isActive) context.t.deactivatedTag,
                              ].join(' · '),
                              s.contact,
                            ].join('\n'),
                          ),
                          isThreeLine: true,
                          onTap: () => _openForm(existing: s),
                          trailing: PopupMenuButton<String>(
                            tooltip: context.t.options,
                            onSelected: (choice) => switch (choice) {
                              'edit' => _openForm(existing: s),
                              'hours' => _openHours(s),
                              'leave' => _openLeaves(s),
                              'password' => _setPassword(s),
                              _ => _toggleActive(s),
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text(context.t.edit),
                              ),
                              if (s.isDoctor) ...[
                                PopupMenuItem(
                                  value: 'hours',
                                  child: Text(context.t.workingHours),
                                ),
                                PopupMenuItem(
                                  value: 'leave',
                                  child: Text(context.t.leave),
                                ),
                              ],
                              PopupMenuItem(
                                value: 'password',
                                child: Text(context.t.setNewPassword),
                              ),
                              PopupMenuItem(
                                value: 'active',
                                child: Text(
                                  s.isActive
                                      ? context.t.deactivate
                                      : context.t.activate,
                                ),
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
