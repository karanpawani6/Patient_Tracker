import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/visit.dart';
import '../../utils/dates.dart';
import 'rate_visit_dialog.dart';

/// The visit history on a patient's record, newest first (FR-13, US-15).
///
/// One booked appointment has one visit. When a doctor edits a visit, the
/// server keeps the old text and stores a new version linked to it (FR-15:
/// saved visits are never changed). This card shows each visit once, with
/// its latest version, an "Edited on ..." label, and the earlier versions
/// folded underneath.
///
/// Everyone who may open the record sees it. Buttons:
/// - [onAdd] (doctor, only while a booking today has no visit yet);
///   otherwise [addHint] explains when a visit can be added.
/// - [onEdit] (doctor): shown on visits written by [editorId], and called
///   with the latest version.
/// - [onRate] (patient): visits not rated yet get "Rate this visit" (FR-21).
///   A rating already given is shown to whoever receives it (never doctors).
class VisitsCard extends StatelessWidget {
  final List<Visit> visits;
  final VoidCallback? onAdd;
  final String? addHint;
  final void Function(Visit latest)? onEdit;
  final int? editorId;
  final void Function(Visit)? onRate;

  const VisitsCard({
    super.key,
    required this.visits,
    this.onAdd,
    this.addHint,
    this.onEdit,
    this.editorId,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chains = VisitChain.group(visits);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 4),
              // A Wrap, so on a narrow phone or with large text the buttons
              // move under the title instead of overflowing.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(context.t.visits, style: theme.textTheme.titleMedium),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      // Opens the visits in a window with a doctor filter.
                      OutlinedButton.icon(
                        onPressed: () => showVisitsDialog(context, visits),
                        icon: const Icon(Icons.manage_search),
                        label: Text(context.t.visits),
                      ),
                      if (onAdd != null)
                        FilledButton.tonalIcon(
                          onPressed: onAdd,
                          icon: const Icon(Icons.add),
                          label: Text(context.t.addVisit),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (onAdd == null && addHint != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  addHint!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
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
            for (final chain in chains)
              _VisitTile(
                chain: chain,
                onEdit: onEdit == null || chain.latest.doctorId != editorId
                    ? null
                    : () => onEdit!(chain.latest),
                onRate: onRate == null || !chain.original.canBeRated
                    ? null
                    : () => onRate!(chain.original),
              ),
          ],
        ),
      ),
    );
  }
}

/// One visit with all its versions: the [original] (which holds the
/// appointment and the rating), the [latest] edit, and the versions in
/// between and before, newest first ([earlier]).
class VisitChain {
  final Visit original;
  final Visit latest;
  final List<Visit> earlier;

  const VisitChain(this.original, this.latest, this.earlier);

  /// Groups a newest-first visit list into chains, newest visit first.
  static List<VisitChain> group(List<Visit> visits) {
    final byId = {for (final v in visits) v.id: v};
    final chains = <VisitChain>[];
    for (final v in visits) {
      if (v.correctsVisitId != null && byId.containsKey(v.correctsVisitId)) {
        continue; // a later version; shown inside its chain
      }
      final versions = [v];
      var current = v;
      while (current.correctedByVisitIds.isNotEmpty) {
        // Old data may have two edits of one version: follow the newest.
        final next = byId[current.correctedByVisitIds.reduce(
          (a, b) => a > b ? a : b,
        )];
        if (next == null || versions.contains(next)) break;
        versions.add(next);
        current = next;
      }
      chains.add(
        VisitChain(
          v,
          versions.last,
          versions.sublist(0, versions.length - 1).reversed.toList(),
        ),
      );
    }
    return chains;
  }
}

class _VisitTile extends StatelessWidget {
  final VisitChain chain;
  final VoidCallback? onEdit;
  final VoidCallback? onRate;

  const _VisitTile({required this.chain, this.onEdit, this.onRate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final original = chain.original;
    final latest = chain.latest;
    final muted = theme.textTheme.bodySmall?.copyWith(color: colors.outline);
    final t = context.t;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  Dates.displayDateTime(original.visitDate),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (onEdit != null)
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(t.editVisit),
                ),
            ],
          ),
          // FR-14: the doctor's name, recorded automatically.
          Text(
            t.doctorWithSpec(
              L10n.iso(original.doctorName),
              L10n.iso(original.doctorSpecialization),
            ),
            style: muted,
          ),
          if (chain.earlier.isNotEmpty)
            _Badge(
              icon: Icons.edit_note,
              text: t.editedOn(Dates.displayDateTime(latest.visitDate)),
              color: colors.tertiary,
            ),

          _VisitBody(visit: latest),

          if (chain.earlier.isNotEmpty)
            Theme(
              // No divider lines around the folded section.
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsetsDirectional.only(start: 8),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                title: Text(
                  t.earlierVersions(chain.earlier.length),
                  style: theme.textTheme.bodyMedium,
                ),
                children: [
                  for (final old in chain.earlier)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.versionFrom(Dates.displayDateTime(old.visitDate)),
                            style: muted,
                          ),
                          _VisitBody(visit: old),
                        ],
                      ),
                    ),
                ],
              ),
            ),

          // FR-21: the patient's rating (kept on the original visit), or
          // the button to give one.
          if (original.feedback != null) ...[
            const SizedBox(height: 8),
            Text(t.rating, style: muted),
            const SizedBox(height: 2),
            StarRow(original.feedback!.rating),
            if (original.feedback!.comment != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('"${original.feedback!.comment!}"'),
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

/// What the doctor wrote in one version: diagnosis, notes, linked
/// conditions and prescriptions.
class _VisitBody extends StatelessWidget {
  final Visit visit;
  const _VisitBody({required this.visit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: colors.outline);
    final t = context.t;
    final v = visit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                            style: const TextStyle(fontWeight: FontWeight.w600),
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
      ],
    );
  }
}

/// The "Visits" window: the same visits, read-only, with a searchable
/// "Doctor" dropdown. It lists each doctor the patient has visited once;
/// typing narrows the list (and the visits) by name, choosing a doctor
/// shows only their visits, and "All doctors" shows everything again.
Future<void> showVisitsDialog(BuildContext context, List<Visit> visits) {
  return showDialog<void>(
    context: context,
    builder: (_) => _VisitsDialog(visits: visits),
  );
}

class _VisitsDialog extends StatefulWidget {
  final List<Visit> visits;
  const _VisitsDialog({required this.visits});

  @override
  State<_VisitsDialog> createState() => _VisitsDialogState();
}

class _VisitsDialogState extends State<_VisitsDialog> {
  /// "All doctors" in the dropdown (doctor ids start at 1).
  static const _all = 0;

  final _search = TextEditingController();
  late final List<VisitChain> _chains = VisitChain.group(widget.visits);

  /// Each doctor once (id -> name), sorted by name.
  late final Map<int, String> _doctors = Map.fromEntries(
    {for (final c in _chains) c.original.doctorId: c.original.doctorName}
        .entries
        .toList()
      ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase())),
  );

  int _doctorId = _all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// The visits to show. An empty box means all doctors. A chosen doctor
  /// wins while the box still shows their name; otherwise whatever is
  /// typed filters by doctor name.
  List<VisitChain> get _shown {
    final text = _search.text.trim();
    if (_doctorId != _all && text == _doctors[_doctorId]) {
      return _chains.where((c) => c.original.doctorId == _doctorId).toList();
    }
    if (text.isEmpty || text == context.t.allDoctors) return _chains;
    final q = text.toLowerCase();
    return _chains
        .where((c) => c.original.doctorName.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = Theme.of(context);

    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(t.visits, style: theme.textTheme.titleLarge),
                  ),
                  IconButton(
                    tooltip: t.close,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: LayoutBuilder(
                builder: (context, box) => DropdownMenu<int>(
                  controller: _search,
                  width: box.maxWidth,
                  label: Text(t.doctorFilter),
                  hintText: t.searchDoctorHint,
                  leadingIcon: const Icon(Icons.search),
                  enableFilter: true,
                  requestFocusOnTap: true,
                  menuHeight: 300,
                  dropdownMenuEntries: [
                    DropdownMenuEntry(value: _all, label: t.allDoctors),
                    for (final d in _doctors.entries)
                      DropdownMenuEntry(value: d.key, label: d.value),
                  ],
                  onSelected: (id) {
                    setState(() {
                      _doctorId = id ?? _all;
                    });
                  },
                ),
              ),
            ),
            // Redraw the list as the user types in the search box.
            Flexible(
              child: ListenableBuilder(
                listenable: _search,
                builder: (context, _) {
                  final list = _shown;
                  if (list.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        t.noResultsFound,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    );
                  }
                  return ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: 12),
                    children: [
                      for (final chain in list) _VisitTile(chain: chain),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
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
