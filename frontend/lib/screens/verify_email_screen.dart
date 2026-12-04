import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/api_service.dart';
import '../state/auth_provider.dart';
import '../utils/validators.dart';
import '../widgets/auth_form_layout.dart';

/// Email verification on signup (added by request, not in the SRS).
///
/// After registering with an email, the server emails a 6-digit code that
/// is valid for 10 minutes; the account cannot log in until it is entered
/// here. "Resend code" asks for a new one (the server allows one a minute,
/// so the button waits 60 seconds). Opened from the register screen, and
/// from the login screen when an unverified account tries to log in.
class VerifyEmailScreen extends StatefulWidget {
  final String email;

  /// The password just typed, kept in memory only, so the user is logged
  /// in straight after verifying. Null: they are sent to the login screen.
  final String? password;

  /// From the login screen: the first code has probably expired, so a new
  /// one is sent when the screen opens.
  final bool sendCodeFirst;

  const VerifyEmailScreen({
    super.key,
    required this.email,
    this.password,
    this.sendCodeFirst = false,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const _resendWait = 60;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;
  final _code = TextEditingController();

  bool _busy = false;
  bool _done = false;
  String? _error;
  String? _info;

  /// Seconds until "Resend code" can be pressed again.
  int _wait = _resendWait;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // A phone number typed on the login screen is not an email: leave the
    // box empty for the user to fill in.
    _email = TextEditingController(
      text: Validators.looksLikeEmail(widget.email) ? widget.email : '',
    );
    if (widget.sendCodeFirst) {
      // From the login screen. Without an email we wait for the user to
      // type it and press "Resend code".
      _wait = 0;
      if (_email.text.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _resend());
      }
    } else {
      _startTimer(); // a code was just sent by /auth/register
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  /// Counts down from 60. The callers redraw the screen themselves.
  void _startTimer() {
    _timer?.cancel();
    _wait = _resendWait;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _wait--;
      });
      if (_wait <= 0) timer.cancel();
    });
  }

  Future<void> _resend() async {
    if (_email.text.trim().isEmpty || Validators.email(_email.text) != null) {
      _formKey.currentState?.validate();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final message = await context.read<ApiService>().resendVerification(
        _email.text.trim(),
      );
      if (!mounted) return;
      _code.clear();
      setState(() {
        _info = L10n.server(message);
        _busy = false;
        _startTimer();
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _busy = false;
      });
    }
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final email = _email.text.trim();
    final api = context.read<ApiService>();
    final auth = widget.password == null ? null : context.read<AuthProvider>();
    try {
      final message = await api.verifyEmail(
        email: email,
        code: _code.text.trim(),
      );
      final password = widget.password;
      if (auth != null && password != null) {
        // Logged in: the router moves on to the home screen by itself.
        await auth.login(email, password);
        return;
      }
      if (!mounted) return;
      setState(() {
        _info = L10n.server(message);
        _done = true;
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

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (_done) {
      return AuthFormLayout(
        title: t.emailVerifiedTitle,
        subtitle: _info ?? '',
        children: [
          FilledButton(
            onPressed: () => context.go('/login'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(t.backToLogIn),
            ),
          ),
        ],
      );
    }

    final email = _email.text.trim();
    return AuthFormLayout(
      title: t.verifyEmailTitle,
      subtitle: t.verifyEmailSubtitle(
        L10n.iso(email.isEmpty ? t.email.toLowerCase() : email),
      ),
      children: [
        if (_error != null) MessageBox(message: _error!),
        if (_info != null && _error == null)
          MessageBox(message: _info!, isError: false),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _email,
                decoration: InputDecoration(
                  labelText: t.email,
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? t.valEmail : Validators.email(v),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _code,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: t.sixDigitCode,
                  prefixIcon: const Icon(Icons.pin_outlined),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: 6,
                validator: (v) =>
                    RegExp(r'^[0-9]{6}$').hasMatch((v ?? '').trim())
                    ? null
                    : t.enterSixDigits,
                onFieldSubmitted: (_) => _verify(),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _busy ? null : _verify,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(t.verifyButton),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _busy || _wait > 0 ? null : _resend,
          child: Text(_wait > 0 ? t.resendCodeIn(_wait) : t.resendCode),
        ),
        TextButton(
          onPressed: _busy ? null : () => context.go('/login'),
          child: Text(t.backToLogIn),
        ),
      ],
    );
  }
}
