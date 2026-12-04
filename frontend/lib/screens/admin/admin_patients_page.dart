import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';
import '../../l10n/l10n.dart';
import '../../models/admin_accounts.dart';
import '../../models/caregiver_link.dart';
import '../../services/api_service.dart';
import '../../utils/validators.dart';
import '../records/patient_record_view.dart';
import 'password_dialog.dart';
import '../account/change_login_dialogs.dart';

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
            title: Text(
              '${L10n.iso(p.fullName)} · ${L10n.iso(p.summary.patientCode)}',
            ),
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
      _showMessage(context.t.adminPasswordSet(L10n.iso(name)));
    }
  }

  /// The caregiver's patients, each with "Remove access". Reloads the
  /// list afterwards, because the patient count may have changed.
  Future<void> _caregiverAccess(CaregiverAccount c) async {
    await showDialog<void>(
      context: context,
      builder: (_) => CaregiverAccessDialog(caregiver: c),
    );
    if (mounted) _reload();
  }

  /// The admin corrects a caregiver's name and phone.
  Future<void> _editCaregiver(CaregiverAccount c) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => CaregiverEditDialog(caregiver: c),
    );
    if (saved == true && mounted) _reload();
  }

  /// Like staff: login off (nothing deleted) or on again, after confirming.
  Future<void> _setCaregiverActive(CaregiverAccount c) async {
    final deactivate = c.isActive;
    final name = L10n.iso(c.fullName);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          deactivate
              ? context.t.deactivateTitle(name)
              : context.t.activateTitle(name),
        ),
        content: Text(
          deactivate
              ? '${context.t.deactivateBody(name)}\n\n'
                    '${context.t.caregiverDeactivateNote}'
              : context.t.activateBody(name),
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
        ? context.t.isDeactivated(name)
        : context.t.isActiveAgain(name);
    try {
      await context.read<ApiService>().setCaregiverActive(c.id, !deactivate);
      _showMessage(done);
    } on ApiException catch (e) {
      _showMessage(e.message);
    }
    if (mounted) _reload();
  }

  /// A new login email for someone who lost the old address (no code).
  Future<void> _setEmail(int userId, String name, String? current) async {
    final saved = await showAdminEmailDialog(
      context,
      userId: userId,
      name: name,
      current: current,
    );
    if (saved && mounted) {
      _showMessage(context.t.adminEmailSet(L10n.iso(name)));
      _reload();
    }
  }

  Future<void> _archive(AdminPatient p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.t.archiveRecordTitle(L10n.iso(p.fullName))),
        content: Text(
          [
            context.t.archiveNothingDeleted,
            if (p.hasAccount) context.t.archiveNoLogin,
            if (p.upcomingAppointments > 0)
              context.t.archiveCancelsAppointments(p.upcomingAppointments),
            context.t.archiveCanRestore,
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.t.archive),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final cancelled = await context.read<ApiService>().archivePatient(p.id);
      if (!mounted) return;
      final name = L10n.iso(p.fullName);
      _showMessage(
        cancelled > 0
            ? context.t.recordArchivedCancelled(name, cancelled)
            : context.t.recordArchived(name),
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
      final name = L10n.iso(p.fullName);
      _showMessage(
        p.hasAccount
            ? context.t.recordRestoredLogin(name)
            : context.t.recordRestored(name),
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
                      ? context.t.searchCaregivers
                      : context.t.searchPatients,
                  hintText: _view == _View.caregivers
                      ? context.t.searchStaffHint
                      : context.t.searchPatientsHintAdmin,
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
                    (_View.patients, context.t.navPatients),
                    (_View.archived, context.t.viewArchived),
                    (_View.caregivers, context.t.navCaregivers),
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
                        _View.patients => context.t.noPatientsFound,
                        _View.archived => context.t.noArchivedRecords,
                        _View.caregivers => context.t.noCaregiverAccounts,
                      }),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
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
      tileColor: tileColor(context),
      shape: tileShape(context),
      leading: CircleAvatar(child: Text(p.fullName[0].toUpperCase())),
      title: Text(p.fullName, style: TextStyle(color: muted)),
      subtitle: Text(
        [
          '${L10n.iso(p.summary.patientCode)} · ${p.summary.shortInfo}',
          [
            if (!p.hasAccount) context.t.walkInNoApp,
            if (p.upcomingAppointments > 0)
              context.t.upcomingCount(p.upcomingAppointments),
            if (p.isArchived) context.t.archivedTag,
          ].join(' · '),
        ].where((line) => line.isNotEmpty).join('\n'),
      ),
      onTap: () => _openRecord(p),
      trailing: PopupMenuButton<String>(
        tooltip: context.t.options,
        onSelected: (choice) => switch (choice) {
          'open' => _openRecord(p),
          'password' => _setPassword(p.userId!, p.fullName),
          'email' => _setEmail(p.userId!, p.fullName, p.summary.email),
          'archive' => _archive(p),
          _ => _restore(p),
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'open', child: Text(context.t.openRecord)),
          if (p.hasAccount && !p.isArchived)
            PopupMenuItem(
              value: 'password',
              child: Text(context.t.setNewPassword),
            ),
          if (p.hasAccount && !p.isArchived)
            PopupMenuItem(
              value: 'email',
              child: Text(context.t.changeLoginEmail),
            ),
          PopupMenuItem(
            value: p.isArchived ? 'restore' : 'archive',
            child: Text(
              p.isArchived ? context.t.restoreRecord : context.t.archiveRecord,
            ),
          ),
        ],
      ),
    );
  }

  Widget _caregiverTile(CaregiverAccount c) {
    final theme = Theme.of(context);
    final muted = c.isActive ? null : theme.colorScheme.outline;
    return ListTile(
      tileColor: tileColor(context),
      shape: tileShape(context),
      leading: Icon(
        Icons.family_restroom_outlined,
        color: muted ?? theme.colorScheme.primary,
      ),
      title: Text(c.fullName, style: TextStyle(color: muted)),
      subtitle: Text(
        [
          [
            context.t.caregiverOf(c.approvedPatients),
            if (!c.isActive) context.t.deactivatedTag,
          ].join(' · '),
          c.contact,
        ].join('\n'),
      ),
      isThreeLine: true,
      onTap: () => _caregiverAccess(c),
      trailing: PopupMenuButton<String>(
        tooltip: context.t.options,
        onSelected: (value) => switch (value) {
          'access' => _caregiverAccess(c),
          'edit' => _editCaregiver(c),
          'active' => _setCaregiverActive(c),
          'email' => _setEmail(c.id, c.fullName, c.email),
          _ => _setPassword(c.id, c.fullName),
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'edit', child: Text(context.t.editDetails)),
          PopupMenuItem(
            value: 'access',
            child: Text(context.t.caregiverAccess),
          ),
          PopupMenuItem(
            value: 'password',
            child: Text(context.t.setNewPassword),
          ),
          PopupMenuItem(
            value: 'email',
            child: Text(context.t.changeLoginEmail),
          ),
          PopupMenuItem(
            value: 'active',
            child: Text(c.isActive ? context.t.deactivate : context.t.activate),
          ),
        ],
      ),
    );
  }
}

/// Admin: the patients one caregiver manages (approved) or asked to manage
/// (waiting), each with "Remove access" (added by request; FR-04 lets the
/// patient remove a caregiver, this lets an admin help when they cannot).
class CaregiverAccessDialog extends StatefulWidget {
  final CaregiverAccount caregiver;
  const CaregiverAccessDialog({super.key, required this.caregiver});

  @override
  State<CaregiverAccessDialog> createState() => _CaregiverAccessDialogState();
}

class _CaregiverAccessDialogState extends State<CaregiverAccessDialog> {
  late Future<List<CaregiverLink>> _future = _load();
  String? _error;

  Future<List<CaregiverLink>> _load() =>
      context.read<ApiService>().getCaregiverLinksForAdmin(widget.caregiver.id);

  Future<void> _remove(CaregiverLink link) async {
    final t = context.t;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.removeAccessTitle),
        content: Text(
          t.removeAccessBody(
            L10n.iso(link.caregiverName),
            L10n.iso(link.patientName ?? link.patientCode),
            L10n.iso(link.patientCode),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.keepIt),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.removeAccess),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ApiService>().removeCaregiverLinkAsAdmin(link.id);
      messenger.showSnackBar(SnackBar(content: Text(t.accessRemoved)));
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    }
    if (!mounted) return;
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(t.caregiverAccessTitle(L10n.iso(widget.caregiver.fullName))),
      content: SizedBox(
        width: 460,
        child: FutureBuilder<List<CaregiverLink>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) return Text(snapshot.error.toString());
            final links = snapshot.data!;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                if (links.isEmpty) Text(t.noCaregiverLinks),
                for (final link in links)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      link.isApproved
                          ? Icons.verified_user_outlined
                          : Icons.hourglass_top,
                      color: link.isApproved
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                    ),
                    title: Text(
                      '${L10n.iso(link.patientName ?? '')} · '
                      '${L10n.iso(link.patientCode)}',
                    ),
                    subtitle: Text(
                      [
                        link.isApproved ? t.linkApproved : t.linkPending,
                        if (link.relationship != null &&
                            link.relationship!.isNotEmpty)
                          L10n.iso(link.relationship),
                      ].join(' · '),
                    ),
                    trailing: TextButton(
                      onPressed: () => _remove(link),
                      child: Text(t.removeAccess),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.close),
        ),
      ],
    );
  }
}

/// Admin: correct a caregiver's name and phone (added by request). The
/// login email and password have their own menu items. Pops true if saved.
class CaregiverEditDialog extends StatefulWidget {
  final CaregiverAccount caregiver;
  const CaregiverEditDialog({super.key, required this.caregiver});

  @override
  State<CaregiverEditDialog> createState() => _CaregiverEditDialogState();
}

class _CaregiverEditDialogState extends State<CaregiverEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.caregiver.fullName);
  late final _phone = TextEditingController(text: widget.caregiver.phone);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final phone = Validators.normalizePhone(_phone.text);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final done = context.t.caregiverSaved(L10n.iso(_name.text.trim()));
    try {
      await context.read<ApiService>().updateCaregiver(
        widget.caregiver.id,
        fullName: _name.text.trim(),
        phone: phone.isEmpty ? null : phone,
      );
      navigator.pop(true);
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AlertDialog(
      title: Text(t.editDetails),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ...[
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 8),
              ],
              TextFormField(
                controller: _name,
                decoration: InputDecoration(
                  labelText: t.fullName,
                  border: const OutlineInputBorder(),
                ),
                validator: Validators.fullName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phone,
                decoration: InputDecoration(
                  labelText: t.phoneNumber,
                  hintText: '03001234567',
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
                onFieldSubmitted: (_) => _save(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: Text(t.cancel),
        ),
        FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
      ],
    );
  }
}
