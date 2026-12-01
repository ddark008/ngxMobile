import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/app_settings.dart';
import 'settings_widgets.dart';

final _dynamicColorSupportedProvider = FutureProvider<bool>((ref) async {
  if (defaultTargetPlatform != TargetPlatform.android) return false;
  try {
    return await DynamicColorPlugin.getCorePalette() != null;
  } catch (_) {
    return false;
  }
});

class AppearanceSettingsPage extends ConsumerWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider);
    final dynamicSupported = ref.watch(_dynamicColorSupportedProvider).value ?? false;
    final scheme = Theme.of(context).colorScheme;

    return SettingsScaffold(
      title: l.appearance,
      children: [
        SettingsGroup(
          title: l.theme,
          tone: SettingsTone.violet,
          children: [
            Padding(
              padding: const EdgeInsets.all(Insets.lg),
              child: SegmentedButton<AppThemeMode>(
                segments: [
                  ButtonSegment(
                    value: AppThemeMode.system,
                    label: Text(l.themeSystem),
                    icon: const Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.light,
                    label: Text(l.themeLight),
                    icon: const Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.dark,
                    label: Text(l.themeDark),
                    icon: const Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: {s.themeMode},
                onSelectionChanged: (v) => updateSettings(ref, (x) => x.copyWith(themeMode: v.first)),
              ),
            ),
            SwitchListTile(
              secondary: const SettingsIcon(Icons.wallpaper_outlined),
              title: Text(l.dynamicColor),
              subtitle: Text(dynamicSupported ? l.dynamicColorSubtitle : l.dynamicColorUnsupported),
              value: s.dynamicColor && dynamicSupported,
              onChanged: dynamicSupported ? (v) => updateSettings(ref, (x) => x.copyWith(dynamicColor: v)) : null,
            ),
            ListTile(
              enabled: !(s.dynamicColor && dynamicSupported),
              leading: const SettingsIcon(Icons.color_lens_outlined),
              title: Text(l.accentColor),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: Insets.sm),
                child: Wrap(
                  spacing: Insets.sm,
                  runSpacing: Insets.sm,
                  children: [
                    for (final c in accentColors)
                      Semantics(
                        button: true,
                        selected: s.accentColor == c.toARGB32(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: s.dynamicColor && dynamicSupported
                              ? null
                              : () => updateSettings(ref, (x) => x.copyWith(accentColor: c.toARGB32())),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: s.accentColor == c.toARGB32() ? scheme.onSurface : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: s.accentColor == c.toARGB32()
                                ? const Icon(Icons.check, color: Colors.white, size: 18)
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: l.navigation,
          tone: SettingsTone.green,
          children: [
            SwitchListTile(
              secondary: const SettingsIcon(Icons.space_dashboard_outlined),
              title: Text(l.floatingNavBar),
              subtitle: Text(l.floatingNavBarSubtitle),
              value: s.floatingNavBar,
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(floatingNavBar: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l.documentList,
          tone: SettingsTone.blue,
          children: [
            ChoiceTile<DocumentListLayout>(
              icon: Icons.view_agenda_outlined,
              title: l.listLayout,
              value: s.listLayout,
              options: [
                (DocumentListLayout.comfortable, l.layoutComfortable),
                (DocumentListLayout.compact, l.layoutCompact),
                (DocumentListLayout.grid, l.layoutGrid),
              ],
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(listLayout: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l.motion,
          tone: SettingsTone.teal,
          children: [
            SwitchListTile(
              secondary: const SettingsIcon(Icons.animation),
              title: Text(l.reduceMotion),
              subtitle: Text(l.reduceMotionSubtitle),
              value: s.reduceMotion,
              onChanged: (v) => updateSettings(ref, (x) => x.copyWith(reduceMotion: v)),
            ),
          ],
        ),
      ],
    );
  }
}
