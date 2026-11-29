import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/appointment.dart';
import '../../models/patient.dart';
import '../../theme.dart';
import '../../utils/dates.dart';

/// The overview at the top of the Records page: who the patient is, their
/// next appointment and the few facts a doctor or carer needs first
/// (blood group, allergies, medicines). Everything here comes from data the
/// page already has; the full details follow below it.

/// "Good morning, Amina" and today's date. Only on the patient's own record.
class RecordGreeting extends StatelessWidget {
  final String fullName;
  const RecordGreeting({super.key, required this.fullName});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.t;
    final firstName = L10n.iso(fullName.trim().split(' ').first);
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? t.greetingMorning(firstName)
        : hour < 17
        ? t.greetingAfternoon(firstName)
        : t.greetingEvening(firstName);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 4, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(greeting, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(
            Dates.displayWithWeekday(DateTime.now()),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// The patient ID people quote at the hospital (FR-09), on a light green
/// card, with the record's two actions: activity history and edit.
class PatientIdCard extends StatelessWidget {
  final PatientProfile profile;

  /// The name is shown when someone else opens the record (doctor, carer);
  /// on the patient's own record the greeting already says it.
  final bool showName;
  final VoidCallback onActivity;

  /// Null hides the edit button (doctors).
  final VoidCallback? onEdit;

  const PatientIdCard({
    super.key,
    required this.profile,
    required this.showName,
    required this.onActivity,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final t = context.t;
    final p = profile;
    final facts = [
      t.dobWithAge(Dates.display(p.dateOfBirth), p.age),
      t.genderName(p.gender),
    ].join(' · ');

    return Card(
      color: colors.primaryContainer.withAlpha(70),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.primary.withAlpha(40)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showName) ...[
                    Text(
                      L10n.iso(p.fullName),
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(t.patientIdCaption, style: captionStyle(context)),
                  const SizedBox(height: 2),
                  SelectableText(
                    L10n.iso(p.patientCode),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    facts,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: t.activityHistory,
              onPressed: onActivity,
              icon: const Icon(Icons.history),
            ),
            if (onEdit != null)
              IconButton(
                tooltip: t.editDetails,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
          ],
        ),
      ),
    );
  }
}

/// The soonest booked appointment, or a quiet line when there is none.
class NextAppointmentCard extends StatelessWidget {
  final Appointment? next;
  const NextAppointmentCard({super.key, required this.next});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final t = context.t;
    final a = next;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.primaryContainer.withAlpha(150),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.event_outlined, color: colors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.nextAppointmentCaption, style: captionStyle(context)),
                  const SizedBox(height: 2),
                  if (a == null)
                    Text(
                      t.noUpcoming,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  else ...[
                    Text(
                      '${Dates.displayWithWeekday(a.startTime)} · '
                      '${Dates.time(a.startTime)}',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      [
                        t.doctorName(L10n.iso(a.doctorName)),
                        if (a.reason != null) L10n.iso(a.reason),
                      ].join(' · '),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Blood group and how many conditions, allergies and medicines are on
/// record, plus the allergies by name in red: the facts to check first
/// before prescribing (FR-16).
class HealthSummaryCard extends StatelessWidget {
  final PatientRecord record;
  const HealthSummaryCard({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final t = context.t;
    final p = record.profile;
    final allergies = record.entries[RecordSection.allergies]!;

    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(value, style: theme.textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );

    Widget divider() => SizedBox(
      height: 32,
      child: VerticalDivider(width: 1, color: colors.outlineVariant),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.healthSummary, style: theme.textTheme.titleMedium),
            const SizedBox(height: 14),
            Row(
              children: [
                stat(
                  p.bloodGroup == 'unknown' ? '–' : p.bloodGroup,
                  t.bloodGroup,
                ),
                divider(),
                stat(
                  '${record.entries[RecordSection.conditions]!.length}',
                  t.statConditions,
                ),
                divider(),
                stat('${allergies.length}', t.statAllergies),
                divider(),
                stat(
                  '${record.entries[RecordSection.medications]!.length}',
                  t.statMedicines,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (allergies.isEmpty)
              Text(
                t.noKnownAllergies,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.errorContainer.withAlpha(150),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: colors.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t.allergicTo(
                          allergies
                              .map((a) => L10n.iso(a.values['allergen']))
                              .join(', '),
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onErrorContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
