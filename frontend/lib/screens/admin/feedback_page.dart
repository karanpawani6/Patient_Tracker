import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/feedback.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';
import '../visits/rate_visit_dialog.dart' show StarRow;

/// The admin's Feedback tab (FR-22, US-22): the average rating of every
/// doctor, then the ratings themselves, newest first. Tapping a doctor
/// shows only that doctor's ratings; tapping again shows all.
class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  int? _doctorId; // null = all doctors
  late Future<FeedbackOverview> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<FeedbackOverview> _load() =>
      context.read<ApiService>().getFeedbackOverview(doctorId: _doctorId);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  void _toggleDoctor(int doctorId) {
    _doctorId = _doctorId == doctorId ? null : doctorId;
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<FeedbackOverview>(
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
        final data = snapshot.data!;
        final selected = _doctorId == null
            ? null
            : data.doctors.where((d) => d.doctorId == _doctorId).firstOrNull;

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
                  Text(
                    context.t.avgPerDoctor,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (data.doctors.isEmpty)
                    Text(
                      context.t.noDoctorsYet,
                      style: TextStyle(color: theme.colorScheme.outline),
                    ),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final d in data.doctors)
                          _DoctorRow(
                            d,
                            selected: d.doctorId == _doctorId,
                            onTap: () => _toggleDoctor(d.doctorId),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          selected == null
                              ? context.t.allRatings
                              : context.t.ratingsFor(
                                  L10n.iso(selected.doctorName),
                                ),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      if (selected != null)
                        TextButton(
                          onPressed: () => _toggleDoctor(selected.doctorId),
                          child: Text(context.t.showAll),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (data.feedback.isEmpty)
                    Text(
                      context.t.noRatingsYet,
                      style: TextStyle(color: theme.colorScheme.outline),
                    ),
                  for (final f in data.feedback) _FeedbackCard(f),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DoctorRow extends StatelessWidget {
  final DoctorRating d;
  final bool selected;
  final VoidCallback onTap;
  const _DoctorRow(this.d, {required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final average = d.average;
    return ListTile(
      selected: selected,
      onTap: onTap,
      title: Text(context.t.doctorName(L10n.iso(d.doctorName))),
      subtitle: Text(
        [
          d.specialization,
          if (!d.isActive) context.t.deactivatedTag.toLowerCase(),
        ].join(' · '),
      ),
      trailing: average == null
          ? Text(
              context.t.noRatings,
              style: TextStyle(color: theme.colorScheme.outline),
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star, size: 18, color: Colors.amber.shade700),
                    const SizedBox(width: 4),
                    Text(
                      average.toStringAsFixed(1),
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
                Text(
                  context.t.ratingsCount(d.ratings),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  final FeedbackEntry f;
  const _FeedbackCard(this.f);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.outline,
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StarRow(f.rating),
                const Spacer(),
                Text(Dates.displayDateTime(f.createdAt), style: muted),
              ],
            ),
            if (f.comment != null) ...[
              const SizedBox(height: 6),
              Text(f.comment!),
            ],
            const SizedBox(height: 6),
            Text(
              context.t.feedbackVisitLine(
                L10n.iso(f.patientName),
                L10n.iso(f.patientCode),
                Dates.display(f.visitDate),
                L10n.iso(f.doctorName),
              ),
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}
