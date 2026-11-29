import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/sync_controller.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/states.dart';
import 'settings_widgets.dart';

class SyncSettingsPage extends ConsumerWidget {
  const SyncSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider);
    final status = ref.watch(syncControllerProvider);
    final coverage = ref.watch(offlineCoverageProvider).value;

    return SettingsScaffold(
      title: l.syncAndOffline,
      children: [
        ListTile(
          leading: const Icon(Icons.history),
          title: Text(l.lastSynced(formatRelative(context, status.lastSuccess))),
          trailing: FilledButton.tonal(
            onPressed: status.isSyncing ? null : () => ref.read(syncControllerProvider.notifier).sync(manual: true),
            child: Text(l.syncNow),
          ),
          onTap: () => context.push(Routes.sync),
        ),
        SectionHeader(title: l.synchronization),
        SwitchListTile(
          secondary: const Icon(Icons.sync),
          title: Text(l.autoSync),
          subtitle: Text(l.autoSyncSubtitle),
          value: s.autoSync,
          onChanged: (v) => updateSettings(ref, (x) => x.copyWith(autoSync: v)),
        ),
        ChoiceTile<int>(
          icon: Icons.schedule,
          title: l.syncInterval,
          enabled: s.autoSync,
          value: s.syncIntervalMinutes,
          options: intervalOptions(l),
          onChanged: (v) => updateSettings(ref, (x) => x.copyWith(syncIntervalMinutes: v)),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.wifi),
          title: Text(l.wifiOnly),
          subtitle: Text(l.wifiOnlySubtitle),
          value: s.wifiOnly,
          onChanged: (v) => updateSettings(ref, (x) => x.copyWith(wifiOnly: v)),
        ),
        SectionHeader(title: l.offlineData),
        SwitchListTile(
          secondary: const Icon(Icons.storage_outlined),
          title: Text(l.offlineMirror),
          subtitle: Text(l.offlineMirrorSubtitle),
          value: s.offlineMirror,
          onChanged: (v) => updateSettings(ref, (x) => x.copyWith(offlineMirror: v)),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.text_snippet_outlined),
          title: Text(l.offlineContent),
          subtitle: Text(l.offlineContentSubtitle),
          value: s.offlineContent && s.offlineMirror,
          onChanged: s.offlineMirror ? (v) => updateSettings(ref, (x) => x.copyWith(offlineContent: v)) : null,
        ),
        SwitchListTile(
          secondary: const Icon(Icons.download_for_offline_outlined),
          title: Text(l.offlineAllDocuments),
          subtitle: Text(
            [
              l.offlineAllDocumentsSubtitle,
              if (s.offlineAllDocuments && coverage != null) l.offlineCoverage(coverage.offline, coverage.total),
            ].join('\n'),
          ),
          isThreeLine: true,
          value: s.offlineAllDocuments && s.offlineMirror,
          onChanged: (v) async {
            if (v) {
              final ok = await confirm(
                context,
                title: l.offlineAllDocumentsConfirmTitle,
                message: l.offlineAllDocumentsConfirmMessage(coverage?.total ?? 0),
                confirmLabel: l.offlineAllDocumentsConfirm,
                icon: Icons.download_for_offline_outlined,
              );
              if (!ok) return;
            }
            await ref
                .read(settingsProvider.notifier)
                .update((x) => x.copyWith(offlineAllDocuments: v, offlineMirror: v ? true : x.offlineMirror));
            if (v) unawaited(ref.read(syncControllerProvider.notifier).sync(manual: true));
          },
        ),
        SwitchListTile(
          secondary: const Icon(Icons.star_outline_rounded),
          title: Text(l.autoOfflineFavorites),
          subtitle: Text(l.autoOfflineFavoritesSubtitle),
          value: s.autoOfflineFavorites,
          onChanged: (v) => updateSettings(ref, (x) => x.copyWith(autoOfflineFavorites: v)),
        ),
        ChoiceTile<int>(
          icon: Icons.data_usage,
          enabled: !s.offlineAllDocuments,
          title: l.cacheLimit,
          value: s.cacheLimitMb,
          options: [
            for (final mb in [100, 250, 500, 1000, 2000, 5000]) (mb, formatBytes(context, mb * 1024 * 1024)),
          ],
          onChanged: (v) => updateSettings(ref, (x) => x.copyWith(cacheLimitMb: v)),
        ),
        ListTile(
          leading: const Icon(Icons.sd_storage_outlined),
          title: Text(l.manageStorage),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Routes.storage),
        ),
        Padding(
          padding: const EdgeInsets.all(Insets.page),
          child: Text(l.backgroundLimitations, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
