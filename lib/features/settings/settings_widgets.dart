import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/app_settings.dart';
import '../../shared/widgets/expressive_list.dart';

export '../../shared/widgets/expressive_list.dart';

/// Updates a setting.
void updateSettings(WidgetRef ref, AppSettings Function(AppSettings s) change) =>
    ref.read(settingsProvider.notifier).update(change);

/// A tile showing the current choice at its end; tapping opens a radio dialog.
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
      leading: icon == null ? null : SettingsIcon(icon!),
      title: Text(title),
      trailing: SettingsValue(current),
      onTap: () async {
        final result = await showDialog<(T,)>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(title),
            children: [
              RadioGroup<(T,)>(
                groupValue: (value,),
                onChanged: (v) => Navigator.pop(context, v),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [for (final (v, label) in options) RadioListTile<(T,)>(value: (v,), title: Text(label))],
                ),
              ),
            ],
          ),
        );
        if (result != null && result.$1 != value) onChanged(result.$1);
      },
    );
  }
}

/// Settings page with a large title that collapses while scrolling and a
/// padded list of [SettingsGroup]s.
class SettingsScaffold extends StatelessWidget {
  const SettingsScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actions,
    this.floatingActionButton,
    this.bottomPadding = 24,
  });

  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = settingsBackground(scheme);
    return Scaffold(
      backgroundColor: background,
      floatingActionButton: floatingActionButton,
      body: CustomScrollView(
        slivers: [
          // The app-wide title style (titleLarge) would also be used for the
          // expanded title; without it the large app bar uses its own
          // headline style when expanded and titleLarge when collapsed.
          AppBarTheme(
            data: AppBarThemeData(
              backgroundColor: background,
              scrolledUnderElevation: 0,
              centerTitle: false,
              systemOverlayStyle: Theme.of(context).appBarTheme.systemOverlayStyle,
            ),
            child: SliverAppBar.large(title: Text(title), actions: actions),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              Insets.md,
              Insets.xs,
              Insets.md,
              MediaQuery.paddingOf(context).bottom + bottomPadding,
            ),
            sliver: SliverList.list(children: children),
          ),
        ],
      ),
    );
  }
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
