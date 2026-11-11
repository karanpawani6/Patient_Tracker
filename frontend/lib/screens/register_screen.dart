import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../state/auth_provider.dart';
import '../utils/validators.dart';
import '../widgets/auth_form_layout.dart';

/// Self-registration for patients and caregivers only (FR-01).
/// Doctors and receptionists are created by an admin (FR-23), so those
/// roles are not offered here, and the backend rejects them as well.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  // One box for either an email or a phone number, the same as on the
  // login screen. We work out which one it is from the "@".
  final _contact = TextEditingController();
  // Optional second box: a phone number to go with an email.
  final _extraPhone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  String _role = 'patient';
  bool _submitting = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _fullName.dispose();
    _contact.dispose();
    _extraPhone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Decide whether the user typed an email or a phone number. The backend
    // has two separate fields, so we fill one and send null for the other.
    final contact = _contact.text.trim();
    final isEmail = Validators.looksLikeEmail(contact);
    final email = isEmail ? contact : '';
    // The phone comes from the first box if that held a phone number,
    // otherwise from the optional second box (which may be empty).
    final phone = Validators.normalizePhone(
      isEmail ? _extraPhone.text : contact,
    );

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await context.read<AuthProvider>().register(
            fullName: _fullName.text.trim(),
            // Send null, not an empty string, for a field left blank.
            email: email.isEmpty ? null : email,
            phone: phone.isEmpty ? null : phone,
            password: _password.text,
            role: _role,
          );
      // Success: the user is now logged in and the router shows the home screen.
    } on ApiException catch (e) {
      // 409 = email or phone already registered; 422 = invalid details.
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      title: 'Create an account',
      subtitle: 'For patients and caregivers',
      children: [
        if (_error != null) MessageBox(message: _error!),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'patient',
                    label: Text('Patient'),
                    icon: Icon(Icons.personal_injury_outlined),
                  ),
                  ButtonSegment(
                    value: 'caregiver',
                    label: Text('Caregiver'),
                    icon: Icon(Icons.volunteer_activism_outlined),
                  ),
                ],
                selected: {_role},
                onSelectionChanged: (selection) =>
                    setState(() => _role = selection.first),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fullName,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: Validators.fullName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contact,
                decoration: const InputDecoration(
                  labelText: 'Email or phone number',
                  helperText: 'You will use this to log in',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: Validators.emailOrPhone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _extraPhone,
                decoration: const InputDecoration(
                  labelText: 'Phone number (optional)',
                  hintText: '03001234567',
                  helperText: 'Add a phone number as well as your email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  final extra = Validators.normalizePhone(value ?? '');
                  if (extra.isEmpty) return null; // optional
                  final first = _contact.text.trim();
                  // If the first box already holds a phone number, a second
                  // one here would be ambiguous: an account has one phone.
                  if (first.isNotEmpty &&
                      !Validators.looksLikeEmail(first) &&
                      Validators.normalizePhone(first) != extra) {
                    return 'You already entered a phone number above. '
                        'Leave this empty.';
                  }
                  return Validators.phone(value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                decoration: InputDecoration(
                  labelText: 'Password',
                  helperText: 'At least 8 characters',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: _hidePassword ? 'Show password' : 'Hide password',
                    icon: Icon(
                      _hidePassword ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                  ),
                ),
                obscureText: _hidePassword,
                textInputAction: TextInputAction.next,
                validator: Validators.password,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirm,
                decoration: const InputDecoration(
                  labelText: 'Confirm password',
                  border: OutlineInputBorder(),
                ),
                obscureText: _hidePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: (v) =>
                    v == _password.text ? null : 'Passwords do not match',
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create account'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _submitting ? null : () => context.go('/login'),
          child: const Text('Already have an account? Log in'),
        ),
      ],
    );
  }
}
