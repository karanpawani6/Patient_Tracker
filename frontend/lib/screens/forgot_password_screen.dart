import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../utils/validators.dart';
import '../widgets/auth_form_layout.dart';

/// Forgot password: a 6-digit code is emailed, then the user sets a new
/// password with it. Accounts without an email (phone only) ask an admin
/// to reset the password instead (Step 8).
class ForgotPasswordScreen extends StatefulWidget {
  /// Filled in from the login screen when the user had typed an email.
  final String? email;
  const ForgotPasswordScreen({super.key, this.email});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  /// false: asking for the email. true: the code was sent, set the password.
  bool _codeSent = false;
  bool _busy = false;
  bool _hidePassword = true;
  String? _error;
  String? _info;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    for (final c in [_email, _code, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<String> Function(ApiService api) action) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final message = await action(context.read<ApiService>());
      if (!mounted) return;
      setState(() {
        _info = message;
        _busy = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _busy = false;
      });
    }
  }

  Future<void> _sendCode() async {
    await _run((api) => api.forgotPassword(_email.text.trim()));
    if (mounted && _error == null) setState(() => _codeSent = true);
  }

  Future<void> _resetPassword() async {
    await _run((api) => api.resetPassword(
          email: _email.text.trim(),
          code: _code.text.trim(),
          newPassword: _password.text,
        ));
    if (mounted && _error == null) setState(() => _done = true);
  }

  Widget _button(String label, VoidCallback onPressed) => FilledButton(
        onPressed: _busy ? null : onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: _busy
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (_done) {
      return AuthFormLayout(
        title: 'Password changed',
        subtitle: 'You can now log in with your new password.',
        children: [
          if (_info != null) MessageBox(message: _info!, isError: false),
          const SizedBox(height: 8),
          _button('Back to log in', () => context.go('/login')),
        ],
      );
    }

    return AuthFormLayout(
      title: 'Forgot password',
      subtitle: _codeSent
          ? 'Enter the 6-digit code from the email and choose a new password.'
          : 'Enter your account email. We will send you a code to reset '
              'your password.',
      children: [
        if (_error != null) MessageBox(message: _error!),
        if (_info != null && _error == null)
          MessageBox(message: _info!, isError: false),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _email,
                  enabled: !_codeSent,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: Validators.email,
                  onFieldSubmitted: (_) => _codeSent ? null : _sendCode(),
                ),
                if (_codeSent) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _code,
                    decoration: const InputDecoration(
                      labelText: '6-digit code',
                      prefixIcon: Icon(Icons.pin_outlined),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    maxLength: 6,
                    validator: (v) => RegExp(r'^[0-9]{6}$').hasMatch((v ?? '').trim())
                        ? null
                        : 'Enter the 6 digits from the email',
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _password,
                    decoration: InputDecoration(
                      labelText: 'New password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _hidePassword ? 'Show password' : 'Hide password',
                        icon: Icon(_hidePassword
                            ? Icons.visibility
                            : Icons.visibility_off),
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                      ),
                    ),
                    obscureText: _hidePassword,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirm,
                    decoration: const InputDecoration(
                      labelText: 'Repeat new password',
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                    obscureText: _hidePassword,
                    validator: (v) =>
                        v != _password.text ? 'The passwords do not match' : null,
                    onFieldSubmitted: (_) => _resetPassword(),
                  ),
                ],
                const SizedBox(height: 24),
                _codeSent
                    ? _button('Change password', _resetPassword)
                    : _button('Send code', _sendCode),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_codeSent)
          TextButton(
            // A new code can be requested once a minute.
            onPressed: _busy
                ? null
                : () => setState(() {
                      _codeSent = false;
                      _info = null;
                      _error = null;
                      _code.clear();
                    }),
            child: const Text("Didn't get it? Send a new code"),
          ),
        TextButton(
          onPressed: _busy ? null : () => context.go('/login'),
          child: const Text('Back to log in'),
        ),
        const SizedBox(height: 8),
        Text(
          'Registered with a phone number only? Ask the hospital admin to '
          'reset your password.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
