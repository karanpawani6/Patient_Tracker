import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/activity.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';

/// Everything that was done to one patient's record: who, what and when
/// (FR-08, FR-25). Newest first.
class ActivityScreen extends StatefulWidget {
  final int patientId;
  final String patientName;
  const ActivityScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  late Future<List<Activity>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Activity>> _load() =>
      context.read<ApiService>().getActivity(widget.patientId);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t.activityTitle(L10n.iso(widget.patientName))),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: FutureBuilder<List<Activity>>(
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
                      OutlinedButton(
                        onPressed: _reload,
                        child: Text(context.t.tryAgain),
                      ),
                    ],
                  ),
                );
              }
              final items = snapshot.data!;
              if (items.isEmpty) {
                return Center(child: Text(context.t.noActivityYet));
              }
              return RefreshIndicator(
                onRefresh: () async {
                  _reload();
                  await _future;
                },
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => _ActivityTile(items[i]),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final Activity item;
  const _ActivityTile(this.item);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, color) = switch (item.kind) {
      'add' ||
      'create' ||
      'upload' => (Icons.add_circle_outline, colors.primary),
      'edit' || 'update' => (Icons.edit_outlined, colors.tertiary),
      'archive' => (Icons.remove_circle_outline, colors.error),
      'access' => (Icons.family_restroom_outlined, colors.secondary),
      'denied' => (Icons.block, colors.error),
      _ => (Icons.visibility_outlined, colors.outline),
    };

    return ListTile(
      leading: Icon(icon, color: color),
      // "Sara Khan (Caregiver) edited an allergy"
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: item.who,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: ' ${item.sentence}'),
          ],
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.details != null && item.details!.isNotEmpty)
            Text(L10n.iso(item.details)),
          Text(
            Dates.displayDateTime(item.createdAt),
            style: TextStyle(color: colors.outline),
          ),
        ],
      ),
    );
  }
}
