import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/visit.dart';
import '../../utils/dates.dart';
import 'rate_visit_dialog.dart';

/// The visit history on a patient's record, newest first (FR-13, US-15).
///
/// Everyone who may open the record sees it; only the doctor gets the add
/// and correct buttons ([onAdd] and [onCorrect] are null for everyone
/// else), so patients and caregivers can read but not change it (FR-17).
///
/// [onRate] is set only for the patient: visits they have not rated yet get
/// a "Rate this visit" button (FR-21). A rating already given is shown to
/// whoever receives it from the server (never the doctor).
class VisitsCard extends StatelessWidget {
  final List<Visit> visits;
  final VoidCallback? onAdd;
  final void Function(Visit)? onCorrect;
  final void Function(Visit)? onRate;

  const VisitsCard({
    super.key,
    required this.visits,
    this.onAdd,
    this.onCorrect,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final byId = {for (final v in visits) v.id: v};

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.t.visits,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (onAdd != null)
                    FilledButton.tonalIcon(
                      onPressed: onAdd,
                      icon: const Icon(Icons.add),
                      label: Text(context.t.addVisit),
                    ),
                ],
              ),
            ),
            if (visits.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Text(
                  context.t.noVisitsYet,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ),
            for (final v in visits)
              _VisitTile(
                visit: v,
                corrects: v.correctsVisitId == null
                    ? null
                    : byId[v.correctsVisitId],
                correctedBy: [
                  for (final id in v.correctedByVisitIds) ?byId[id],
                ],
                onCorrect: onCorrect == null ? null : () => onCorrect!(v),
                onRate: onRate == null || !v.canBeRated
                    ? null
                    : () => onRate!(v),
              ),
          ],
        ),
      ),
    );
  }
}

class _VisitTile extends StatelessWidget {
  final Visit visit;
  final Visit? corrects;
  final List<Visit> correctedBy;
  final VoidCallback? onCorrect;
  final VoidCallback? onRate;

  const _VisitTile({
    required this.visit,
    this.corrects,
    required this.correctedBy,
    this.onCorrect,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final v = visit;
    final muted = theme.textTheme.bodySmall?.copyWith(color: colors.outline);
    final t = context.t;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
        // A visit that was corrected later is drawn faded.
        color: v.isCorrected ? colors.surfaceContainerHighest : null,
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  Dates.displayDateTime(v.visitDate),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (onCorrect != null)
                TextButton.icon(
                  onPressed: onCorrect,
                  icon: const Icon(Icons.history_edu_outlined, size: 18),
                  label: Text(t.addCorrection),
                ),
            ],
          ),
          // FR-14: the doctor's name, recorded automatically.
          Text(
            t.doctorWithSpec(
              L10n.iso(v.doctorName),
              L10n.iso(v.doctorSpecialization),
            ),
            style: muted,
          ),

          if (corrects != null)
            _Badge(
              icon: Icons.history_edu_outlined,
              text: t.correctionOf(Dates.displayDateTime(corrects!.visitDate)),
              color: colors.tertiary,
            ),
          if (correctedBy.isNotEmpty)
            _Badge(
              icon: Icons.info_outline,
              text: t.correctedOn(
                correctedBy
                    .map((c) => Dates.displayDateTime(c.visitDate))
                    .join(', '),
              ),
              color: colors.error,
            ),

          const SizedBox(height: 8),
          Text(t.diagnosis, style: muted),
          Text(v.diagnosis, style: theme.textTheme.bodyLarge),
          if (v.notes != null) ...[
            const SizedBox(height: 8),
            Text(t.notes, style: muted),
            Text(v.notes!),
          ],
          if (v.conditions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final c in v.conditions)
                  Chip(
                    label: Text(c.conditionName),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
          if (v.prescriptions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(t.prescription, style: muted),
            for (final p in v.prescriptions)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.medication_outlined,
                      size: 18,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: p.medicineName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(text: '  ${L10n.iso(p.details)}'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],

          // FR-21: the patient's rating, or the button to give one.
          if (v.feedback != null) ...[
            const SizedBox(height: 8),
            Text(t.rating, style: muted),
            const SizedBox(height: 2),
            StarRow(v.feedback!.rating),
            if (v.feedback!.comment != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('"${v.feedback!.comment!}"'),
              ),
          ] else if (onRate != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: onRate,
                icon: const Icon(Icons.star_outline),
                label: Text(t.rateThisVisit),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _Badge({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
