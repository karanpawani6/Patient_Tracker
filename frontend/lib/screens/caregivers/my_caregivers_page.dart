import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/caregiver_link.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';

/// The patient's side of caregiver links (US-07, FR-04): approve or reject
/// requests, and remove a caregiver's access at any time.
class MyCaregiversPage extends StatefulWidget {
  const MyCaregiversPage({super.key});

  @override
  State<MyCaregiversPage> createState() => _MyCaregiversPageState();
}

class _MyCaregiversPageState extends State<MyCaregiversPage> {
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

  /// Approve, reject or remove. Removing and rejecting ask first.
  Future<void> _change(CaregiverLink link, String status) async {
    final t = context.t;
    final name = L10n.iso(link.caregiverName);
    if (status != 'approved') {
      final removing = status == 'removed';
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            removing ? t.removeCaregiverTitle(name) : t.rejectRequestTitle,
          ),
          content: Text(
            removing ? t.removeCaregiverBody(name) : t.rejectRequestBody(name),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(removing ? t.remove : t.reject),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ApiService>().changeCaregiverLink(link.id, status);
      final done = switch (status) {
        'approved' => t.caregiverApproved(name),
        'rejected' => t.requestRejected,
        _ => t.caregiverRemoved(name),
      };
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.t;
    return FutureBuilder<List<CaregiverLink>>(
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
        final pending = links.where((l) => l.isPending).toList();
        final approved = links.where((l) => l.isApproved).toList();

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
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: theme.colorScheme.secondaryContainer,
                    child: ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(t.letFamilyHelp),
                      subtitle: Text(t.caregiverExplain),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Section(
                    title: t.requestsWaiting,
                    empty: t.noNewRequests,
                    children: [
                      for (final link in pending)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ListTile(
                              leading: const Icon(
                                Icons.person_add_alt_outlined,
                              ),
                              title: Text(link.caregiverName),
                              subtitle: Text(
                                '${link.caregiverContact}\n'
                                '${t.requestedOn(Dates.display(link.requestedAt.toLocal()))}',
                              ),
                              isThreeLine: true,
                            ),
                            // Buttons on their own line so they fit on phones.
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                              child: Wrap(
                                alignment: WrapAlignment.end,
                                spacing: 8,
                                children: [
                                  OutlinedButton(
                                    onPressed: () => _change(link, 'rejected'),
                                    child: Text(t.reject),
                                  ),
                                  FilledButton(
                                    onPressed: () => _change(link, 'approved'),
                                    child: Text(t.approve),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  _Section(
                    title: t.caregiversWithAccess,
                    empty: t.nobodyElse,
                    children: [
                      for (final link in approved)
                        ListTile(
                          leading: const Icon(Icons.family_restroom_outlined),
                          title: Text(link.caregiverName),
                          subtitle: Text(
                            '${link.caregiverContact}\n'
                            '${t.approvedOn(Dates.display((link.respondedAt ?? link.requestedAt).toLocal()))}',
                          ),
                          isThreeLine: true,
                          trailing: TextButton(
                            onPressed: () => _change(link, 'removed'),
                            child: Text(t.remove),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A titled card with a list, or a grey line when the list is empty.
class _Section extends StatelessWidget {
  final String title;
  final String empty;
  final List<Widget> children;
  const _Section({
    required this.title,
    required this.empty,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            if (children.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  empty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ),
            ...children,
          ],
        ),
      ),
    );
  }
}
