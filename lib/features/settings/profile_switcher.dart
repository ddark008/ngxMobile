import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/server.dart';
import '../../shared/widgets/expressive_list.dart';
import '../../shared/widgets/states.dart';

String profileInitials(ServerProfile p) {
  final parts = p.name.trim().split(RegExp(r'[\s.\-_]+')).where((s) => s.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts[0][0] + parts[1][0]).toUpperCase();
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.profile, this.radius = 16});

  final ServerProfile profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      child: Text(
        profileInitials(profile),
        style: TextStyle(fontSize: radius * 0.8, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Avatar button that opens the server switcher.
class ProfileSwitcherButton extends ConsumerWidget {
  const ProfileSwitcherButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: context.l10n.switchServer,
      icon: ProfileAvatar(profile: session.profile),
      onPressed: () => showProfileSwitcher(context),
    );
  }
}

Future<void> showProfileSwitcher(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  useRootNavigator: true,
  builder: (_) => const _ProfileSheet(),
);

class _ProfileSheet extends ConsumerWidget {
  const _ProfileSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final active = ref.watch(sessionProvider)?.profileId;
    final card = scheme.surfaceContainerHigh;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Insets.md, 0, Insets.md, Insets.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.md, 0, Insets.md, Insets.lg),
              child: Text(l.switchServer, style: theme.textTheme.headlineSmall),
            ),
            SettingsGroup(
              color: card,
              children: [
                for (final p in profiles)
                  ListTile(
                    leading: ProfileAvatar(profile: p, radius: 20),
                    title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      [p.username, p.host].whereType<String>().join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: p.id == active ? Icon(Icons.check_circle, color: scheme.primary) : null,
                    selected: p.id == active,
                    onTap: p.id == active
                        ? () => Navigator.pop(context)
                        : () async {
                            Navigator.pop(context);
                            try {
                              await ref.read(sessionProvider.notifier).activate(p);
                              if (context.mounted) showSnack(context, l.switchedTo(p.name));
                            } catch (e) {
                              if (context.mounted) showErrorSnack(context, e);
                            }
                          },
                  ),
              ],
            ),
            SettingsGroup(
              color: card,
              tone: SettingsTone.neutral,
              children: [
                SettingsTile(
                  icon: Icons.add,
                  tone: SettingsTone.green,
                  title: l.addServer,
                  chevron: false,
                  onTap: () {
                    Navigator.pop(context);
                    context.push('${Routes.setup}?add=1');
                  },
                ),
                SettingsTile(
                  icon: Icons.dns_outlined,
                  title: l.manageServers,
                  onTap: () {
                    Navigator.pop(context);
                    context.push(Routes.settingsPage('servers'));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
