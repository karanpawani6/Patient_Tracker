import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../utils/validators.dart';

/// The admin types a new password for someone (staff, patient or
/// caregiver). It also unlocks an account locked after wrong passwords.
/// [save] sends it to the server. Returns true when saved.
Future<bool> showPasswordDialog(
  BuildContext context, {
  required String name,
  required Future<void> Function(String password) save,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _PasswordDialog(name: name, save: save),
  );
  return saved == true;
}

class _PasswordDialog extends StatefulWidget {
  final String name;
  final Future<void> Function(String password) save;
  const _PasswordDialog({required this.name, required this.save});

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.save(_password.text);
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
    return AlertDialog(
      title: Text('New password for ${widget.name}'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _password,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'New password',
                helperText: 'At least 8 characters. Also unlocks the account.',
                border: OutlineInputBorder(),
              ),
              validator: Validators.password,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Set password'),
        ),
      ],
    );
  }
}
