import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n.dart';
import '../core/theme/tokens.dart';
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
      return Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _go,
          destinations: [
            for (final d in destinations)
              NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: d.label),
          ],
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
            NavigationRail(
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
            const VerticalDivider(width: 1),
            Expanded(child: shell),
          ],
        ),
      ),
    );
  }
}
