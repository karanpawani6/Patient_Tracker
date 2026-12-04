import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/api_service.dart';
import '../../state/auth_provider.dart';
import '../../utils/validators.dart';

/// An email is required here (Validators.email allows an empty box).
String? _requiredEmail(String? v) =>
    (v ?? '').trim().isEmpty ? L10n.current.valEmail : Validators.email(v);

/// Changing the login email (added by request, not in the SRS).
///
/// Step 1: the new email and the current password (proves it is the
/// owner). Step 2: the 6-digit code the server sent to the new address,
/// valid for 10 minutes, with "Resend code" after a minute. Only then do
/// the login email and the patient profile's email change; the old
/// address gets a notice. Patients and caregivers only.
class ChangeEmailDialog extends StatefulWidget {
  const ChangeEmailDialog({super.key});

  @override
  State<ChangeEmailDialog> createState() => _ChangeEmailDialogState();
}

class _ChangeEmailDialogState extends State<ChangeEmailDialog> {
  static const _resendWait = 60;

  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();

  bool _codeSent = false;
  bool _busy = false;
  bool _hidePassword = true;
  String? _error;
  String? _info;
  int _wait = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in [_email, _password, _code]) {
      c.dispose();
    }
    super.dispose();
  }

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

  Future<void> _sendCode() async {
    if (!_codeSent && !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final message = await context.read<ApiService>().requestEmailChange(
        newEmail: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      _code.clear();
      setState(() {
        _info = L10n.server(message);
        _codeSent = true;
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

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final t = context.t;
    try {
      final user = await context.read<ApiService>().confirmEmailChange(
        _code.text.trim(),
      );
      auth.updateUser(user);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(t.loginEmailChanged(L10n.iso(user.email)))),
      );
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
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(t.changeLoginEmail),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_codeSent ? (_info ?? '') : t.changeLoginEmailHelp),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  enabled: !_codeSent,
                  decoration: InputDecoration(
                    labelText: t.newEmail,
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: _requiredEmail,
                ),
                if (!_codeSent) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _password,
                    obscureText: _hidePassword,
                    decoration: InputDecoration(
                      labelText: t.currentPassword,
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _hidePassword
                            ? t.showPassword
                            : t.hidePassword,
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () => setState(() {
                          _hidePassword = !_hidePassword;
                        }),
                      ),
                    ),
                    validator: (v) => Validators.required(v, t.enterPassword),
                    onFieldSubmitted: (_) => _sendCode(),
                  ),
                ] else ...[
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
                    onFieldSubmitted: (_) => _confirm(),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: _busy || _wait > 0 ? null : _sendCode,
                      child: Text(
                        _wait > 0 ? t.resendCodeIn(_wait) : t.resendCode,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : (_codeSent ? _confirm : _sendCode),
          child: Text(_codeSent ? t.verifyButton : t.sendCode),
        ),
      ],
    );
  }
}

/// Changing the login phone: the new number and the current password.
/// No code (there is no SMS service). The patient profile's phone changes
/// with it.
class ChangePhoneDialog extends StatefulWidget {
  const ChangePhoneDialog({super.key});

  @override
  State<ChangePhoneDialog> createState() => _ChangePhoneDialogState();
}

class _ChangePhoneDialogState extends State<ChangePhoneDialog> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final t = context.t;
    try {
      final user = await context.read<ApiService>().changePhone(
        newPhone: Validators.normalizePhone(_phone.text),
        password: _password.text,
      );
      auth.updateUser(user);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(t.loginPhoneChanged(L10n.iso(user.phone)))),
      );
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
    return AlertDialog(
      title: Text(t.changeLoginPhone),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.changeLoginPhoneHelp),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _phone,
                decoration: InputDecoration(
                  labelText: t.phoneNumber,
                  hintText: '03001234567',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) => Validators.normalizePhone(v ?? '').isEmpty
                    ? L10n.current.valPhone(0)
                    : Validators.phone(v),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: t.currentPassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => Validators.required(v, t.enterPassword),
                onFieldSubmitted: (_) => _save(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(t.cancel),
        ),
        FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
      ],
    );
  }
}

/// Admin: a new login email for a patient or caregiver who lost the old
/// address. No code; the old address is told. Pops true when saved.
Future<bool> showAdminEmailDialog(
  BuildContext context, {
  required int userId,
  required String name,
  String? current,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) =>
        _AdminEmailDialog(userId: userId, name: name, current: current),
  );
  return saved == true;
}

class _AdminEmailDialog extends StatefulWidget {
  final int userId;
  final String name;
  final String? current;
  const _AdminEmailDialog({
    required this.userId,
    required this.name,
    this.current,
  });

  @override
  State<_AdminEmailDialog> createState() => _AdminEmailDialogState();
}

class _AdminEmailDialogState extends State<_AdminEmailDialog> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<ApiService>().setAccountEmail(
        widget.userId,
        _email.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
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
    return AlertDialog(
      title: Text(t.changeLoginEmail),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t.adminChangeEmailHelp(
                  L10n.iso(widget.name),
                  L10n.iso(widget.current ?? t.notProvided),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: t.newEmail,
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: _requiredEmail,
                onFieldSubmitted: (_) => _save(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: Text(t.cancel),
        ),
        FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
      ],
    );
  }
}
