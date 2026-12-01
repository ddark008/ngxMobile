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
import '../../shared/widgets/expressive_list.dart';
import '../../shared/widgets/states.dart';
import '../documents/document_list_controller.dart';
import '../settings/profile_switcher.dart';
import '../upload/add_document_sheet.dart';

const _recentlyAddedFilter = DocumentFilter(sortField: SortField.added);
const _inboxFilter = DocumentFilter(inboxOnly: true, sortField: SortField.added);

/// Start page: inbox status, sync state, recent documents and a "+" button
/// for adding documents.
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
    final background = settingsBackground(Theme.of(context).colorScheme);

    Widget padded(Widget child) => SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.md),
      sliver: child,
    );

    return Scaffold(
      backgroundColor: background,
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-document',
        tooltip: l.addDocument,
        onPressed: () => showAddDocumentSheet(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          slivers: [
            // Server name in one row with the settings and profile buttons.
            SliverAppBar(
              pinned: true,
              backgroundColor: background,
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
                padding: const EdgeInsets.fromLTRB(Insets.md, Insets.xs, Insets.md, Insets.md),
                child: SearchBar(
                  hintText: l.searchDocuments,
                  leading: const Icon(Icons.search),
                  elevation: const WidgetStatePropertyAll(0),
                  backgroundColor: WidgetStatePropertyAll(settingsCardColor(Theme.of(context).colorScheme)),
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
                DashboardSection.overview => [padded(const SliverToBoxAdapter(child: _Overview()))],
                DashboardSection.quickActions => [padded(const SliverToBoxAdapter(child: _QuickAccess()))],
                DashboardSection.recentlyAdded => [const SliverToBoxAdapter(child: _RecentlyAdded())],
                DashboardSection.inbox => [padded(const _InboxSection())],
                DashboardSection.recentlyOpened => [
                  padded(_DocumentSection(title: l.recentlyOpened, provider: recentDocumentsProvider)),
                ],
                DashboardSection.favorites => [
                  padded(
                    _DocumentSection(
                      title: l.navFavorites,
                      provider: favoritesProvider,
                      onShowAll: () => context.go(Routes.favorites),
                    ),
                  ),
                ],
                DashboardSection.savedSearches => [padded(const _SavedSearches())],
              },
            // Room for the "+" button.
            SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 96)),
          ],
        ),
      ),
    );
  }
}

/// Inbox card plus document count and sync state.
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
    final inbox = stats?.documentsInbox ?? (stats == null ? null : 0);
    final hasInbox = (inbox ?? 0) > 0;
    final (fg, bg) = hasInbox
        ? (scheme.onPrimaryContainer, scheme.primaryContainer)
        : (scheme.onSurface, settingsCardColor(scheme));

    final problem = sync.conflictCount > 0 || sync.lastError != null;
    final syncValue = sync.isSyncing
        ? l.syncing
        : sync.conflictCount > 0
        ? l.conflictsNeedAttention(sync.conflictCount)
        : sync.lastError != null
        ? l.syncFailedShort
        : pending > 0
        ? '$pending ${l.pendingChanges}'
        : formatRelative(context, sync.lastSuccess);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: bg,
          shape: RoundedRectangleBorder(borderRadius: Radii.all(Radii.xl)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.go(Routes.documents, extra: _inboxFilter),
            child: Padding(
              padding: const EdgeInsets.all(Insets.xl - 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.inbox_outlined, size: 20, color: fg),
                            const SizedBox(width: Insets.sm),
                            Text(l.inbox, style: theme.textTheme.titleSmall?.copyWith(color: fg)),
                          ],
                        ),
                        const SizedBox(height: Insets.sm),
                        Text(
                          inbox == null ? '—' : formatNumber(context, inbox),
                          style: theme.textTheme.displaySmall?.copyWith(color: fg, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: Insets.xs),
                        Text(
                          inbox == null ? l.inbox : (hasInbox ? l.inboxWaiting(inbox) : l.inboxAllDone),
                          style: theme.textTheme.bodyMedium?.copyWith(color: fg.withValues(alpha: 0.85)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Insets.md),
                  if (hasInbox)
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
                      child: Icon(Icons.arrow_forward, color: scheme.onPrimary),
                    )
                  else
                    Icon(Icons.task_alt, size: 44, color: scheme.primary),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: Insets.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.description_outlined,
                tone: SettingsTone.blue,
                label: l.documents,
                value: stats?.documentsTotal == null ? '—' : formatNumber(context, stats!.documentsTotal!),
                onTap: () => context.go(Routes.documents),
              ),
            ),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: _StatCard(
                icon: problem ? Icons.sync_problem : Icons.cloud_done_outlined,
                tone: problem ? SettingsTone.red : SettingsTone.green,
                label: l.syncedLabel,
                value: syncValue,
                busy: sync.isSyncing,
                onTap: () => context.push(Routes.sync),
                onLongPress: sync.isSyncing ? null : () => ref.read(syncControllerProvider.notifier).sync(manual: true),
              ),
            ),
          ],
        ),
        if (uploads > 0) ...[
          const SizedBox(height: Insets.sm),
          SettingsGroup(
            tone: SettingsTone.violet,
            children: [
              SettingsTile(
                icon: Icons.cloud_upload_outlined,
                title: l.activeUploads(uploads),
                onTap: () => context.push(Routes.uploads),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.tone,
    required this.label,
    required this.value,
    required this.onTap,
    this.onLongPress,
    this.busy = false,
  });

  final IconData icon;
  final SettingsTone tone;
  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: settingsCardColor(scheme),
      shape: RoundedRectangleBorder(borderRadius: Radii.all(Radii.xl)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              busy
                  ? const SizedBox.square(
                      dimension: 40,
                      child: Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(strokeWidth: 2.5)),
                    )
                  : SettingsIcon(icon, tone: tone),
              const SizedBox(height: Insets.md),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(label, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shortcuts to the archive structure.
class _QuickAccess extends StatelessWidget {
  const _QuickAccess();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    Widget item(IconData icon, SettingsTone tone, String label, VoidCallback onTap) => Expanded(
      child: InkWell(
        borderRadius: Radii.all(Radii.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Insets.md, horizontal: Insets.xs),
          child: Column(
            children: [
              SettingsIcon(icon, tone: tone),
              const SizedBox(height: Insets.sm),
              // Long words such as "Korrespondenten" shrink instead of being cut.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, maxLines: 1, textAlign: TextAlign.center, style: theme.textTheme.labelMedium),
              ),
            ],
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title: l.sectionQuickActions),
        Material(
          color: settingsCardColor(theme.colorScheme),
          shape: RoundedRectangleBorder(borderRadius: Radii.all(Radii.xl)),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(Insets.sm),
            child: Row(
              children: [
                item(
                  Icons.sell_outlined,
                  SettingsTone.orange,
                  l.tags,
                  () => context.push(Routes.labels(LabelKind.tag)),
                ),
                item(
                  Icons.person_outline,
                  SettingsTone.blue,
                  l.correspondents,
                  () => context.push(Routes.labels(LabelKind.correspondent)),
                ),
                item(
                  Icons.category_outlined,
                  SettingsTone.violet,
                  l.documentTypes,
                  () => context.push(Routes.labels(LabelKind.documentType)),
                ),
                item(Icons.mail_outline, SettingsTone.pink, l.letters, () => context.push(Routes.letters)),
              ],
            ),
          ),
        ),
      ],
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.md),
          child: SectionTitle(
            title: l.recentlyAdded,
            action: l.showAll,
            onAction: () => context.go(Routes.documents, extra: _recentlyAddedFilter),
          ),
        ),
        SizedBox(
          height: 216,
          child: docs.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : CarouselView(
                  itemExtent: 156,
                  shrinkExtent: 120,
                  padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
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
    final docs = state.items.take(5).toList();
    // The overview card already says when the inbox is empty.
    if (docs.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            title: state.total > 0 ? '${l.inbox} · ${state.total}' : l.inbox,
            action: l.showAll,
            onAction: () => context.go(Routes.documents, extra: _inboxFilter),
          ),
          _DocumentCards(documents: docs),
        ],
      ),
    );
  }
}

class _DocumentSection extends ConsumerWidget {
  const _DocumentSection({required this.title, required this.provider, this.onShowAll});

  final String title;
  final StreamProvider<List<PaperlessDocument>> provider;
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docs = ref.watch(provider).value ?? const [];
    if (docs.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(title: title, action: context.l10n.showAll, onAction: onShowAll),
          _DocumentCards(documents: docs.take(5).toList()),
        ],
      ),
    );
  }
}

/// Documents as a grouped card list.
class _DocumentCards extends StatelessWidget {
  const _DocumentCards({required this.documents});

  final List<PaperlessDocument> documents;

  @override
  Widget build(BuildContext context) => SettingsGroup(
    children: [for (final d in documents) DocumentTile(document: d, onTap: () => context.push(Routes.document(d.id)))],
  );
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
          SectionTitle(title: l.savedSearches),
          Wrap(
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
        ],
      ),
    );
  }
}
