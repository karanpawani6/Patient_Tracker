import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/patient.dart';
import '../../models/visit.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';
import '../../widgets/auth_form_layout.dart' show MessageBox;

/// A doctor adds a visit: diagnosis, notes, prescriptions and the
/// conditions it dealt with (US-16, FR-14). The date and the doctor are
/// recorded by the server.
///
/// [correcting] set: "Edit visit". The form starts with that version's
/// text; saving stores a new version linked to it (FR-15: saved visits are
/// never changed), and the record then shows the new version.
///
/// The patient's allergies are shown at the top (US-17), and the server
/// warns again if a medicine matches one (FR-16). Pops `true` when saved.
class VisitFormScreen extends StatefulWidget {
  final int patientId;
  final String patientName;
  final List<HealthEntry> conditions;
  final List<HealthEntry> allergies;
  final Visit? correcting;

  const VisitFormScreen({
    super.key,
    required this.patientId,
    required this.patientName,
    required this.conditions,
    required this.allergies,
    this.correcting,
  });

  @override
  State<VisitFormScreen> createState() => _VisitFormScreenState();
}

/// The text boxes of one prescription row.
class _PrescriptionRow {
  final medicine = TextEditingController();
  final dosage = TextEditingController();
  final frequency = TextEditingController();
  final days = TextEditingController();
  final instructions = TextEditingController();

  _PrescriptionRow([Prescription? p]) {
    if (p == null) return;
    medicine.text = p.medicineName;
    dosage.text = p.dosage;
    frequency.text = p.frequency;
    days.text = p.durationDays?.toString() ?? '';
    instructions.text = p.instructions ?? '';
  }

  void dispose() {
    for (final c in [medicine, dosage, frequency, days, instructions]) {
      c.dispose();
    }
  }

  Map<String, dynamic> toJson() {
    final extra = instructions.text.trim();
    return {
      'medicine_name': medicine.text.trim(),
      'dosage': dosage.text.trim(),
      'frequency': frequency.text.trim(),
      'duration_days': int.tryParse(days.text.trim()),
      'instructions': extra.isEmpty ? null : extra,
    };
  }
}

class _VisitFormScreenState extends State<VisitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _diagnosis = TextEditingController();
  final _notes = TextEditingController();
  final List<_PrescriptionRow> _prescriptions = [];
  final Set<int> _conditionIds = {};
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final old = widget.correcting;
    if (old != null) {
      _diagnosis.text = old.diagnosis;
      _notes.text = old.notes ?? '';
      _prescriptions.addAll(old.prescriptions.map(_PrescriptionRow.new));
      // Only conditions the patient still has can be linked again.
      final current = widget.conditions.map((c) => c.id).toSet();
      _conditionIds.addAll(
        old.conditions.map((c) => c.id).where(current.contains),
      );
    }
  }

  @override
  void dispose() {
    _diagnosis.dispose();
    _notes.dispose();
    for (final row in _prescriptions) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final notes = _notes.text.trim();
    final body = {
      'diagnosis': _diagnosis.text.trim(),
      'notes': notes.isEmpty ? null : notes,
      'prescriptions': [for (final row in _prescriptions) row.toJson()],
      'condition_ids': _conditionIds.toList(),
      'corrects_visit_id': widget.correcting?.id,
    };

    setState(() {
      _saving = true;
      _error = null;
    });
    final api = context.read<ApiService>();
    try {
      try {
        await api.addVisit(widget.patientId, body);
      } on AllergyWarningException catch (w) {
        if (!mounted) return;
        final goAhead = await _confirmAllergy(w);
        if (goAhead != true) {
          if (mounted) setState(() => _saving = false);
          return;
        }
        await api.addVisit(
          widget.patientId,
          body,
          acknowledgeAllergyWarning: true,
        );
      }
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

  /// FR-16: nothing is saved until the doctor decides.
  Future<bool?> _confirmAllergy(AllergyWarningException w) {
    final colors = Theme.of(context).colorScheme;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.warning_amber_rounded, color: colors.error, size: 40),
        title: Text(context.t.allergyWarning),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final a in w.warnings)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.medication_outlined, color: colors.error),
                  title: Text(
                    context.t.matchesAllergy(
                      L10n.iso(a.medicineName),
                      L10n.iso(a.allergen),
                    ),
                  ),
                  subtitle: Text(
                    [
                      if (a.severity != null)
                        context.t.severityLine(
                          context.t.severityName(a.severity!),
                        ),
                      if (a.reaction != null)
                        context.t.reactionLine(a.reaction!),
                    ].join(' · '),
                  ),
                ),
              const SizedBox(height: 8),
              Text(context.t.allergyWarningHelp),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.t.goBack),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: colors.error),
            child: Text(context.t.saveAnyway),
          ),
        ],
      ),
    );
  }

  /// [field]: medicine, dosage, frequency or diagnosis (visitField).
  String? _required(String? v, String field) => (v ?? '').trim().isEmpty
      ? context.t.enterField(context.t.visitField(field))
      : null;

  Widget _prescriptionCard(int index, _PrescriptionRow row) {
    InputDecoration box(String label, {String? hint}) => InputDecoration(
      labelText: label,
      hintText: hint,
      border: const OutlineInputBorder(),
      isDense: true,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 4, 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: Text(context.t.medicineNumber(index + 1))),
                IconButton(
                  tooltip: context.t.removeMedicine,
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() {
                    _prescriptions.removeAt(index).dispose();
                  }),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              // Wrap puts the boxes side by side on wide screens and under
              // each other on phones.
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 260,
                    child: TextFormField(
                      controller: row.medicine,
                      decoration: box(
                        '${context.t.fieldLabel('name')} *',
                        hint: 'Paracetamol',
                      ),
                      validator: (v) => _required(v, 'medicine'),
                    ),
                  ),
                  SizedBox(
                    width: 140,
                    child: TextFormField(
                      controller: row.dosage,
                      decoration: box(
                        '${context.t.fieldLabel('dosage')} *',
                        hint: '500 mg',
                      ),
                      validator: (v) => _required(v, 'dosage'),
                    ),
                  ),
                  SizedBox(
                    width: 180,
                    child: TextFormField(
                      controller: row.frequency,
                      decoration: box(
                        '${context.t.fieldLabel('frequency')} *',
                        hint: context.t.howOftenHint,
                      ),
                      validator: (v) => _required(v, 'frequency'),
                    ),
                  ),
                  SizedBox(
                    width: 110,
                    child: TextFormField(
                      controller: row.days,
                      decoration: box(context.t.daysLabel),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final t = (v ?? '').trim();
                        if (t.isEmpty) return null;
                        final n = int.tryParse(t);
                        return n == null || n < 1 || n > 3650
                            ? context.t.daysRange
                            : null;
                      },
                    ),
                  ),
                  SizedBox(
                    width: 400,
                    child: TextFormField(
                      controller: row.instructions,
                      decoration: box(
                        context.t.instructionsLabel,
                        hint: context.t.instructionsHint,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final old = widget.correcting;

    return Scaffold(
      appBar: AppBar(
        title: Text(old == null ? context.t.newVisit : context.t.editVisit),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(widget.patientName, style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),

                // US-17: allergies in plain sight before prescribing.
                Card(
                  color: widget.allergies.isEmpty
                      ? colors.surfaceContainerHighest
                      : colors.errorContainer,
                  child: ListTile(
                    leading: Icon(
                      widget.allergies.isEmpty
                          ? Icons.check_circle_outline
                          : Icons.warning_amber_rounded,
                      color: widget.allergies.isEmpty
                          ? colors.primary
                          : colors.onErrorContainer,
                    ),
                    title: Text(
                      widget.allergies.isEmpty
                          ? context.t.noRecordedAllergies
                          : context.t.secAllergies,
                    ),
                    subtitle: widget.allergies.isEmpty
                        ? null
                        : Text(
                            [
                              for (final a in widget.allergies)
                                [
                                  a.values['allergen'],
                                  if (a.values['severity'] != null)
                                    '(${context.t.severityName(a.values['severity'].toString())})',
                                  if (a.values['reaction'] != null)
                                    ': ${a.values['reaction']}',
                                ].join(' '),
                            ].join('\n'),
                          ),
                  ),
                ),

                if (old != null)
                  Card(
                    color: colors.secondaryContainer,
                    child: ListTile(
                      leading: const Icon(Icons.history_edu_outlined),
                      title: Text(
                        context.t.correctingVisitOn(
                          Dates.displayDateTime(old.visitDate),
                        ),
                      ),
                      subtitle: Text(context.t.correctingHelp),
                    ),
                  ),
                const SizedBox(height: 12),
                if (_error != null) MessageBox(message: _error!),

                TextFormField(
                  controller: _diagnosis,
                  decoration: InputDecoration(
                    labelText: '${context.t.diagnosis} *',
                    border: const OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 2,
                  maxLines: 5,
                  maxLength: 2000,
                  validator: (v) => _required(v, 'diagnosis'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notes,
                  decoration: InputDecoration(
                    labelText: context.t.notes,
                    border: const OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 2,
                  maxLines: 8,
                  maxLength: 2000,
                ),

                const SizedBox(height: 8),
                Text(
                  context.t.relatedConditions,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (widget.conditions.isEmpty)
                  Text(
                    context.t.noLongTermConditions,
                    style: TextStyle(color: colors.outline),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in widget.conditions)
                        FilterChip(
                          label: Text(c.values['condition_name'].toString()),
                          selected: _conditionIds.contains(c.id),
                          onSelected: (on) => setState(() {
                            on
                                ? _conditionIds.add(c.id)
                                : _conditionIds.remove(c.id);
                          }),
                        ),
                    ],
                  ),

                const SizedBox(height: 20),
                Text(
                  context.t.prescription,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < _prescriptions.length; i++)
                  _prescriptionCard(i, _prescriptions[i]),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        setState(() => _prescriptions.add(_PrescriptionRow())),
                    icon: const Icon(Icons.add),
                    label: Text(context.t.addMedicine),
                  ),
                ),

                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.t.saveVisit),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.t.visitsPermanent,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.outline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
