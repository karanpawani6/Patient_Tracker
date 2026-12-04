import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../models/patient.dart';
import '../../models/patient_summary.dart';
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
/// - [walkIn] true: a receptionist registers a patient who has no app
///   account (POST /patients, US-12). Nothing is filled in from the
///   receptionist's own account, and a possible duplicate is shown before
///   saving (FR-10).
/// - [walkInPatient] set: a receptionist corrects that walk-in's details
///   (PUT /patients/{id}/details).
///
/// Pops `true` when something was saved; the walk-in modes pop the
/// [PatientSummary] instead, so the caller can show the patient ID.
class ProfileFormScreen extends StatefulWidget {
  final PatientProfile? existing;
  final bool walkIn;
  final PatientSummary? walkInPatient;
  const ProfileFormScreen({
    super.key,
    this.existing,
    this.walkIn = false,
    this.walkInPatient,
  });

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  static const _genders = ['male', 'female', 'other'];
  static const _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
    'unknown',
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

  bool get _isNew => widget.existing == null && widget.walkInPatient == null;

  /// The profile belongs to an account with a login email: that email is
  /// the profile's email and is changed only with a code (Profile > Change
  /// email) or by an admin, so here it is read-only.
  late final bool _emailLocked;

  /// Any receptionist mode: registering or correcting a walk-in.
  bool get _reception => widget.walkIn || widget.walkInPatient != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    final w = widget.walkInPatient;
    // Prefill from the logged-in account only for a patient's own profile.
    final account = _reception ? null : context.read<AuthProvider>().user;
    _fullName = TextEditingController(
      text: w?.fullName ?? p?.fullName ?? account?.fullName,
    );
    _phone = TextEditingController(
      text: _isNew ? account?.phone : (w?.phone ?? p?.phone),
    );
    final loginEmail = _isNew ? account?.email : p?.accountEmail;
    _emailLocked = !_reception && loginEmail != null;
    _email = TextEditingController(
      text: loginEmail ?? (_isNew ? account?.email : (w?.email ?? p?.email)),
    );
    _address = TextEditingController(text: w?.address ?? p?.address);
    _dateOfBirth = w?.dateOfBirth ?? p?.dateOfBirth;
    _gender = w?.gender ?? p?.gender;
    _bloodGroup = w?.bloodGroup ?? p?.bloodGroup;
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
    if (widget.walkIn) {
      await _registerWalkIn(api, body);
      return;
    }
    try {
      final w = widget.walkInPatient;
      if (w != null) {
        final updated = await api.updateWalkIn(w.id, body);
        if (!mounted) return;
        Navigator.of(context).pop(updated);
        return;
      }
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

  /// FR-10: if similar patients exist the backend saves nothing and lists
  /// them. The receptionist checks them and either goes back or confirms.
  Future<void> _registerWalkIn(
    ApiService api,
    Map<String, dynamic> body,
  ) async {
    try {
      PatientSummary created;
      try {
        created = await api.registerWalkIn(body);
      } on DuplicatePatientException catch (dup) {
        if (!mounted) return;
        final registerAnyway = await _confirmDuplicate(dup);
        if (registerAnyway != true) {
          if (mounted) setState(() => _saving = false);
          return;
        }
        created = await api.registerWalkIn(body, confirmDuplicate: true);
      }
      if (!mounted) return;
      Navigator.of(context).pop(created);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _saving = false;
      });
    }
  }

  Future<bool?> _confirmDuplicate(DuplicatePatientException dup) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: Text(dup.message),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t.duplicateWarning),
              const SizedBox(height: 12),
              for (final m in dup.matches)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_outline),
                  title: Text(
                    '${L10n.iso(m.fullName)} (${L10n.iso(m.patientCode)})',
                  ),
                  subtitle: Text(
                    '${m.shortInfo}\n'
                    '${context.t.matches(L10n.iso(m.matchReasons.join(', ')))}',
                  ),
                  isThreeLine: true,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.t.goBack),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.t.registerAnyway),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.walkIn
              ? t.registerWalkInTitle
              : _isNew
              ? t.createYourProfile
              : t.editDetails,
        ),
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
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(widget.walkIn ? t.walkInHelp : t.profileHelp),
                  ),
                if (_error != null) MessageBox(message: _error!),
                TextFormField(
                  controller: _fullName,
                  decoration: InputDecoration(
                    labelText: '${t.fullName} *',
                    border: const OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: Validators.fullName,
                ),
                const SizedBox(height: 16),
                DateField(
                  label: '${t.dateOfBirth} *',
                  value: _dateOfBirth,
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                  onChanged: (d) => setState(() => _dateOfBirth = d),
                  validator: (d) => d == null ? t.enterDob : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  decoration: InputDecoration(
                    labelText: '${t.gender} *',
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final g in _genders)
                      DropdownMenuItem(value: g, child: Text(t.genderName(g))),
                  ],
                  onChanged: (v) => setState(() => _gender = v),
                  validator: (v) => v == null ? t.chooseGender : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _bloodGroup,
                  decoration: InputDecoration(
                    labelText: '${t.bloodGroup} *',
                    helperText: t.bloodGroupHelp,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final b in _bloodGroups)
                      DropdownMenuItem(
                        value: b,
                        child: Text(b == 'unknown' ? t.notKnown : L10n.iso(b)),
                      ),
                  ],
                  onChanged: (v) => setState(() => _bloodGroup = v),
                  validator: (v) => v == null ? t.chooseBloodGroup : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phone,
                  decoration: InputDecoration(
                    labelText: t.phoneNumber,
                    hintText: '03001234567',
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  readOnly: _emailLocked,
                  decoration: InputDecoration(
                    labelText: t.email,
                    border: const OutlineInputBorder(),
                    suffixIcon: _emailLocked
                        ? const Icon(Icons.lock_outline)
                        : null,
                    helperText: _emailLocked ? t.loginEmailLockedHelp : null,
                    helperMaxLines: 3,
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _address,
                  decoration: InputDecoration(
                    labelText: t.address,
                    border: const OutlineInputBorder(),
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
                        : Text(
                            widget.walkIn
                                ? t.registerPatient
                                : _isNew
                                ? t.createProfile
                                : t.saveChanges,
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
