import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n.dart';
import '../core/theme/tokens.dart';
import 'providers.dart';
import 'router.dart';

class _Destination {
  const _Destination(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Adaptive navigation: bottom navigation bar on phones, navigation rail with
/// an upload FAB on tablets / landscape.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _go(int index) => shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final destinations = [
      _Destination(Icons.home_outlined, Icons.home_rounded, l.navHome),
      _Destination(Icons.description_outlined, Icons.description_rounded, l.navDocuments),
      _Destination(Icons.search_outlined, Icons.search_rounded, l.navSearch),
      _Destination(Icons.star_outline_rounded, Icons.star_rounded, l.navFavorites),
      _Destination(Icons.menu_rounded, Icons.menu_open_rounded, l.navMore),
    ];
    final size = WindowSize.of(context);

    if (size.isCompact) {
      final floating = ref.watch(settingsProvider.select((s) => s.floatingNavBar));
      final labels = [for (final d in destinations) d.label];
      Widget navigationBar({double? height, Color? background}) => NavigationBar(
        height: height,
        backgroundColor: background,
        elevation: background == null ? null : 0,
        selectedIndex: shell.currentIndex,
        onDestinationSelected: _go,
        destinations: [
          for (final d in destinations)
            NavigationDestination(
              icon: Icon(d.icon),
              selectedIcon: Icon(d.selectedIcon),
              label: d.label,
              tooltip: d.label,
            ),
        ],
      );
      return Scaffold(
        // The floating bar lies above the content; the body gets its height
        // as bottom padding so lists can scroll out from under it.
        extendBody: floating,
        // Scaffold adds the bar height to the body's padding, but floating
        // action buttons of the pages only respect the view padding – lift
        // them above the floating bar as well.
        body: floating
            ? Builder(
                builder: (context) {
                  final media = MediaQuery.of(context);
                  return MediaQuery(
                    data: media.copyWith(
                      viewPadding: media.viewPadding.copyWith(
                        bottom: media.padding.bottom > media.viewPadding.bottom
                            ? media.padding.bottom
                            : media.viewPadding.bottom,
                      ),
                    ),
                    child: shell,
                  );
                },
              )
            : shell,
        // The Builder's context is inside the Scaffold, whose MediaQuery no
        // longer contains the status bar inset – copying the shell's
        // MediaQuery would add that inset on top of the navigation bar.
        bottomNavigationBar: Builder(
          builder: (context) {
            final media = MediaQuery.of(context);
            if (!floating) {
              return MediaQuery(
                data: media.copyWith(textScaler: navLabelScaler(context, labels)),
                child: navigationBar(),
              );
            }
            final scheme = Theme.of(context).colorScheme;
            return Padding(
              padding: EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, media.padding.bottom + Insets.md),
              child: Material(
                key: const ValueKey('floating-navigation-bar'),
                color: scheme.surfaceContainerHigh,
                elevation: 3,
                shadowColor: scheme.shadow,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: MediaQuery(
                  data: media
                      .removePadding(removeBottom: true, removeLeft: true, removeRight: true)
                      .copyWith(textScaler: navLabelScaler(context, labels, width: media.size.width - 2 * Insets.lg)),
                  child: navigationBar(height: 68, background: Colors.transparent),
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        right: false,
        child: Row(
          children: [
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _go,
                groupAlignment: -0.85,
                leading: Padding(
                  padding: const EdgeInsets.only(top: Insets.lg, bottom: Insets.sm),
                  child: FloatingActionButton(
                    heroTag: 'rail-upload',
                    elevation: 0,
                    tooltip: l.upload,
                    onPressed: () => context.push(Routes.upload),
                    child: const Icon(Icons.upload_file_outlined),
                  ),
                ),
                trailing: Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: Insets.lg),
                      child: IconButton(
                        tooltip: l.settings,
                        icon: const Icon(Icons.settings_outlined),
                        onPressed: () => context.push(Routes.settings),
                      ),
                    ),
                  ),
                ),
                destinations: [
                  for (final d in destinations)
                    NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(d.label),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: shell),
          ],
        ),
      ),
    );
  }
}

/// Text scaling for the bottom navigation labels: follows the system font size
/// as far as the longest label still fits on one line (capped at 1.3), so
/// large font settings never wrap labels like "Dokumente" or "Favoriten".
@visibleForTesting
TextScaler navLabelScaler(BuildContext context, List<String> labels, {double? width}) {
  final media = MediaQuery.of(context);
  final style =
      (Theme.of(context).navigationBarTheme.labelTextStyle?.resolve({WidgetState.selected}) ??
      Theme.of(context).textTheme.labelMedium)!;
  // Each destination gets an equal share of the width minus a little padding.
  final available = (width ?? media.size.width) / labels.length - 8;
  var widest = 0.0;
  for (final label in labels) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    if (painter.width > widest) widest = painter.width;
    painter.dispose();
  }
  final system = media.textScaler.scale(100) / 100;
  final fitting = widest > 0 ? available / widest : system;
  // Never below 0.6 so labels stay readable even on very narrow screens.
  return TextScaler.linear(system.clamp(0.6, 1.3).clamp(0.6, fitting.clamp(0.6, 1.3)));
}
