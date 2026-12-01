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
import '../../domain/models/app_settings.dart';
import '../../domain/models/document.dart';
import '../../domain/models/document_filter.dart';
import '../../domain/models/label.dart';
import '../../shared/widgets/document_thumbnail.dart';
import '../../shared/widgets/document_tile.dart';
import '../../shared/widgets/states.dart';
import '../documents/document_list_controller.dart';
import '../scan/scan_actions.dart';
import '../settings/profile_switcher.dart';
import '../upload/upload_actions.dart';

const _recentlyAddedFilter = DocumentFilter(sortField: SortField.added);
const _inboxFilter = DocumentFilter(inboxOnly: true, sortField: SortField.added);

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(statisticsProvider);
    await Future.wait([
      ref.read(documentListProvider(_recentlyAddedFilter).notifier).refresh(),
      ref.read(documentListProvider(_inboxFilter).notifier).refresh(),
    ]);
    unawaited(ref.read(syncControllerProvider.notifier).sync());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final sections = ref.watch(settingsProvider.select((s) => s.dashboardSections));
    final session = ref.watch(sessionProvider);
    final offline = ref.watch(isOfflineProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          slivers: [
            // Server name in one row with the settings and profile buttons.
            SliverAppBar(
              pinned: true,
              title: Text(session?.profile.name ?? l.appTitle),
              actions: [
                IconButton(
                  tooltip: l.settings,
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => context.push(Routes.settings),
                ),
                const ProfileSwitcherButton(),
                const SizedBox(width: Insets.sm),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Insets.page, 0, Insets.page, Insets.sm),
                child: SearchBar(
                  hintText: l.searchDocuments,
                  leading: const Icon(Icons.search),
                  onTap: () => context.go(Routes.search),
                  // Opening the search tab is the action; no typing here.
                  readOnly: true,
                  keyboardType: TextInputType.none,
                ),
              ),
            ),
            if (offline) const SliverToBoxAdapter(child: OfflineBanner()),
            for (final section in sections)
              ...switch (section) {
                DashboardSection.overview => [const SliverToBoxAdapter(child: _Overview())],
                DashboardSection.quickActions => [const SliverToBoxAdapter(child: _QuickActions())],
                DashboardSection.recentlyAdded => [const SliverToBoxAdapter(child: _RecentlyAdded())],
                DashboardSection.inbox => const [_InboxSection()],
                DashboardSection.recentlyOpened => [
                  _DocumentSection(
                    title: l.recentlyOpened,
                    provider: recentDocumentsProvider,
                    emptyText: l.noRecentDocuments,
                  ),
                ],
                DashboardSection.favorites => [
                  _DocumentSection(
                    title: l.navFavorites,
                    provider: favoritesProvider,
                    emptyText: l.noFavoritesShort,
                    onShowAll: () => context.go(Routes.favorites),
                  ),
                ],
                DashboardSection.savedSearches => const [_SavedSearches()],
              },
            SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + Insets.xxl)),
          ],
        ),
      ),
    );
  }
}

class _Overview extends ConsumerWidget {
  const _Overview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stats = ref.watch(statisticsProvider).value;
    final sync = ref.watch(syncControllerProvider);
    final pending = sync.pendingCount + sync.conflictCount + sync.failedCount;
    final uploads = ref.watch(uploadJobsProvider).value?.where((j) => j.isActive).length ?? 0;

    Widget stat(String value, String label, {VoidCallback? onTap, Color? color}) => Expanded(
      child: InkWell(
        borderRadius: Radii.all(Radii.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Insets.md, horizontal: Insets.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: theme.textTheme.headlineSmall?.copyWith(color: color ?? scheme.onSurface)),
              Text(label, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );

    final syncText = sync.isSyncing
        ? l.syncing
        : sync.conflictCount > 0
        ? l.conflictsNeedAttention(sync.conflictCount)
        : sync.lastError != null
        ? l.syncFailedShort
        : l.lastSynced(formatRelative(context, sync.lastSuccess));

    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, 0),
      child: Container(
        decoration: BoxDecoration(color: scheme.surfaceContainerLow, borderRadius: Radii.all(Radii.lg)),
        padding: const EdgeInsets.fromLTRB(Insets.sm, Insets.xs, Insets.sm, Insets.xs),
        child: Column(
          children: [
            Row(
              children: [
                stat(
                  stats?.documentsTotal == null ? '—' : formatNumber(context, stats!.documentsTotal!),
                  l.documents,
                  onTap: () => context.go(Routes.documents),
                ),
                stat(
                  stats?.documentsInbox == null ? '—' : formatNumber(context, stats!.documentsInbox!),
                  l.inbox,
                  onTap: () => context.go(Routes.documents, extra: _inboxFilter),
                ),
                stat(
                  '$pending',
                  l.pendingChanges,
                  color: sync.conflictCount > 0 ? scheme.error : null,
                  onTap: () => context.push(Routes.sync),
                ),
                if (uploads > 0) stat('$uploads', l.uploadsShort, onTap: () => context.push(Routes.uploads)),
              ],
            ),
            const Divider(height: 1),
            InkWell(
              borderRadius: Radii.all(Radii.md),
              onTap: () => context.push(Routes.sync),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: Insets.md),
                child: Row(
                  children: [
                    if (sync.isSyncing)
                      const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    else
                      Icon(
                        sync.conflictCount > 0 || sync.lastError != null
                            ? Icons.sync_problem
                            : Icons.cloud_done_outlined,
                        size: 18,
                        color: sync.conflictCount > 0 || sync.lastError != null ? scheme.error : scheme.primary,
                      ),
                    const SizedBox(width: Insets.md),
                    Expanded(child: Text(syncText, style: theme.textTheme.bodyMedium)),
                    IconButton(
                      tooltip: l.syncNow,
                      onPressed: sync.isSyncing
                          ? null
                          : () => ref.read(syncControllerProvider.notifier).sync(manual: true),
                      icon: const Icon(Icons.sync),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends ConsumerWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    Widget action(IconData icon, String label, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(right: Insets.sm),
      child: FilledButton.tonalIcon(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(label),
      ),
    );
    return SizedBox(
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(Insets.page, Insets.md, Insets.page, Insets.xs),
        children: [
          action(Icons.document_scanner_outlined, l.scan, () => scanAndUpload(context, ref)),
          action(Icons.qr_code_scanner, l.scanReceipt, () => scanReceipt(context, ref)),
          action(Icons.sell_outlined, l.scanAsn, () => scanAsnSticker(context, ref)),
          action(Icons.mail_outline, l.letters, () => context.push(Routes.letters)),
          action(Icons.upload_file_outlined, l.upload, () => context.push(Routes.upload)),
          action(Icons.inbox_outlined, l.inbox, () => context.go(Routes.documents, extra: _inboxFilter)),
          action(Icons.sell_outlined, l.tags, () => context.push(Routes.labels(LabelKind.tag))),
          action(Icons.person_outline, l.correspondents, () => context.push(Routes.labels(LabelKind.correspondent))),
        ],
      ),
    );
  }
}

class _RecentlyAdded extends ConsumerWidget {
  const _RecentlyAdded();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(documentListProvider(_recentlyAddedFilter));
    final docs = state.items.take(10).toList();
    if (!state.isLoading && docs.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l.recentlyAdded,
          trailing: TextButton(
            onPressed: () => context.go(Routes.documents, extra: _recentlyAddedFilter),
            child: Text(l.showAll),
          ),
        ),
        SizedBox(
          height: 216,
          child: docs.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : CarouselView(
                  itemExtent: 156,
                  shrinkExtent: 120,
                  padding: const EdgeInsets.symmetric(horizontal: Insets.xs),
                  shape: RoundedRectangleBorder(borderRadius: Radii.all(Radii.xl)),
                  onTap: (i) => context.push(Routes.document(docs[i].id)),
                  children: [
                    for (final doc in docs)
                      LayoutBuilder(
                        builder: (context, c) => Stack(
                          fit: StackFit.expand,
                          children: [
                            DocumentThumbnail(document: doc, width: c.maxWidth, height: c.maxHeight, radius: 0),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  stops: const [0.45, 1],
                                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.75)],
                                ),
                              ),
                            ),
                            Positioned(
                              left: Insets.md,
                              right: Insets.md,
                              bottom: Insets.md,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doc.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.clip,
                                    softWrap: c.maxWidth > 100,
                                    style: theme.textTheme.titleSmall?.copyWith(color: Colors.white),
                                  ),
                                  if (c.maxWidth > 100)
                                    Text(
                                      formatRelative(context, doc.added),
                                      maxLines: 1,
                                      style: theme.textTheme.labelSmall?.copyWith(color: Colors.white70),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _InboxSection extends ConsumerWidget {
  const _InboxSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(documentListProvider(_inboxFilter));
    final layout = ref.watch(settingsProvider.select((s) => s.listLayout));
    final docs = state.items.take(5).toList();
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: SectionHeader(
            title: state.total > 0 ? '${l.inbox} · ${state.total}' : l.inbox,
            trailing: TextButton(
              onPressed: () => context.go(Routes.documents, extra: _inboxFilter),
              child: Text(l.showAll),
            ),
          ),
        ),
        if (state.isLoading && docs.isEmpty)
          const SliverToBoxAdapter(child: SizedBox(height: 160, child: DocumentListSkeleton(count: 2)))
        else if (docs.isEmpty)
          SliverToBoxAdapter(
            child: _EmptyLine(text: l.inboxEmpty, icon: Icons.inbox_outlined),
          )
        else
          SliverList.list(
            children: [
              for (final d in docs)
                DocumentTile(
                  document: d,
                  layout: layout == DocumentListLayout.grid ? DocumentListLayout.comfortable : layout,
                  onTap: () => context.push(Routes.document(d.id)),
                ),
            ],
          ),
      ],
    );
  }
}

class _DocumentSection extends ConsumerWidget {
  const _DocumentSection({required this.title, required this.provider, required this.emptyText, this.onShowAll});

  final String title;
  final StreamProvider<List<PaperlessDocument>> provider;
  final String emptyText;
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docs = ref.watch(provider).value ?? const [];
    final l = context.l10n;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: SectionHeader(
            title: title,
            trailing: onShowAll != null && docs.isNotEmpty
                ? TextButton(onPressed: onShowAll, child: Text(l.showAll))
                : null,
          ),
        ),
        if (docs.isEmpty)
          SliverToBoxAdapter(
            child: _EmptyLine(text: emptyText, icon: Icons.history),
          )
        else
          SliverList.list(
            children: [
              for (final d in docs.take(5))
                DocumentTile(
                  document: d,
                  layout: DocumentListLayout.compact,
                  onTap: () => context.push(Routes.document(d.id)),
                ),
            ],
          ),
      ],
    );
  }
}

class _SavedSearches extends ConsumerWidget {
  const _SavedSearches();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedSearchesProvider).value ?? const [];
    if (saved.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
    final l = context.l10n;
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: l.savedSearches),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.page),
            child: Wrap(
              spacing: Insets.sm,
              runSpacing: Insets.sm,
              children: [
                for (final s in saved)
                  ActionChip(
                    avatar: const Icon(Icons.saved_search, size: 18),
                    label: Text(s.name),
                    onPressed: () => context.go(Routes.search, extra: s.filter),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.page, vertical: Insets.sm),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}
