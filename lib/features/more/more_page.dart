import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/sync_controller.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/label.dart';
import '../../shared/widgets/label_chips.dart';
import '../../shared/widgets/label_picker.dart';
import '../scan/scan_actions.dart';
import '../settings/profile_switcher.dart';
import '../settings/settings_widgets.dart';

class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final store = ref.watch(labelStoreProvider);
    final sync = ref.watch(syncControllerProvider);
    final uploads = ref.watch(uploadJobsProvider).value?.where((j) => j.isActive).length ?? 0;
    final session = ref.watch(sessionProvider);

    return SettingsScaffold(
      title: l.navMore,
      children: [
        if (session != null)
          SettingsGroup(
            children: [
              ListTile(
                leading: ProfileAvatar(profile: session.profile, radius: 20),
                title: Text(session.profile.name),
                subtitle: Text(
                  [session.profile.username, session.profile.host].whereType<String>().join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.unfold_more),
                onTap: () => showProfileSwitcher(context),
              ),
            ],
          ),
        SettingsGroup(
          title: l.tools,
          tone: SettingsTone.teal,
          children: [
            SettingsTile(
              icon: Icons.mail_outline,
              tone: SettingsTone.pink,
              title: l.letters,
              subtitle: l.lettersSettingsSubtitle,
              onTap: () => context.push(Routes.letters),
            ),
            SettingsTile(
              icon: Icons.qr_code_scanner,
              title: l.scanReceipt,
              subtitle: l.scanReceiptHint,
              chevron: false,
              onTap: () => scanReceipt(context, ref),
            ),
            SettingsTile(
              icon: Icons.sell_outlined,
              title: l.scanAsn,
              subtitle: l.scanAsnHint,
              chevron: false,
              onTap: () => scanAsnSticker(context, ref),
            ),
          ],
        ),
        SettingsGroup(
          title: l.organize,
          tone: SettingsTone.blue,
          children: [
            for (final kind in LabelKind.values)
              SettingsTile(
                icon: labelKindIcon(kind),
                title: labelKindName(l, kind, plural: true),
                value: '${store.of(kind).length}',
                onTap: () => context.push(Routes.labels(kind)),
              ),
          ],
        ),
        SettingsGroup(
          title: l.dataAndSync,
          tone: SettingsTone.green,
          children: [
            SettingsTile(
              icon: Icons.cloud_upload_outlined,
              title: l.uploadQueue,
              trailing: uploads == 0 ? null : _CountBadge(uploads),
              onTap: () => context.push(Routes.uploads),
            ),
            SettingsTile(
              icon: Icons.sync,
              title: l.synchronization,
              subtitle: sync.conflictCount > 0 ? l.conflictsNeedAttention(sync.conflictCount) : null,
              trailing: switch (sync.pendingCount + sync.conflictCount + sync.failedCount) {
                0 => null,
                final n => _CountBadge(n),
              },
              onTap: () => context.push(Routes.sync),
            ),
            SettingsTile(
              icon: Icons.sd_storage_outlined,
              title: l.offlineStorage,
              onTap: () => context.push(Routes.storage),
            ),
            SettingsTile(
              icon: Icons.delete_outline,
              tone: SettingsTone.red,
              title: l.trash,
              onTap: () => context.push(Routes.trash),
            ),
          ],
        ),
        SettingsGroup(
          title: l.app,
          tone: SettingsTone.neutral,
          children: [
            SettingsTile(icon: Icons.settings_outlined, title: l.settings, onTap: () => context.push(Routes.settings)),
            SettingsTile(
              icon: Icons.info_outline,
              title: l.aboutApp,
              onTap: () => context.push(Routes.settingsPage('about')),
            ),
          ],
        ),
      ],
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Badge(label: Text('$count')),
      const SizedBox(width: Insets.xs),
      Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant),
    ],
  );
}
