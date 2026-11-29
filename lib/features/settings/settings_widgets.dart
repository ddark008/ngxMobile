import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../domain/models/app_settings.dart';

/// Updates a setting.
void updateSettings(WidgetRef ref, AppSettings Function(AppSettings s) change) =>
    ref.read(settingsProvider.notifier).update(change);

/// A list tile showing the current choice; tapping opens a radio dialog.
class ChoiceTile<T> extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
    this.icon,
    this.enabled = true,
  });

  final String title;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;
  final IconData? icon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final current = options.where((o) => o.$1 == value).map((o) => o.$2).firstOrNull ?? '$value';
    return ListTile(
      enabled: enabled,
      leading: icon == null ? null : Icon(icon),
      title: Text(title),
      subtitle: Text(current),
      onTap: () async {
        final result = await showDialog<T>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(title),
            children: [
              RadioGroup<T>(
                groupValue: value,
                onChanged: (v) => Navigator.pop(context, v),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [for (final (v, label) in options) RadioListTile<T>(value: v, title: Text(label))],
                ),
              ),
            ],
          ),
        );
        if (result != null && result != value) onChanged(result);
      },
    );
  }
}

class SettingsScaffold extends StatelessWidget {
  const SettingsScaffold({super.key, required this.title, required this.children, this.actions});

  final String title;
  final List<Widget> children;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: ListView(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 24),
      children: children,
    ),
  );
}

List<(int, String)> intervalOptions(AppLocalizations l) => [
  (15, l.minutes(15)),
  (30, l.minutes(30)),
  (60, l.hours(1)),
  (180, l.hours(3)),
  (360, l.hours(6)),
  (720, l.hours(12)),
  (1440, l.hours(24)),
];
