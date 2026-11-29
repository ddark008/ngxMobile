import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../shared/widgets/states.dart';
import 'about_page.dart';
import 'update_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final session = ref.watch(sessionProvider);
    final settings = ref.watch(settingsProvider);
    final update = ref.watch(updateControllerProvider).result;

    Widget tile(IconData icon, String title, String subtitle, String page, {Widget? trailing}) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: trailing,
      onTap: () => context.push(Routes.settingsPage(page)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 24),
        children: [
          SectionHeader(title: l.account),
          tile(Icons.dns_outlined, l.servers, session?.profile.name ?? l.noServer, 'servers'),
          tile(Icons.lock_outline, l.security, settings.lockEnabled ? l.appLockOn : l.appLockOff, 'security'),
          SectionHeader(title: l.app),
          tile(Icons.palette_outlined, l.appearance, l.appearanceSubtitle, 'appearance'),
          tile(
            Icons.sync,
            l.syncAndOffline,
            settings.autoSync ? l.autoSyncEvery(settings.syncIntervalMinutes) : l.autoSyncOff,
            'sync',
          ),
          tile(
            Icons.notifications_outlined,
            l.notifications,
            settings.notifyNewDocuments ? l.newDocumentNotificationsOn : l.newDocumentNotificationsOff,
            'notifications',
          ),
          tile(Icons.mail_outline, l.letters, l.lettersSettingsSubtitle, 'letters'),
          tile(Icons.receipt_long_outlined, l.receiptsAndAsn, l.receiptsAndAsnSubtitle, 'scanner'),
          tile(Icons.tune, l.general, l.generalSubtitle, 'general'),
          SectionHeader(title: l.info),
          tile(
            Icons.info_outline,
            l.aboutApp,
            l.versionLabel(ref.watch(appVersionProvider)),
            'about',
            trailing: update?.updateAvailable ?? false ? Badge(label: Text(l.updateBadge)) : null,
          ),
          tile(Icons.new_releases_outlined, l.changelog, l.changelogSubtitle, 'changelog'),
          Builder(
            builder: (context) => ListTile(
              leading: const Icon(Icons.favorite_outline),
              title: Text(l.recommendApp),
              subtitle: Text(l.recommendAppSubtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: () => recommendApp(context, ref),
            ),
          ),
        ],
      ),
    );
  }
}
