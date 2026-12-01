import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/errors/app_exception.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/json.dart';
import '../../domain/models/custom_field.dart';
import '../../domain/models/document.dart';
import '../../domain/models/document_filter.dart';
import '../../domain/models/label.dart';
import '../../domain/models/sync_models.dart';
import '../../shared/widgets/custom_field_widgets.dart';
import '../../shared/widgets/document_thumbnail.dart';
import '../../shared/widgets/expressive_list.dart';
import '../../shared/widgets/label_chips.dart';
import '../../shared/widgets/states.dart';
import 'document_actions.dart';
import 'document_providers.dart';

class DocumentDetailPage extends ConsumerStatefulWidget {
  const DocumentDetailPage({super.key, required this.documentId});

  final int documentId;

  @override
  ConsumerState<DocumentDetailPage> createState() => _DocumentDetailPageState();
}

class _DocumentDetailPageState extends ConsumerState<DocumentDetailPage> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(sessionProvider)?.documents.recordOpened(widget.documentId));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cached = ref.watch(documentProvider(widget.documentId));
    final refresh = ref.watch(documentRefreshProvider(widget.documentId));
    final doc = cached.value;

    if (doc == null) {
      return Scaffold(
        appBar: AppBar(),
        body: switch (refresh) {
          AsyncError(:final error) =>
            AppException.from(error).kind == AppErrorKind.notFound
                ? EmptyState(icon: Icons.search_off, title: l.documentNotFound, message: l.documentNotFoundMessage)
                : ErrorState(error: error, onRetry: () => ref.invalidate(documentRefreshProvider(widget.documentId))),
          _ => const Center(child: CircularProgressIndicator()),
        },
      );
    }
    return _DetailScaffold(document: doc, refreshing: refresh.isLoading, refreshError: refresh.error);
  }
}

class _DetailScaffold extends ConsumerWidget {
  const _DetailScaffold({required this.document, required this.refreshing, this.refreshError});

  final PaperlessDocument document;
  final bool refreshing;
  final Object? refreshError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final doc = document;
    final isFavorite = ref.watch(favoriteIdsProvider.select((s) => s.value?.contains(doc.id) ?? false));
    final pinned = ref.watch(pinnedIdsProvider.select((s) => s.value?.contains(doc.id) ?? false));
    final pending = ref.watch(documentPendingProvider(doc.id));
    final offline = ref.watch(isOfflineProvider);
    final scheme = Theme.of(context).colorScheme;
    final background = settingsBackground(scheme);

    final tabs = [l.tabDetails, l.tabContent, l.tabNotes, l.tabHistory];
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          scrolledUnderElevation: 0,
          actions: [
            IconButton(
              tooltip: isFavorite ? l.removeFavorite : l.addFavorite,
              isSelected: isFavorite,
              icon: const Icon(Icons.star_outline_rounded),
              selectedIcon: Icon(Icons.star_rounded, color: scheme.tertiary),
              onPressed: () async {
                await toggleFavorite(ref, doc, !isFavorite);
                if (context.mounted) showSnack(context, isFavorite ? l.favoriteRemoved : l.favoriteAdded);
              },
            ),
            IconButton(
              tooltip: l.share,
              icon: const Icon(Icons.share_outlined),
              onPressed: () => shareDocument(context, ref, doc),
            ),
            MenuAnchor(
              builder: (context, controller, _) => IconButton(
                tooltip: l.moreActions,
                icon: const Icon(Icons.more_vert),
                onPressed: () => controller.isOpen ? controller.close() : controller.open(),
              ),
              menuChildren: [
                MenuItemButton(
                  leadingIcon: const Icon(Icons.edit_outlined),
                  onPressed: doc.userCanChange ? () => context.push(Routes.documentEdit(doc.id)) : null,
                  child: Text(l.edit),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.auto_stories_outlined),
                  onPressed: doc.userCanChange && doc.isPdf && !offline
                      ? () => context.push(Routes.documentPages(doc.id))
                      : null,
                  child: Text(l.editPages),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.download_outlined),
                  onPressed: () => saveDocumentToDevice(context, ref, doc),
                  child: Text(l.saveToDevice),
                ),
                if (doc.archivedFileName != null)
                  MenuItemButton(
                    leadingIcon: const Icon(Icons.file_present_outlined),
                    onPressed: offline ? null : () => saveDocumentToDevice(context, ref, doc, original: true),
                    child: Text(l.saveOriginal),
                  ),
                MenuItemButton(
                  leadingIcon: Icon(pinned ? Icons.offline_pin : Icons.offline_pin_outlined),
                  onPressed: !pinned && offline ? null : () => setOfflineAvailable(context, ref, [doc], !pinned),
                  child: Text(pinned ? l.removeOffline : l.makeAvailableOffline),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.archive_outlined),
                  onPressed: () => archiveDocuments(context, ref, [doc]),
                  child: Text(l.archive),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.link),
                  onPressed: offline ? null : () => createShareLink(context, ref, doc),
                  child: Text(l.createShareLink),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.open_in_browser),
                  onPressed: () => openInBrowser(ref, doc),
                  child: Text(l.openInBrowser),
                ),
                const Divider(),
                MenuItemButton(
                  leadingIcon: Icon(Icons.delete_outline, color: scheme.error),
                  onPressed: doc.userCanChange
                      ? () async {
                          if (await deleteDocuments(context, ref, [doc]) && context.mounted) context.pop();
                        }
                      : null,
                  child: Text(l.delete, style: TextStyle(color: doc.userCanChange ? scheme.error : null)),
                ),
              ],
            ),
          ],
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            if (refreshing) const SliverToBoxAdapter(child: LinearProgressIndicator(minHeight: 2)),
            if (refreshError != null && AppException.from(refreshError!).isConnectivityProblem)
              SliverToBoxAdapter(child: OfflineBanner(message: l.showingOfflineCopy)),
            if (pending.isNotEmpty) SliverToBoxAdapter(child: _PendingBanner(changes: pending)),
            SliverToBoxAdapter(child: _Header(document: doc)),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(
                TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  dividerColor: Colors.transparent,
                  tabs: [for (final t in tabs) Tab(text: t)],
                ),
                background,
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _DetailsTab(document: doc),
              _ContentTab(document: doc),
              _NotesTab(document: doc),
              _HistoryTab(document: doc),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.document});

  final PaperlessDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final store = ref.watch(labelStoreProvider);
    final doc = document;
    final correspondent = store.find(LabelKind.correspondent, doc.correspondentId);
    final tags = doc.tagIds.map((id) => store.tags[id]).whereType<Label>().toList();
    final available = ref.watch(documentOfflineAvailableProvider(doc.id)).value ?? false;
    final offline = ref.watch(isOfflineProvider);

    final type = store.find(LabelKind.documentType, doc.documentTypeId);
    Widget meta(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: Insets.xs),
      child: Row(
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.page, Insets.xs, Insets.page, Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                button: true,
                label: l.openDocument,
                child: GestureDetector(
                  onTap: offline && !available ? null : () => context.push(Routes.documentView(doc.id)),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: Radii.all(Radii.lg),
                      boxShadow: [
                        BoxShadow(
                          color: scheme.shadow.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: DocumentThumbnail(document: doc, width: 112, height: 150, radius: Radii.lg),
                  ),
                ),
              ),
              const SizedBox(width: Insets.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(
                      doc.title.isEmpty ? l.untitled : doc.title,
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 4,
                    ),
                    const SizedBox(height: Insets.xs),
                    meta(Icons.event_outlined, formatDate(context, doc.created)),
                    if (correspondent != null) meta(Icons.person_outline, correspondent.name),
                    if (type != null) meta(Icons.category_outlined, type.name),
                    if (tags.isNotEmpty) ...[
                      const SizedBox(height: Insets.sm),
                      TagPillRow(tags: tags, dense: false, maxCount: 12),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Insets.lg),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: offline && !available ? null : () => context.push(Routes.documentView(doc.id)),
                  icon: const Icon(Icons.chrome_reader_mode_outlined),
                  label: Text(l.open),
                ),
              ),
              if (doc.userCanChange) ...[
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => context.push(Routes.documentEdit(doc.id)),
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(l.edit),
                  ),
                ),
              ],
            ],
          ),
          if (offline && !available)
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm),
              child: Text(l.fileNotOffline, style: theme.textTheme.bodySmall?.copyWith(color: scheme.error)),
            ),
        ],
      ),
    );
  }
}

class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.changes});

  final List<PendingChange> changes;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final conflict = changes.any((c) => c.state == PendingChangeState.conflict);
    final failed = changes.any((c) => c.state == PendingChangeState.failed);
    final (bg, fg, icon, text) = conflict
        ? (scheme.errorContainer, scheme.onErrorContainer, Icons.call_split, l.pendingConflict)
        : failed
        ? (scheme.errorContainer, scheme.onErrorContainer, Icons.sync_problem, l.pendingFailed)
        : (scheme.secondaryContainer, scheme.onSecondaryContainer, Icons.cloud_upload_outlined, l.pendingSync);
    return Material(
      color: bg,
      child: InkWell(
        onTap: () => context.push(Routes.sync),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.page, vertical: Insets.md),
          child: Row(
            children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: Insets.md),
              Expanded(
                child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: fg)),
              ),
              Icon(Icons.chevron_right, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate(this.tabBar, this.color);

  final TabBar tabBar;
  final Color color;

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) =>
      Material(color: color, child: tabBar);

  @override
  bool shouldRebuild(_TabBarDelegate old) => old.tabBar != tabBar || old.color != color;
}

class _DetailsTab extends ConsumerWidget {
  const _DetailsTab({required this.document});

  final PaperlessDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final store = ref.watch(labelStoreProvider);
    final doc = document;
    final metadata = ref.watch(documentMetadataProvider(doc.id));
    final meta = metadata.value;
    final fields = ref.watch(customFieldsProvider).value ?? const <int, CustomField>{};

    Widget labelRow(IconData icon, String title, LabelKind kind, int? id) {
      final label = store.find(kind, id);
      return _InfoRow(
        icon: icon,
        title: title,
        value: label?.name ?? l.notAssigned,
        onTap: label == null ? null : () => context.push(Routes.labelDocuments(kind, label.id)),
      );
    }

    final custom = [
      for (final v in doc.customFields)
        if (fields[v.fieldId] case final field?) _customFieldRow(context, field, v.value),
    ];
    final tags = [for (final id in doc.tagIds) ?store.tags[id]];

    return ListView(
      padding: EdgeInsets.fromLTRB(Insets.md, Insets.md, Insets.md, MediaQuery.paddingOf(context).bottom + Insets.xl),
      children: [
        SettingsGroup(
          title: l.detailsAssignment,
          tone: SettingsTone.blue,
          children: [
            labelRow(Icons.person_outline, l.correspondent, LabelKind.correspondent, doc.correspondentId),
            labelRow(Icons.category_outlined, l.documentType, LabelKind.documentType, doc.documentTypeId),
            labelRow(Icons.folder_outlined, l.storagePath, LabelKind.storagePath, doc.storagePathId),
            _InfoRow(
              icon: Icons.tag,
              title: l.asn,
              value: doc.archiveSerialNumber?.toString() ?? l.notAssigned,
              copyable: doc.archiveSerialNumber != null,
            ),
            if (tags.isNotEmpty)
              ListTile(
                leading: const SettingsIcon(Icons.sell_outlined),
                title: Text(l.tags, style: _InfoRow.titleStyle(context)),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: Insets.xs),
                  child: Wrap(
                    spacing: Insets.sm,
                    runSpacing: Insets.sm,
                    children: [
                      for (final tag in tags)
                        ActionChip(
                          avatar: CircleAvatar(backgroundColor: tag.color, radius: 6),
                          label: Text(tag.name),
                          onPressed: () => context.push(Routes.labelDocuments(LabelKind.tag, tag.id)),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (custom.isNotEmpty) SettingsGroup(title: l.customFields, tone: SettingsTone.violet, children: custom),
        SettingsGroup(
          title: l.detailsDates,
          tone: SettingsTone.green,
          children: [
            _InfoRow(icon: Icons.event_outlined, title: l.created, value: formatDate(context, doc.created)),
            _InfoRow(icon: Icons.add_circle_outline, title: l.added, value: formatDateTime(context, doc.added)),
            _InfoRow(icon: Icons.update, title: l.modified, value: formatDateTime(context, doc.modified)),
          ],
        ),
        SettingsGroup(
          title: l.detailsFile,
          tone: SettingsTone.neutral,
          children: [
            if (doc.pageCount != null)
              _InfoRow(icon: Icons.auto_stories_outlined, title: l.pages, value: '${doc.pageCount}'),
            _InfoRow(
              icon: Icons.insert_drive_file_outlined,
              title: l.originalFile,
              value: doc.originalFileName ?? '—',
              subtitle: [
                meta?.originalMimeType ?? doc.mimeType,
                if (meta?.originalSize != null) formatBytes(context, meta!.originalSize!),
              ].whereType<String>().join(' · '),
            ),
            if (meta?.hasArchiveVersion ?? doc.archivedFileName != null)
              _InfoRow(
                icon: Icons.picture_as_pdf_outlined,
                title: l.archivedFile,
                value: doc.archivedFileName ?? 'PDF/A',
                subtitle: meta?.archiveSize == null ? null : formatBytes(context, meta!.archiveSize!),
              ),
            if (meta?.originalChecksum != null)
              _InfoRow(icon: Icons.fingerprint, title: l.checksum, value: meta!.originalChecksum!, copyable: true),
            if (meta?.lang != null) _InfoRow(icon: Icons.translate, title: l.language, value: meta!.lang!),
            _InfoRow(icon: Icons.numbers, title: l.documentId, value: '${doc.id}', copyable: true),
          ],
        ),
      ],
    );
  }
}

Widget _customFieldRow(BuildContext context, CustomField field, Object? value) {
  final theme = Theme.of(context);
  if (field.type == CustomFieldType.documentLink && asIntList(value).isNotEmpty) {
    return ListTile(
      leading: SettingsIcon(customFieldIcon(field.type)),
      title: Text(field.name, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      subtitle: Wrap(
        spacing: Insets.xs,
        runSpacing: Insets.xs,
        children: [
          for (final id in asIntList(value))
            ActionChip(
              avatar: const Icon(Icons.description_outlined, size: 18),
              label: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: LinkedDocumentTitle(documentId: id),
              ),
              onPressed: () => context.push(Routes.document(id)),
            ),
        ],
      ),
    );
  }
  final text = formatCustomFieldValue(context, field, value);
  final url = field.type == CustomFieldType.url ? Uri.tryParse('${value ?? ''}') : null;
  return _InfoRow(
    icon: customFieldIcon(field.type),
    title: field.name,
    value: text,
    copyable: text != context.l10n.notAssigned && field.type != CustomFieldType.boolean,
    onTap: url != null && url.hasScheme ? () => openExternalUrl(url) : null,
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    this.subtitle,
    this.onTap,
    this.copyable = false,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool copyable;

  static TextStyle? titleStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unset = value == context.l10n.notAssigned;
    return ListTile(
      leading: SettingsIcon(icon),
      title: Text(title, style: titleStyle(context)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(color: unset ? scheme.onSurfaceVariant : scheme.onSurface),
          ),
          if (subtitle != null && subtitle!.isNotEmpty)
            Text(subtitle!, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
      trailing: onTap != null
          ? const Icon(Icons.chevron_right)
          : copyable
          ? IconButton(
              tooltip: context.l10n.copy,
              icon: const Icon(Icons.copy, size: 18),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                showSnack(context, context.l10n.copied);
              },
            )
          : null,
      onTap: onTap,
    );
  }
}

class _ContentTab extends StatelessWidget {
  const _ContentTab({required this.document});

  final PaperlessDocument document;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final content = document.content?.trim() ?? '';
    if (content.isEmpty) {
      return EmptyState(icon: Icons.text_snippet_outlined, title: l.noContent, message: l.noContentMessage);
    }
    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.fromLTRB(Insets.page, Insets.lg, Insets.page, MediaQuery.paddingOf(context).bottom + 88),
          children: [SelectableText(content, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5))],
        ),
        Positioned(
          right: Insets.lg,
          bottom: MediaQuery.paddingOf(context).bottom + Insets.lg,
          child: FloatingActionButton.small(
            heroTag: 'copy-content',
            tooltip: l.copyContent,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: content));
              showSnack(context, l.copied);
            },
            child: const Icon(Icons.copy),
          ),
        ),
      ],
    );
  }
}

class _NotesTab extends ConsumerStatefulWidget {
  const _NotesTab({required this.document});

  final PaperlessDocument document;

  @override
  ConsumerState<_NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends ConsumerState<_NotesTab> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _saving = true);
    try {
      await ref.read(documentNotesProvider(widget.document.id).notifier).add(text);
      _controller.clear();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final notes = ref.watch(documentNotesProvider(widget.document.id));
    final offline = ref.watch(isOfflineProvider);
    return Column(
      children: [
        Expanded(
          child: switch (notes) {
            AsyncData(:final value) when value.isEmpty => EmptyState(
              icon: Icons.sticky_note_2_outlined,
              title: l.noNotes,
              message: l.noNotesMessage,
            ),
            AsyncData(:final value) => ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: Insets.sm),
              itemCount: value.length,
              separatorBuilder: (_, _) => const Divider(indent: Insets.page, endIndent: Insets.page),
              itemBuilder: (context, i) {
                final note = value[i];
                return ListTile(
                  title: SelectableText(note.note),
                  subtitle: Text([note.user, formatDateTime(context, note.created)].whereType<String>().join(' · ')),
                  trailing: IconButton(
                    tooltip: l.delete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: offline
                        ? null
                        : () async {
                            final ok = await confirm(
                              context,
                              title: l.deleteNote,
                              message: l.deleteNoteMessage,
                              confirmLabel: l.delete,
                              destructive: true,
                            );
                            if (!ok) return;
                            try {
                              await ref.read(documentNotesProvider(widget.document.id).notifier).remove(note);
                            } catch (e) {
                              if (context.mounted) showErrorSnack(context, e);
                            }
                          },
                  ),
                );
              },
            ),
            AsyncError(:final error) => ErrorState(
              error: error,
              onRetry: () => ref.invalidate(documentNotesProvider(widget.document.id)),
            ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.sm, Insets.sm),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !offline,
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(hintText: offline ? l.notesOffline : l.addNote),
                  ),
                ),
                const SizedBox(width: Insets.sm),
                IconButton.filled(
                  tooltip: l.addNote,
                  onPressed: _saving || offline ? null : _add,
                  icon: _saving
                      ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HistoryTab extends ConsumerWidget {
  const _HistoryTab({required this.document});

  final PaperlessDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final history = ref.watch(documentHistoryProvider(document.id));
    final store = ref.watch(labelStoreProvider);
    return switch (history) {
      AsyncData(:final value) when value.isEmpty => EmptyState(icon: Icons.history, title: l.noHistory),
      AsyncData(:final value) => ListView.builder(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + Insets.xl),
        itemCount: value.length,
        itemBuilder: (context, i) => _HistoryEntryTile(entry: value[i], store: store),
      ),
      AsyncError(:final error) =>
        AppException.from(error).kind == AppErrorKind.notFound ||
                AppException.from(error).kind == AppErrorKind.forbidden
            ? EmptyState(
                icon: Icons.history_toggle_off,
                title: l.historyUnavailable,
                message: l.historyUnavailableMessage,
              )
            : ErrorState(error: error, onRetry: () => ref.invalidate(documentHistoryProvider(document.id))),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _HistoryEntryTile extends StatelessWidget {
  const _HistoryEntryTile({required this.entry, required this.store});

  final DocumentHistoryEntry entry;
  final LabelStore store;

  String _fieldName(AppLocalizations l, String field) => switch (field) {
    'title' => l.title,
    'created' => l.created,
    'correspondent' => l.correspondent,
    'document_type' => l.documentType,
    'storage_path' => l.storagePath,
    'tags' => l.tags,
    'archive_serial_number' => l.asn,
    'content' => l.tabContent,
    'owner' => l.owner,
    _ => field,
  };

  /// Resolves label ids in history values to names.
  String _value(String field, String raw) {
    final kind = switch (field) {
      'correspondent' => LabelKind.correspondent,
      'document_type' => LabelKind.documentType,
      'storage_path' => LabelKind.storagePath,
      _ => null,
    };
    if (raw == 'None' || raw.isEmpty) return '—';
    final id = int.tryParse(raw);
    if (kind != null && id != null) return store.find(kind, id)?.name ?? raw;
    return raw.length > 120 ? '${raw.substring(0, 120)}…' : raw;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final icon = switch (entry.action) {
      'create' => Icons.add_circle_outline,
      'delete' => Icons.remove_circle_outline,
      _ => Icons.edit_outlined,
    };
    return ListTile(
      leading: Icon(icon),
      title: Text(
        '${switch (entry.action) {
          'create' => l.historyCreated,
          'delete' => l.historyDeleted,
          _ => l.historyUpdated,
        }}${entry.actor != null ? ' · ${entry.actor}' : ''}',
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formatDateTime(context, entry.timestamp), style: theme.textTheme.bodySmall),
          for (final change in entry.changes.entries)
            if (change.key != 'modified' && change.key != 'checksum' && change.key != 'filename')
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  change.key == 'tags'
                      ? '${_fieldName(l, change.key)}: ${change.value.$1 == 'add'
                            ? '+'
                            : change.value.$1 == 'remove'
                            ? '−'
                            : ''}${change.value.$2}'
                      : '${_fieldName(l, change.key)}: ${_value(change.key, change.value.$1)} → ${_value(change.key, change.value.$2)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
                ),
              ),
        ],
      ),
    );
  }
}

/// Opens the documents list filtered by a label.
DocumentFilter labelFilter(LabelKind kind, int id) => switch (kind) {
  LabelKind.tag => DocumentFilter(tagIds: {id}),
  LabelKind.correspondent => DocumentFilter(correspondentIds: {id}),
  LabelKind.documentType => DocumentFilter(documentTypeIds: {id}),
  LabelKind.storagePath => DocumentFilter(storagePathIds: {id}),
};
