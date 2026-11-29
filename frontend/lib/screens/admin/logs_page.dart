import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';
import '../../l10n/l10n.dart';
import '../../models/log_entry.dart';
import '../../services/api_service.dart';
import '../../utils/dates.dart';

/// The admin's Logs tab (FR-26, US-21): who opened or changed which record,
/// and when, newest first. Filter by user or patient by typing, or tap a
/// row and choose "Only this user" / "Only this patient". Refused attempts
/// (red) can be shown on their own, to spot misuse.
class LogsPage extends StatefulWidget {
  const LogsPage({super.key});

  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> {
  static const _pageSize = 100;

  final _userText = TextEditingController();
  final _patientText = TextEditingController();
  Timer? _debounce;

  LogFilter _filter = const LogFilter();
  final List<LogEntry> _entries = [];
  bool _loading = false;
  bool _hasMore = true;
  String? _error;

  /// Counts the loads, so an older answer that arrives late (after the
  /// filter changed) is thrown away instead of mixed in.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _userText.dispose();
    _patientText.dispose();
    super.dispose();
  }

  void _setFilter(LogFilter filter) {
    _filter = filter;
    _loadFirst();
  }

  LogFilter _withTexts({
    int? userId,
    String? userLabel,
    int? patientId,
    String? patientLabel,
    bool? onlyDenied,
    bool clearUser = false,
    bool clearPatient = false,
  }) => LogFilter(
    userId: clearUser ? null : (userId ?? _filter.userId),
    userLabel: clearUser ? null : (userLabel ?? _filter.userLabel),
    patientId: clearPatient ? null : (patientId ?? _filter.patientId),
    patientLabel: clearPatient ? null : (patientLabel ?? _filter.patientLabel),
    userText: _userText.text,
    patientText: _patientText.text,
    onlyDenied: onlyDenied ?? _filter.onlyDenied,
  );

  void _onTextChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _setFilter(_withTexts()),
    );
  }

  Future<void> _loadFirst() async {
    setState(() {
      _entries.clear();
      _hasMore = true;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await context.read<ApiService>().getLogs(
        _filter,
        beforeId: _entries.isEmpty ? null : _entries.last.id,
        limit: _pageSize,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _entries.addAll(page);
        _hasMore = page.length == _pageSize;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _showEntry(LogEntry e) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => _EntrySheet(e),
    );
    if (!mounted) return;
    if (choice == 'user') {
      _userText.clear();
      _setFilter(_withTexts(userId: e.userId, userLabel: e.who));
    } else if (choice == 'patient' && e.patientId != null) {
      _patientText.clear();
      _setFilter(
        _withTexts(patientId: e.patientId, patientLabel: e.patientLabel),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 280,
                    child: TextField(
                      controller: _userText,
                      onChanged: _onTextChanged,
                      decoration: InputDecoration(
                        labelText: context.t.logUser,
                        hintText: context.t.logUserHint,
                        prefixIcon: const Icon(Icons.person_search_outlined),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 280,
                    child: TextField(
                      controller: _patientText,
                      onChanged: _onTextChanged,
                      decoration: InputDecoration(
                        labelText: context.t.logPatient,
                        hintText: context.t.logPatientHint,
                        prefixIcon: const Icon(Icons.folder_shared_outlined),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    FilterChip(
                      avatar: const Icon(Icons.block, size: 18),
                      label: Text(context.t.onlyRefused),
                      selected: _filter.onlyDenied,
                      onSelected: (v) => _setFilter(_withTexts(onlyDenied: v)),
                    ),
                    if (_filter.userId != null)
                      InputChip(
                        avatar: const Icon(Icons.person_outline, size: 18),
                        label: Text(
                          context.t.userChip(_filter.userLabel ?? ''),
                        ),
                        onDeleted: () =>
                            _setFilter(_withTexts(clearUser: true)),
                      ),
                    if (_filter.patientId != null)
                      InputChip(
                        avatar: const Icon(
                          Icons.folder_shared_outlined,
                          size: 18,
                        ),
                        label: Text(
                          context.t.patientChip(_filter.patientLabel ?? ''),
                        ),
                        onDeleted: () =>
                            _setFilter(_withTexts(clearPatient: true)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            Expanded(
              child: _entries.isEmpty
                  ? Center(
                      child: _loading
                          ? const CircularProgressIndicator()
                          : Text(_error ?? context.t.noLogMatch),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: _entries.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        if (i == _entries.length) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: _loading
                                  ? const CircularProgressIndicator()
                                  : _error != null
                                  ? Text(
                                      _error!,
                                      style: TextStyle(
                                        color: theme.colorScheme.error,
                                      ),
                                    )
                                  : _hasMore
                                  ? OutlinedButton(
                                      onPressed: _loadMore,
                                      child: Text(context.t.loadMore),
                                    )
                                  : Text(
                                      context.t.endOfLog,
                                      style: TextStyle(
                                        color: theme.colorScheme.outline,
                                      ),
                                    ),
                            ),
                          );
                        }
                        final e = _entries[i];
                        return _LogTile(e, onTap: () => _showEntry(e));
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

(IconData, Color) _iconFor(String kind, ColorScheme colors) => switch (kind) {
  'add' || 'create' || 'upload' => (Icons.add_circle_outline, colors.primary),
  'edit' || 'update' => (Icons.edit_outlined, colors.tertiary),
  'archive' => (Icons.remove_circle_outline, colors.error),
  'access' => (Icons.family_restroom_outlined, colors.secondary),
  'denied' => (Icons.block, colors.error),
  'admin' => (Icons.admin_panel_settings_outlined, colors.secondary),
  _ => (Icons.visibility_outlined, colors.outline),
};

class _LogTile extends StatelessWidget {
  final LogEntry e;
  final VoidCallback onTap;
  const _LogTile(this.e, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, color) = _iconFor(e.kind, theme.colorScheme);
    return ListTile(
      tileColor: tileColor(context),
      shape: tileShape(context),
      onTap: onTap,
      leading: Icon(icon, color: color),
      // "Test Doctor (Doctor) opened the record"
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: L10n.iso(e.userName),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(
              text: ' (${context.t.roleName(e.userRole)})',
              style: TextStyle(color: theme.colorScheme.outline),
            ),
            TextSpan(
              text: ' ${e.sentence}',
              style: e.isDenied
                  ? TextStyle(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.w600,
                    )
                  : null,
            ),
          ],
        ),
      ),
      subtitle: Text(
        [
          [?e.patientLabel, Dates.displayDateTime(e.createdAt)].join(' · '),
          ?e.details,
        ].join('\n'),
      ),
    );
  }
}

/// Everything about one log row, with the two filter shortcuts.
class _EntrySheet extends StatelessWidget {
  final LogEntry e;
  const _EntrySheet(this.e);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget row(String label, String? value) => value == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 90,
                  child: Text(
                    label,
                    style: TextStyle(color: theme.colorScheme.outline),
                  ),
                ),
                Expanded(child: SelectableText(value)),
              ],
            ),
          );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            row(context.t.logWhen, Dates.displayDateTime(e.createdAt)),
            row(context.t.logWho, e.who),
            row(context.t.logWhat, e.sentence),
            row(context.t.logPatient, e.patientLabel),
            row(context.t.logDetails, e.details),
            row(context.t.logIp, e.ipAddress),
            row(context.t.logCode, e.action),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, 'user'),
                  icon: const Icon(Icons.person_outline),
                  label: Text(context.t.onlyThisUser),
                ),
                if (e.patientId != null)
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context, 'patient'),
                    icon: const Icon(Icons.folder_shared_outlined),
                    label: Text(context.t.onlyThisPatient),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
