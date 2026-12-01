import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/app_settings.dart';

/// Updates a setting.
void updateSettings(WidgetRef ref, AppSettings Function(AppSettings s) change) =>
    ref.read(settingsProvider.notifier).update(change);

/// Colour families for the round icon backgrounds of settings tiles
/// (Material 3 Expressive settings style).
enum SettingsTone {
  blue(Color(0xFF3F6FD8)),
  green(Color(0xFF2E8B57)),
  orange(Color(0xFFD9822B)),
  pink(Color(0xFFC2477F)),
  violet(Color(0xFF7457C9)),
  teal(Color(0xFF1C8C8C)),
  red(Color(0xFFD03B3B)),
  neutral(Color(0xFF6B7280));

  const SettingsTone(this.seed);
  final Color seed;

  static final _cache = <(SettingsTone, Brightness), (Color, Color)>{};

  /// Container and icon colour for [brightness].
  (Color, Color) colors(Brightness brightness) => _cache.putIfAbsent((this, brightness), () {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: this == neutral ? DynamicSchemeVariant.neutral : DynamicSchemeVariant.tonalSpot,
    );
    return (scheme.primaryContainer, scheme.onPrimaryContainer);
  });
}

/// Page background of settings-style lists.
Color settingsBackground(ColorScheme scheme) =>
    scheme.brightness == Brightness.light ? scheme.surfaceContainer : scheme.surface;

/// Background of the grouped tiles.
Color settingsCardColor(ColorScheme scheme) =>
    scheme.brightness == Brightness.light ? scheme.surfaceContainerLowest : scheme.surfaceContainer;

class _GroupTone extends InheritedWidget {
  const _GroupTone({required this.tone, required super.child});

  final SettingsTone tone;

  @override
  bool updateShouldNotify(_GroupTone oldWidget) => tone != oldWidget.tone;
}

/// A round, tinted icon used as leading widget of settings tiles. Without an
/// explicit [tone] it uses the tone of the surrounding [SettingsGroup].
class SettingsIcon extends StatelessWidget {
  const SettingsIcon(this.icon, {super.key, this.tone});

  final IconData icon;
  final SettingsTone? tone;

  @override
  Widget build(BuildContext context) {
    final effective = tone ?? context.dependOnInheritedWidgetOfExactType<_GroupTone>()?.tone ?? SettingsTone.blue;
    final (background, foreground) = effective.colors(Theme.of(context).brightness);
    // ListTile dims the icon colour of disabled tiles (38 % opacity).
    final disabled = (IconTheme.of(context).color?.a ?? 1) < 0.5;
    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(icon, size: 22, color: foreground),
      ),
    );
  }
}

/// A group of tiles drawn as separate rounded cards with small gaps – large
/// corners at the outside, small ones in between (M3 Expressive lists).
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, this.title, required this.children, this.footer, this.tone = SettingsTone.blue});

  final String? title;
  final List<Widget> children;

  /// Explanation below the group.
  final String? footer;
  final SettingsTone tone;

  static const _outer = Radius.circular(24);
  static const _inner = Radius.circular(6);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final last = children.length - 1;
    return _GroupTone(
      tone: tone,
      child: Padding(
        padding: const EdgeInsets.only(bottom: Insets.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, Insets.sm),
                child: Semantics(
                  header: true,
                  child: Text(
                    title!,
                    style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            for (final (i, child) in children.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 2),
                child: Material(
                  color: settingsCardColor(scheme),
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: i == 0 ? _outer : _inner,
                      bottom: i == last ? _outer : _inner,
                    ),
                  ),
                  child: ListTileTheme.merge(
                    shape: const RoundedRectangleBorder(),
                    contentPadding: const EdgeInsets.symmetric(horizontal: Insets.lg, vertical: 2),
                    minVerticalPadding: Insets.md,
                    child: child,
                  ),
                ),
              ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, 0),
                child: Text(footer!, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Short current value shown at the end of a tile ("Dark", "30 min").
class SettingsValue extends StatelessWidget {
  const SettingsValue(this.text, {super.key, this.chevron = true});

  final String text;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.32),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        if (chevron) ...[
          const SizedBox(width: Insets.xs),
          Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
        ],
      ],
    );
  }
}

/// A tile that opens a page or action.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.tone,
    this.onTap,
    this.chevron = true,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Current value shown at the end, before the chevron.
  final String? value;
  final Widget? trailing;
  final SettingsTone? tone;
  final VoidCallback? onTap;
  final bool chevron;
  final bool enabled;

  @override
  Widget build(BuildContext context) => ListTile(
    enabled: enabled,
    leading: SettingsIcon(icon, tone: tone),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!, maxLines: 2, overflow: TextOverflow.ellipsis),
    trailing:
        trailing ??
        (value != null
            ? SettingsValue(value!, chevron: chevron)
            : chevron
            ? Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant)
            : null),
    onTap: onTap,
  );
}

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
