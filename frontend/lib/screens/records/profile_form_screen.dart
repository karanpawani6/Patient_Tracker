import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/patient.dart';
import '../../services/api_service.dart';
import '../../state/auth_provider.dart';
import '../../utils/dates.dart';
import '../../utils/validators.dart';
import '../../widgets/auth_form_layout.dart' show MessageBox;
import '../../widgets/date_field.dart';

/// Create or edit a patient's personal details (FR-05).
///
/// - [existing] null: a patient is creating their own profile
///   (POST /patients/me). Name, email and phone start from their account,
///   so a first-time user has less to type (NFR-09).
/// - [existing] set: editing that profile (PUT /patients/{id}).
///
/// Pops `true` when something was saved.
class ProfileFormScreen extends StatefulWidget {
  final PatientProfile? existing;
  const ProfileFormScreen({super.key, this.existing});

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  static const _genders = {'male': 'Male', 'female': 'Female', 'other': 'Other'};
  static const _bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', 'unknown',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullName;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _address;
  DateTime? _dateOfBirth;
  String? _gender;
  String? _bloodGroup;

  bool _saving = false;
  String? _error;

  bool get _isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    final account = context.read<AuthProvider>().user;
    _fullName = TextEditingController(text: p?.fullName ?? account?.fullName);
    _phone = TextEditingController(text: _isNew ? account?.phone : p?.phone);
    _email = TextEditingController(text: _isNew ? account?.email : p?.email);
    _address = TextEditingController(text: p?.address);
    _dateOfBirth = p?.dateOfBirth;
    _gender = p?.gender;
    _bloodGroup = p?.bloodGroup;
  }

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    super.dispose();
  }

  /// Empty boxes are sent as null, so optional fields are cleared properly.
  String? _orNull(String text) => text.trim().isEmpty ? null : text.trim();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final body = {
      'full_name': _fullName.text.trim(),
      'date_of_birth': Dates.toApi(_dateOfBirth!),
      'gender': _gender,
      'blood_group': _bloodGroup,
      'phone': _orNull(Validators.normalizePhone(_phone.text)),
      'email': _orNull(_email.text),
      'address': _orNull(_address.text),
    };

    setState(() {
      _saving = true;
      _error = null;
    });

    final api = context.read<ApiService>();
    try {
      if (_isNew) {
        await api.createMyProfile(body);
      } else {
        await api.updateProfile(widget.existing!.id, body);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'Create your profile' : 'Edit details'),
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
                if (_isNew)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text(
                      'Fields marked * are required. Your doctor will see '
                      'these details before your visit.',
                    ),
                  ),
                if (_error != null) MessageBox(message: _error!),
                TextFormField(
                  controller: _fullName,
                  decoration: const InputDecoration(
                    labelText: 'Full name *',
                    border: OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: Validators.fullName,
                ),
                const SizedBox(height: 16),
                DateField(
                  label: 'Date of birth *',
                  value: _dateOfBirth,
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                  onChanged: (d) => setState(() => _dateOfBirth = d),
                  validator: (d) =>
                      d == null ? 'Enter your date of birth' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  decoration: const InputDecoration(
                    labelText: 'Gender *',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final g in _genders.entries)
                      DropdownMenuItem(value: g.key, child: Text(g.value)),
                  ],
                  onChanged: (v) => setState(() => _gender = v),
                  validator: (v) => v == null ? 'Choose a gender' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _bloodGroup,
                  decoration: const InputDecoration(
                    labelText: 'Blood group *',
                    helperText: 'Choose "Not known" if you are not sure',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final b in _bloodGroups)
                      DropdownMenuItem(
                        value: b,
                        child: Text(b == 'unknown' ? 'Not known' : b),
                      ),
                  ],
                  onChanged: (v) => setState(() => _bloodGroup = v),
                  validator: (v) => v == null ? 'Choose a blood group' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    hintText: '03001234567',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _address,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    border: OutlineInputBorder(),
                  ),
                  minLines: 2,
                  maxLines: 4,
                  maxLength: 2000,
                ),
                const SizedBox(height: 16),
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
                        : Text(_isNew ? 'Create profile' : 'Save changes'),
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
