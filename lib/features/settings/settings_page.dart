import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../domain/models/app_settings.dart';
import 'about_page.dart';
import 'profile_switcher.dart';
import 'settings_widgets.dart';
import 'update_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider);
    final settings = ref.watch(settingsProvider);
    final update = ref.watch(updateControllerProvider).result;
    void open(String page) => context.push(Routes.settingsPage(page));

    return SettingsScaffold(
      title: l.settings,
      children: [
        SettingsGroup(
          children: [
            ListTile(
              leading: session == null
                  ? const SettingsIcon(Icons.dns_outlined)
                  : ProfileAvatar(profile: session.profile, radius: 20),
              title: Text(session?.profile.name ?? l.noServer),
              subtitle: Text(
                session == null
                    ? l.servers
                    : [session.profile.username, session.profile.host].whereType<String>().join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => open('servers'),
            ),
          ],
        ),
        SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.palette_outlined,
              tone: SettingsTone.violet,
              title: l.appearance,
              value: switch (settings.themeMode) {
                AppThemeMode.system => l.themeSystem,
                AppThemeMode.light => l.themeLight,
                AppThemeMode.dark => l.themeDark,
              },
              onTap: () => open('appearance'),
            ),
            SettingsTile(
              icon: Icons.sync,
              tone: SettingsTone.green,
              title: l.syncAndOffline,
              subtitle: settings.autoSync ? l.autoSyncEvery(settings.syncIntervalMinutes) : l.autoSyncOff,
              onTap: () => open('sync'),
            ),
            SettingsTile(
              icon: Icons.notifications_outlined,
              tone: SettingsTone.orange,
              title: l.notifications,
              subtitle: settings.notifyNewDocuments ? l.newDocumentNotificationsOn : l.newDocumentNotificationsOff,
              onTap: () => open('notifications'),
            ),
            SettingsTile(
              icon: Icons.lock_outline,
              tone: SettingsTone.red,
              title: l.security,
              subtitle: settings.lockEnabled ? l.appLockOn : l.appLockOff,
              onTap: () => open('security'),
            ),
          ],
        ),
        SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.mail_outline,
              tone: SettingsTone.pink,
              title: l.letters,
              onTap: () => open('letters'),
            ),
            SettingsTile(
              icon: Icons.receipt_long_outlined,
              tone: SettingsTone.teal,
              title: l.receiptsAndAsn,
              onTap: () => open('scanner'),
            ),
            SettingsTile(icon: Icons.tune, tone: SettingsTone.neutral, title: l.general, onTap: () => open('general')),
          ],
        ),
        SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.info_outline,
              title: l.aboutApp,
              subtitle: l.versionLabel(ref.watch(appVersionProvider)),
              trailing: update?.updateAvailable ?? false ? Badge(label: Text(l.updateBadge)) : null,
              onTap: () => open('about'),
            ),
            SettingsTile(icon: Icons.new_releases_outlined, title: l.changelog, onTap: () => open('changelog')),
            Builder(
              builder: (context) => SettingsTile(
                icon: Icons.favorite_outline,
                tone: SettingsTone.pink,
                title: l.recommendApp,
                chevron: false,
                onTap: () => recommendApp(context, ref),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
