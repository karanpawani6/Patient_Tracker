import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../services/api_service.dart';
import '../../widgets/auth_form_layout.dart' show MessageBox;

/// Upload an old report or prescription (US-03, FR-07).
///
/// The user picks a JPG, PNG or PDF of at most 5 MB and gives it a title.
/// The app checks type and size first so the user gets a quick answer, but
/// the backend checks again: the app's checks are for convenience, the
/// server's checks are the ones that protect the system.
/// Pops `true` when a report was uploaded.
class ReportUploadScreen extends StatefulWidget {
  final int patientId;
  const ReportUploadScreen({super.key, required this.patientId});

  @override
  State<ReportUploadScreen> createState() => _ReportUploadScreenState();
}

class _ReportUploadScreenState extends State<ReportUploadScreen> {
  static const _maxBytes = 5 * 1024 * 1024; // FR-07, same as the backend
  static const _allowed = ['jpg', 'jpeg', 'png', 'pdf'];

  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();

  String? _fileName;
  Uint8List? _bytes;
  bool _picking = false;
  double? _progress; // null when not uploading
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    setState(() {
      _picking = true;
      _error = null;
    });
    try {
      // Opens the browser's file dialog on web, the file manager on Android.
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: _allowed,
      );
      if (file == null) return; // the user cancelled

      if (!_allowed.contains(file.extension?.toLowerCase())) {
        setState(() => _error = L10n.current.errFileType);
        return;
      }
      // Check the size before reading, so a huge file is never loaded.
      final size = file.lengthSync() ?? await file.length() ?? 0;
      if (size > _maxBytes) {
        setState(() => _error = L10n.current.errFileTooBig);
        return;
      }
      final bytes = await file.readAsBytes();

      setState(() {
        _fileName = file.name;
        _bytes = bytes;
        // Suggest the file name (without ".pdf") as the title.
        if (_title.text.trim().isEmpty) {
          final dot = file.name.lastIndexOf('.');
          _title.text = dot > 0 ? file.name.substring(0, dot) : file.name;
        }
      });
    } catch (_) {
      setState(() => _error = L10n.current.fileOpenFailed);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _upload() async {
    if (_bytes == null) {
      setState(() => _error = L10n.current.chooseFileFirst);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _progress = 0;
      _error = null;
    });
    try {
      await context.read<ApiService>().uploadReport(
        widget.patientId,
        title: _title.text.trim(),
        bytes: _bytes!,
        fileName: _fileName!,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _progress = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.t;
    final uploading = _progress != null;
    final size = _bytes == null
        ? ''
        : _bytes!.length < 1024 * 1024
        ? '${(_bytes!.length / 1024).ceil()} KB'
        : '${(_bytes!.length / (1024 * 1024)).toStringAsFixed(1)} MB';

    return Scaffold(
      appBar: AppBar(title: Text(t.uploadReport)),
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
                Text(t.uploadHelp, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 16),

                // The chosen file, or a button to choose one.
                OutlinedButton.icon(
                  onPressed: _picking || uploading ? null : _pickFile,
                  icon: Icon(
                    _bytes == null
                        ? Icons.attach_file
                        : Icons.check_circle_outline,
                  ),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _bytes == null
                          ? t.chooseFile
                          : t.fileTapToChange(
                              L10n.iso(_fileName),
                              L10n.iso(size),
                            ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _title,
                  enabled: !uploading,
                  decoration: InputDecoration(
                    labelText: '${t.titleField} *',
                    hintText: t.titleHint,
                    border: const OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 200,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? t.enterTitle : null,
                ),
                const SizedBox(height: 16),

                if (uploading) ...[
                  LinearProgressIndicator(value: _progress),
                  const SizedBox(height: 8),
                  Text(t.uploadingPercent((_progress! * 100).round())),
                  const SizedBox(height: 16),
                ],

                FilledButton.icon(
                  onPressed: uploading || _picking ? null : _upload,
                  icon: const Icon(Icons.upload_file),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(t.upload),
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
