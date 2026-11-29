import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/patient.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';
import '../../widgets/auth_form_layout.dart' show MessageBox;
import '../../widgets/date_field.dart';

/// Add or edit one condition, allergy or medication.
///
/// The form is built from [RecordSection.fields], so the same screen serves
/// all three sections. Pops `true` when something was saved.
class EntryFormScreen extends StatefulWidget {
  final int patientId;
  final RecordSection section;

  /// null to add a new entry.
  final HealthEntry? existing;

  const EntryFormScreen({
    super.key,
    required this.patientId,
    required this.section,
    this.existing,
  });

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  /// Text boxes, for text and long-text fields.
  final Map<String, TextEditingController> _text = {};

  /// Picked values, for date and choice fields.
  final Map<String, dynamic> _picked = {};

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final old = widget.existing?.values ?? const {};
    for (final f in widget.section.fields) {
      switch (f.type) {
        case FieldType.text:
        case FieldType.longText:
          _text[f.key] = TextEditingController(text: old[f.key] as String?);
        case FieldType.date:
          final raw = old[f.key] as String?;
          _picked[f.key] = raw == null ? null : DateTime.parse(raw);
        case FieldType.choice:
          _picked[f.key] = old[f.key];
      }
    }
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Build the JSON body. Every field is sent, with null for empty ones,
    // because the backend replaces the whole entry on edit.
    final body = <String, dynamic>{};
    for (final f in widget.section.fields) {
      switch (f.type) {
        case FieldType.text:
        case FieldType.longText:
          final t = _text[f.key]!.text.trim();
          body[f.key] = t.isEmpty ? null : t;
        case FieldType.date:
          final d = _picked[f.key] as DateTime?;
          body[f.key] = d == null ? null : Dates.toApi(d);
        case FieldType.choice:
          body[f.key] = _picked[f.key];
      }
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final api = context.read<ApiService>();
    try {
      final existing = widget.existing;
      if (existing == null) {
        await api.addEntry(widget.patientId, widget.section, body);
      } else {
        await api.editEntry(
          widget.patientId,
          widget.section,
          existing.id,
          body,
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

  Widget _buildField(FieldSpec f) {
    final t = context.t;
    final label = f.required ? '${f.label} *' : f.label;
    switch (f.type) {
      case FieldType.text:
      case FieldType.longText:
        final long = f.type == FieldType.longText;
        return TextFormField(
          controller: _text[f.key],
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.sentences,
          minLines: long ? 3 : 1,
          maxLines: long ? 6 : 1,
          maxLength: long ? 2000 : 200,
          validator: (v) => f.required && (v ?? '').trim().isEmpty
              ? t.enterField(f.label.toLowerCase())
              : null,
        );
      case FieldType.date:
        return DateField(
          label: label,
          value: _picked[f.key] as DateTime?,
          firstDate: DateTime(1900),
          lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
          clearable: !f.required,
          onChanged: (d) => setState(() => _picked[f.key] = d),
          validator: (d) {
            if (f.required && d == null) return t.chooseDate;
            // Medications: the end date cannot come before the start date,
            // the same rule as MedicationIn in schemas.py.
            if (f.key == 'end_date' && d != null) {
              final start = _picked['start_date'] as DateTime?;
              if (start != null && d.isBefore(start)) {
                return t.notBeforeStart;
              }
            }
            return null;
          },
        );
      case FieldType.choice:
        return DropdownButtonFormField<String>(
          initialValue: _picked[f.key] as String?,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          items: [
            if (!f.required)
              const DropdownMenuItem<String>(value: null, child: Text('—')),
            for (final c in f.choices)
              DropdownMenuItem(value: c, child: Text(f.choiceLabel(c))),
          ],
          onChanged: (v) => setState(() => _picked[f.key] = v),
          validator: (v) => f.required && v == null
              ? t.chooseField(f.label.toLowerCase())
              : null,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;
    final what = widget.section.singular;
    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? context.t.addItem(what) : context.t.editItem(what)),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null) MessageBox(message: _error!),
                for (final f in widget.section.fields) ...[
                  _buildField(f),
                  const SizedBox(height: 16),
                ],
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
                        : Text(context.t.save),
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
