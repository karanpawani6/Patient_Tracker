import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/caregiver_link.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';
import '../../widgets/auth_form_layout.dart' show MessageBox;
import '../records/patient_record_view.dart';

/// The caregiver's side of caregiver links (US-10, US-11, FR-04, FR-08):
/// send a link request, see whether it was approved, and open the record
/// of each patient they care for.
class CarePatientsPage extends StatefulWidget {
  const CarePatientsPage({super.key});

  @override
  State<CarePatientsPage> createState() => _CarePatientsPageState();
}

class _CarePatientsPageState extends State<CarePatientsPage> {
  late Future<List<CaregiverLink>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<ApiService>().getCaregiverLinks();
  }

  void _reload() {
    setState(() {
      _future = context.read<ApiService>().getCaregiverLinks();
    });
  }

  Future<void> _requestLink() async {
    final sent = await showDialog<bool>(
      context: context,
      builder: (_) => const _LinkRequestDialog(),
    );
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.t.requestSent)));
      _reload();
    }
  }

  /// Opens the patient's full record, the same screen the patient uses.
  /// The backend allows it because the link is approved (NFR-03).
  void _openRecord(CaregiverLink link) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(link.patientName ?? link.patientCode)),
          body: PatientRecordView(patientId: link.patientId),
        ),
      ),
    );
  }

  /// Cancel a pending request, or stop managing an approved patient.
  Future<void> _remove(CaregiverLink link) async {
    final cancelling = link.isPending;
    final t = context.t;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(cancelling ? t.cancelRequestTitle : t.stopManagingTitle),
        content: Text(
          cancelling
              ? t.requestWithdrawn(L10n.iso(link.patientCode))
              : t.stopManagingBody(L10n.iso(link.patientName)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.keep),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(cancelling ? t.cancelRequest : t.stopManaging),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ApiService>().changeCaregiverLink(link.id, 'removed');
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.t;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _requestLink,
        icon: const Icon(Icons.person_add_alt),
        label: Text(t.linkPatient),
      ),
      body: FutureBuilder<List<CaregiverLink>>(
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
                  OutlinedButton(onPressed: _reload, child: Text(t.tryAgain)),
                ],
              ),
            );
          }
          final links = snapshot.data!;
          if (links.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.family_restroom_outlined,
                      size: 56,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(t.noPatientsYet, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(t.askForPatientId, textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }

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
                  // Bottom padding so the button never covers the last item.
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [for (final link in links) _linkCard(link)],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _linkCard(CaregiverLink link) {
    final theme = Theme.of(context);
    final t = context.t;
    final (label, color, icon) = switch (link.status) {
      'approved' => (
        t.linkApproved,
        theme.colorScheme.primary,
        Icons.check_circle_outline,
      ),
      'pending' => (
        t.linkPending,
        theme.colorScheme.tertiary,
        Icons.hourglass_top,
      ),
      'rejected' => (t.linkRejected, theme.colorScheme.error, Icons.block),
      _ => (t.linkRemoved, theme.colorScheme.outline, Icons.link_off),
    };
    final when = Dates.display(
      (link.respondedAt ?? link.requestedAt).toLocal(),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: color),
        // The name is only known after the patient approves.
        title: Text(link.patientName ?? link.patientCode),
        subtitle: Text(
          [
            if (link.patientName != null) L10n.iso(link.patientCode),
            '$label · $when',
          ].join('\n'),
        ),
        isThreeLine: link.patientName != null,
        onTap: link.isApproved ? () => _openRecord(link) : null,
        trailing: link.isApproved || link.isPending
            ? PopupMenuButton<String>(
                tooltip: t.options,
                onSelected: (choice) =>
                    choice == 'open' ? _openRecord(link) : _remove(link),
                itemBuilder: (_) => [
                  if (link.isApproved)
                    PopupMenuItem(value: 'open', child: Text(t.openRecords)),
                  PopupMenuItem(
                    value: 'remove',
                    child: Text(
                      link.isPending ? t.cancelRequest : t.stopManaging,
                    ),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}

/// Asks for the patient ID and relationship, and sends the request.
/// Pops `true` when the request was sent.
class _LinkRequestDialog extends StatefulWidget {
  const _LinkRequestDialog();

  @override
  State<_LinkRequestDialog> createState() => _LinkRequestDialogState();
}

class _LinkRequestDialogState extends State<_LinkRequestDialog> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _relationship = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _relationship.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final relationship = _relationship.text.trim();
      await context.read<ApiService>().requestCaregiverLink(
        _code.text.trim(),
        relationship: relationship.isEmpty ? null : relationship,
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _sending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AlertDialog(
      title: Text(t.linkPatient),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error != null) MessageBox(message: _error!),
              TextFormField(
                controller: _code,
                autofocus: true,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: '${t.patientIdField} *',
                  hintText: 'PT-000005',
                  border: const OutlineInputBorder(),
                ),
                // Same rule as PatientCode in backend/schemas.py.
                validator: (v) =>
                    RegExp(r'^PT-[0-9]{6,}$')
                        .hasMatch((v ?? '').trim().toUpperCase())
                    ? null
                    : t.errFieldPatientCode,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _relationship,
                textCapitalization: TextCapitalization.words,
                maxLength: 50,
                decoration: InputDecoration(
                  labelText: t.relationshipOptional,
                  hintText: t.relationshipHint,
                  border: const OutlineInputBorder(),
                ),
                onFieldSubmitted: (_) => _send(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.pop(context, false),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: _sending ? null : _send,
          child: Text(t.sendRequest),
        ),
      ],
    );
  }
}
