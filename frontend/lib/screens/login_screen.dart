import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/api_service.dart';
import '../state/auth_provider.dart';
import '../utils/validators.dart';
import '../widgets/auth_form_layout.dart';

/// Login with an email or a phone number, plus a password (FR-02).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  bool _submitting = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Opens the reset screen, passing the email along if one was typed.
  void _forgotPassword() {
    final typed = _identifier.text.trim();
    context.go(
      Uri(
        path: '/forgot-password',
        queryParameters: typed.contains('@') ? {'email': typed} : null,
      ).toString(),
    );
  }

  Future<void> _submit() async {
    // Run the validators on every field; stop if any fails.
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    auth.clearNotice();
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      // An identifier without "@" is a phone number: remove spaces and dashes
      // so it matches the way the number was saved at registration.
      var identifier = _identifier.text.trim();
      if (!identifier.contains('@')) {
        identifier = Validators.normalizePhone(identifier);
      }
      await auth.login(identifier, _password.text);
      // No navigation needed here: AuthProvider notifies the router, and the
      // router's redirect sends a signed-in user to the home screen.
    } on ApiException catch (e) {
      // Right password, but the email code from signup was never entered:
      // send a fresh code and open the code screen.
      if (e.serverDetail == ApiService.emailNotVerified && mounted) {
        final typed = _identifier.text.trim();
        final password = _password.text;
        setState(() {
          _submitting = false;
        });
        context.go(
          Uri(
            path: '/verify-email',
            queryParameters: {'email': typed, 'resend': '1'},
          ).toString(),
          extra: password,
        );
        return;
      }
      // The message already explains 401 (wrong details), 403 (deactivated)
      // and 423 (locked after five wrong passwords, FR-03).
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // A notice such as "logged out after 15 minutes of inactivity".
    final notice = context.watch<AuthProvider>().notice;

    final t = context.t;
    return AuthFormLayout(
      title: t.appTitle,
      subtitle: t.loginSubtitle,
      children: [
        if (notice != null) MessageBox(message: notice, isError: false),
        if (_error != null) MessageBox(message: _error!),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _identifier,
                decoration: InputDecoration(
                  labelText: t.emailOrPhone,
                  prefixIcon: const Icon(Icons.person_outline),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                validator: (v) => Validators.required(v, t.enterEmailOrPhone),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                decoration: InputDecoration(
                  labelText: t.password,
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: _hidePassword ? t.showPassword : t.hidePassword,
                    icon: Icon(
                      _hidePassword ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                  ),
                ),
                obscureText: _hidePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _submit(),
                validator: (v) => Validators.required(v, t.enterPassword),
              ),
              Align(
                // "End" is the right in English and the left in Urdu.
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _submitting ? null : _forgotPassword,
                  child: Text(t.forgotPasswordLink),
                ),
              ),
              const SizedBox(height: 8),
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
                      : Text(t.logIn),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _submitting ? null : () => context.go('/register'),
          child: Text(t.newHereCreateAccount),
        ),
      ],
    );
  }
}
