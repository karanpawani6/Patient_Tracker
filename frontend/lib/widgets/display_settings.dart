import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/api_service.dart';
import '../state/settings_provider.dart';

/// Language and text size controls (NFR-13, NFR-14), on the Profile page.
/// Changes apply at once and are saved (SettingsProvider).
class DisplaySettings extends StatelessWidget {
  const DisplaySettings({super.key});

  Future<void> _run(
    BuildContext context,
    Future<void> Function() change,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await change();
    } on ApiException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(L10n.current.savedOnDeviceOnly(e.message))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);
    final t = context.t;
    final sizeNames = [
      t.sizeSmall,
      t.sizeNormal,
      t.sizeLarge,
      t.sizeLarger,
      t.sizeLargest,
    ];
    final index = SettingsProvider.textScales.indexOf(settings.textScale);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.language, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            const LanguageSwitch(),
            const SizedBox(height: 24),
            Text(t.textSize, style: theme.textTheme.titleMedium),
            Slider(
              value: index.toDouble(),
              min: 0,
              max: (SettingsProvider.textScales.length - 1).toDouble(),
              divisions: SettingsProvider.textScales.length - 1,
              label: sizeNames[index],
              semanticFormatterCallback: (v) => sizeNames[v.round()],
              // While dragging: preview only. When let go: save.
              onChanged: (v) => settings.setTextScale(
                SettingsProvider.textScales[v.round()],
                save: false,
              ),
              onChangeEnd: (v) => _run(
                context,
                () => settings.setTextScale(
                  SettingsProvider.textScales[v.round()],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('A', style: theme.textTheme.bodySmall),
                Text(sizeNames[index], style: theme.textTheme.labelLarge),
                Text('A', style: theme.textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(t.textPreview),
            ),
          ],
        ),
      ),
    );
  }
}

/// English / اردو. Each language is written in its own script, so anyone
/// can find theirs whatever the app is showing now.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'en', label: Text('English')),
        ButtonSegment(value: 'ur', label: Text('اردو')),
      ],
      selected: {settings.language},
      onSelectionChanged: (choice) async {
        try {
          await settings.setLanguage(choice.first);
        } on ApiException catch (e) {
          messenger.showSnackBar(
            SnackBar(content: Text(L10n.current.savedOnDeviceOnly(e.message))),
          );
        }
      },
    );
  }
}
