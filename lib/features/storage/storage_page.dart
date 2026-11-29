import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/file_store.dart';
import '../../shared/widgets/document_thumbnail.dart';
import '../../shared/widgets/states.dart';

final storageUsageProvider = FutureProvider.autoDispose<StorageUsage>((ref) => ref.watch(fileStoreProvider).usage());

final offlineFilesProvider = StreamProvider.autoDispose<List<OfflineFileInfo>>((ref) {
  final session = requireSession(ref);
  return ref.watch(fileStoreProvider).watchFiles(session.profileId);
});

final _cachedDocCountProvider = FutureProvider.autoDispose<int>((ref) => requireSession(ref).documents.cachedCount());

class StoragePage extends ConsumerWidget {
  const StoragePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final usage = ref.watch(storageUsageProvider);
    final files = ref.watch(offlineFilesProvider).value ?? const [];
    final cachedDocs = ref.watch(_cachedDocCountProvider).value;
    final session = ref.watch(sessionProvider);

    Future<void> clear() async {
      final ok = await confirm(
        context,
        title: l.clearCache,
        message: l.clearCacheMessage,
        confirmLabel: l.clearCache,
        destructive: true,
      );
      if (!ok) return;
      await ref.read(fileStoreProvider).clearCache();
      ref.invalidate(storageUsageProvider);
      ref.invalidate(thumbnailProvider);
      if (context.mounted) showSnack(context, l.cacheCleared);
    }

    Widget bar(String label, int bytes, int total, Color color) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Insets.xs),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: Insets.md),
          Expanded(child: Text(label)),
          Text(formatBytes(context, bytes), style: theme.textTheme.labelLarge),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.offlineStorage)),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(storageUsageProvider),
        child: ListView(
          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + Insets.xl),
          children: [
            Padding(
              padding: const EdgeInsets.all(Insets.page),
              child: Container(
                padding: const EdgeInsets.all(Insets.lg),
                decoration: BoxDecoration(color: scheme.surfaceContainerLow, borderRadius: Radii.all(Radii.lg)),
                child: switch (usage) {
                  AsyncData(:final value) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(formatBytes(context, value.total), style: theme.textTheme.headlineMedium),
                      Text(l.storageUsedTotal, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: Insets.md),
                      ClipRRect(
                        borderRadius: Radii.all(Radii.full),
                        child: SizedBox(
                          height: 10,
                          child: Row(
                            children: [
                              for (final (bytes, color) in [
                                (value.offlineBytes, scheme.primary),
                                (value.cacheBytes, scheme.tertiary),
                                (value.thumbnailBytes, scheme.secondary),
                                (value.databaseBytes, scheme.outline),
                              ])
                                if (bytes > 0)
                                  Expanded(
                                    flex: (bytes / 1024).ceil(),
                                    child: ColoredBox(color: color),
                                  ),
                              if (value.total == 0) Expanded(child: ColoredBox(color: scheme.surfaceContainerHighest)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: Insets.md),
                      bar(l.storageOffline(value.offlineCount), value.offlineBytes, value.total, scheme.primary),
                      bar(l.storageCache, value.cacheBytes, value.total, scheme.tertiary),
                      bar(l.storageThumbnails, value.thumbnailBytes, value.total, scheme.secondary),
                      bar(
                        cachedDocs == null ? l.storageDatabase : l.storageDatabaseCount(cachedDocs),
                        value.databaseBytes,
                        value.total,
                        scheme.outline,
                      ),
                    ],
                  ),
                  AsyncError(:final error) => Text(errorMessage(l, error)),
                  _ => const Center(child: CircularProgressIndicator()),
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.page),
              child: Wrap(
                spacing: Insets.sm,
                children: [
                  OutlinedButton.icon(
                    onPressed: clear,
                    icon: const Icon(Icons.cleaning_services_outlined),
                    label: Text(l.clearCache),
                  ),
                  TextButton(
                    onPressed: () => context.push(Routes.settingsPage('sync')),
                    child: Text(l.offlineSettings),
                  ),
                ],
              ),
            ),
            SectionHeader(title: l.offlineDocuments),
            if (files.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Insets.page),
                child: Text(
                  l.noOfflineDocuments,
                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            for (final f in files)
              ListTile(
                leading: Icon(f.pinned ? Icons.offline_pin : Icons.cached, color: f.pinned ? scheme.primary : null),
                title: Text(f.title ?? '#${f.documentId}', maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                  '${f.pinned ? l.pinnedOffline : l.cached} · ${formatBytes(context, f.sizeBytes)} · ${formatRelative(context, f.downloadedAt)}',
                ),
                onTap: () => context.push(Routes.document(f.documentId)),
                trailing: IconButton(
                  tooltip: l.remove,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: session == null
                      ? null
                      : () async {
                          await ref.read(fileStoreProvider).remove(session.profileId, f.documentId);
                          ref.invalidate(storageUsageProvider);
                        },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
