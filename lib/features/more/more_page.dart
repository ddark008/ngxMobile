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
import '../../shared/widgets/states.dart';
import '../scan/scan_actions.dart';
import '../settings/profile_switcher.dart';

class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final store = ref.watch(labelStoreProvider);
    final sync = ref.watch(syncControllerProvider);
    final uploads = ref.watch(uploadJobsProvider).value?.where((j) => j.isActive).length ?? 0;
    final session = ref.watch(sessionProvider);

    Widget count(int n) => n == 0 ? const SizedBox.shrink() : Badge(label: Text('$n'));

    return Scaffold(
      appBar: AppBar(title: Text(l.navMore)),
      body: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + Insets.xl),
        children: [
          if (session != null)
            ListTile(
              leading: ProfileAvatar(profile: session.profile, radius: 20),
              title: Text(session.profile.name),
              subtitle: Text([session.profile.username, session.profile.host].whereType<String>().join(' · ')),
              trailing: const Icon(Icons.unfold_more),
              onTap: () => showProfileSwitcher(context),
            ),
          SectionHeader(title: l.tools),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: Text(l.letters),
            subtitle: Text(l.lettersSettingsSubtitle),
            onTap: () => context.push(Routes.letters),
          ),
          ListTile(
            leading: const Icon(Icons.qr_code_scanner),
            title: Text(l.scanReceipt),
            subtitle: Text(l.scanReceiptHint),
            onTap: () => scanReceipt(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.sell_outlined),
            title: Text(l.scanAsn),
            subtitle: Text(l.scanAsnHint),
            onTap: () => scanAsnSticker(context, ref),
          ),
          SectionHeader(title: l.organize),
          for (final kind in LabelKind.values)
            ListTile(
              leading: Icon(labelKindIcon(kind)),
              title: Text(labelKindName(l, kind, plural: true)),
              trailing: Text('${store.of(kind).length}', style: Theme.of(context).textTheme.labelLarge),
              onTap: () => context.push(Routes.labels(kind)),
            ),
          SectionHeader(title: l.dataAndSync),
          ListTile(
            leading: const Icon(Icons.cloud_upload_outlined),
            title: Text(l.uploadQueue),
            trailing: count(uploads),
            onTap: () => context.push(Routes.uploads),
          ),
          ListTile(
            leading: const Icon(Icons.sync),
            title: Text(l.synchronization),
            subtitle: sync.conflictCount > 0 ? Text(l.conflictsNeedAttention(sync.conflictCount)) : null,
            trailing: count(sync.pendingCount + sync.conflictCount + sync.failedCount),
            onTap: () => context.push(Routes.sync),
          ),
          ListTile(
            leading: const Icon(Icons.sd_storage_outlined),
            title: Text(l.offlineStorage),
            onTap: () => context.push(Routes.storage),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l.trash),
            onTap: () => context.push(Routes.trash),
          ),
          SectionHeader(title: l.app),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(l.settings),
            onTap: () => context.push(Routes.settings),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l.aboutApp),
            onTap: () => context.push(Routes.settingsPage('about')),
          ),
        ],
      ),
    );
  }
}
