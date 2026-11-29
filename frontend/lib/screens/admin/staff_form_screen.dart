import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/staff.dart';
import '../../services/api_service.dart';
import '../../utils/validators.dart';
import '../../widgets/auth_form_layout.dart' show MessageBox;

/// Add a doctor or receptionist account, or edit one (FR-23, US-19).
///
/// Adding: the role and a first password are chosen here; the admin gives
/// the password to the person. Editing: the role and password cannot be
/// changed here (the password has its own action in the staff list).
/// Pops the saved [Staff].
class StaffFormScreen extends StatefulWidget {
  final Staff? existing;
  const StaffFormScreen({super.key, this.existing});

  @override
  State<StaffFormScreen> createState() => _StaffFormScreenState();
}

class _StaffFormScreenState extends State<StaffFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.fullName);
  late final _email = TextEditingController(text: widget.existing?.email);
  late final _phone = TextEditingController(text: widget.existing?.phone);
  late final _specialization = TextEditingController(
    text: widget.existing?.specialization,
  );
  late final _license = TextEditingController(
    text: widget.existing?.licenseNumber,
  );
  final _password = TextEditingController();

  late String _role = widget.existing?.role ?? 'doctor';
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.existing != null;
  bool get _isDoctor => _role == 'doctor';

  @override
  void dispose() {
    for (final c in [
      _name,
      _email,
      _phone,
      _specialization,
      _license,
      _password,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _optional(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final phone = Validators.normalizePhone(_phone.text);
    final values = <String, dynamic>{
      'full_name': _name.text.trim(),
      'email': _optional(_email),
      'phone': phone.isEmpty ? null : phone,
      'specialization': _isDoctor ? _optional(_specialization) : null,
      'license_number': _isDoctor ? _optional(_license) : null,
      if (!_isEdit) 'role': _role,
      if (!_isEdit) 'password': _password.text,
    };
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final api = context.read<ApiService>();
      final saved = _isEdit
          ? await api.updateStaff(widget.existing!.id, values)
          : await api.createStaff(values);
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit
              ? context.t.editItem(widget.existing!.roleLabel.toLowerCase())
              : context.t.addStaffAccount,
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null) MessageBox(message: _error!),
                if (!_isEdit) ...[
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'doctor',
                        label: Text(context.t.roleName('doctor')),
                        icon: const Icon(Icons.medical_services_outlined),
                      ),
                      ButtonSegment(
                        value: 'receptionist',
                        label: Text(context.t.roleName('receptionist')),
                        icon: const Icon(Icons.support_agent_outlined),
                      ),
                    ],
                    selected: {_role},
                    onSelectionChanged: (s) {
                      setState(() {
                        _role = s.first;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: context.t.fullName,
                    border: const OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: Validators.fullName,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  decoration: InputDecoration(
                    labelText: context.t.email,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final error = Validators.email(v);
                    if (error != null) return error;
                    // The server needs an email or a phone number.
                    if ((v ?? '').trim().isEmpty &&
                        _phone.text.trim().isEmpty) {
                      return context.t.enterEmailOrPhoneStaff;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  decoration: InputDecoration(
                    labelText: context.t.phoneNumber,
                    hintText: '03001234567',
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                if (_isDoctor) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _specialization,
                    decoration: InputDecoration(
                      labelText: context.t.specialization,
                      hintText: context.t.specializationHint,
                      border: const OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) =>
                        Validators.required(v, context.t.enterSpecialization),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _license,
                    decoration: InputDecoration(
                      labelText: context.t.licenceNumber,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        Validators.required(v, context.t.enterLicence),
                  ),
                ],
                if (!_isEdit) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    decoration: InputDecoration(
                      labelText: context.t.firstPassword,
                      helperText: context.t.firstPasswordHelp,
                      border: const OutlineInputBorder(),
                    ),
                    validator: Validators.password,
                  ),
                ],
                const SizedBox(height: 20),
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
                        : Text(
                            _isEdit
                                ? context.t.saveChanges
                                : context.t.createAccountButton,
                          ),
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
