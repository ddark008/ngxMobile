import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/document.dart';
import '../../domain/models/document_filter.dart';
import '../../shared/widgets/document_tile.dart';
import '../../shared/widgets/expressive_list.dart';
import '../../shared/widgets/states.dart';
import 'document_list_controller.dart';

/// Selected documents of a list (multi-selection mode).
class DocumentSelection extends ChangeNotifier {
  final Map<int, PaperlessDocument> _selected = {};

  bool get active => _selected.isNotEmpty;
  int get count => _selected.length;
  List<PaperlessDocument> get documents => _selected.values.toList();
  bool contains(int id) => _selected.containsKey(id);

  void toggle(PaperlessDocument doc) {
    if (_selected.remove(doc.id) == null) _selected[doc.id] = doc;
    notifyListeners();
  }

  void selectAll(Iterable<PaperlessDocument> docs) {
    for (final d in docs) {
      _selected[d.id] = d;
    }
    notifyListeners();
  }

  void clear() {
    if (_selected.isEmpty) return;
    _selected.clear();
    notifyListeners();
  }
}

class DocumentListView extends ConsumerStatefulWidget {
  const DocumentListView({
    super.key,
    required this.filter,
    this.selection,
    this.emptyState,
    this.showHighlights = false,
    this.header,
  });

  final DocumentFilter filter;
  final DocumentSelection? selection;
  final Widget? emptyState;
  final bool showHighlights;

  /// Optional sliver placed above the list (e.g. a filter bar).
  final Widget? header;

  @override
  ConsumerState<DocumentListView> createState() => _DocumentListViewState();
}

class _DocumentListViewState extends ConsumerState<DocumentListView> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    widget.selection?.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(DocumentListView old) {
    super.didUpdateWidget(old);
    if (old.selection != widget.selection) {
      old.selection?.removeListener(_rebuild);
      widget.selection?.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    widget.selection?.removeListener(_rebuild);
    _scroll.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  void _onScroll() {
    if (_scroll.position.extentAfter < 600) {
      ref.read(documentListProvider(widget.filter).notifier).loadMore();
    }
  }

  void _open(PaperlessDocument doc) {
    final selection = widget.selection;
    if (selection != null && selection.active) {
      selection.toggle(doc);
    } else {
      context.push(Routes.document(doc.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = ref.watch(documentListProvider(widget.filter));
    final controller = ref.read(documentListProvider(widget.filter).notifier);
    final layout = ref.watch(settingsProvider.select((s) => s.listLayout));
    final selection = widget.selection;

    Widget body;
    if (state.isLoading && state.items.isEmpty) {
      body = DocumentListSkeleton(compact: layout == DocumentListLayout.compact);
    } else if (state.error != null && state.items.isEmpty) {
      body = ErrorState(error: state.error!, onRetry: controller.refresh);
    } else if (state.items.isEmpty) {
      body =
          widget.emptyState ??
          EmptyState(
            icon: Icons.description_outlined,
            title: l.noDocuments,
            message: widget.filter.isEmpty ? l.noDocumentsMessage : l.noDocumentsForFilter,
          );
    } else {
      body = _list(state, layout, selection);
    }

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (widget.header != null) widget.header!,
          if (state.fromCache) const SliverToBoxAdapter(child: OfflineBanner()),
          if (state.items.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Insets.xl, Insets.sm, Insets.xl, Insets.xs),
                child: Text(
                  l.documentCount(state.total),
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          if (state.items.isEmpty) SliverFillRemaining(hasScrollBody: true, child: body) else body,
          if (state.isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(Insets.lg),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          if (state.error != null && state.items.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(Insets.lg),
                child: Center(
                  child: TextButton.icon(
                    onPressed: () async {
                      await controller.refresh();
                    },
                    icon: const Icon(Icons.refresh),
                    label: Text(l.retry),
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: 96 + MediaQuery.paddingOf(context).bottom)),
        ],
      ),
    );
  }

  Widget _list(DocumentListState state, DocumentListLayout layout, DocumentSelection? selection) {
    Widget item(PaperlessDocument listDoc, Widget Function(PaperlessDocument doc) build) => Consumer(
      builder: (context, ref, _) {
        // Live updates from the local database (edits, deletes).
        final live = ref.watch(documentProvider(listDoc.id));
        if (live is AsyncData<PaperlessDocument?> && live.value == null) return const SizedBox.shrink();
        final doc = live.value ?? listDoc;
        // Keep search highlights of the list item.
        return build(listDoc.searchHit == null || identical(doc, listDoc) ? doc : _withHit(doc, listDoc));
      },
    );

    if (layout == DocumentListLayout.grid) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(Insets.md, Insets.xs, Insets.md, 0),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            childAspectRatio: 0.66,
            mainAxisSpacing: Insets.sm,
            crossAxisSpacing: Insets.sm,
          ),
          itemCount: state.items.length,
          itemBuilder: (context, i) => KeyedSubtree(
            key: ValueKey(state.items[i].id),
            child: item(
              state.items[i],
              (doc) => DocumentGridTile(
                document: doc,
                selectionMode: selection?.active ?? false,
                selected: selection?.contains(doc.id) ?? false,
                onTap: () => _open(doc),
                onLongPress: selection == null ? null : () => selection.toggle(doc),
              ),
            ),
          ),
        ),
      );
    }

    // Grouped cards; sorted by a date, one group per month.
    final items = state.items;
    DateTime? month(PaperlessDocument d) {
      final date = switch (widget.filter.sortField) {
        SortField.created => d.created,
        SortField.added => d.added,
        SortField.modified => d.modified,
        _ => null,
      };
      if (date == null) return null;
      final local = date.toLocal();
      return DateTime(local.year, local.month);
    }

    final grouped = items.any((d) => month(d) != null);
    final theme = Theme.of(context);
    final cardColor = settingsCardColor(theme.colorScheme);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.md),
      sliver: SliverList.builder(
        itemCount: items.length,
        itemBuilder: (context, i) {
          final key = grouped ? month(items[i]) : null;
          final first = i == 0 || (grouped && key != month(items[i - 1]));
          final last = i == items.length - 1 || (grouped && key != month(items[i + 1]));
          final card = Material(
            color: cardColor,
            clipBehavior: Clip.antiAlias,
            shape: groupedItemShape(first: first, last: last),
            child: item(
              items[i],
              (doc) => DocumentTile(
                document: doc,
                layout: layout,
                showHighlights: widget.showHighlights,
                selectionMode: selection?.active ?? false,
                selected: selection?.contains(doc.id) ?? false,
                onTap: () => _open(doc),
                onLongPress: selection == null ? null : () => selection.toggle(doc),
              ),
            ),
          );
          return Padding(
            key: ValueKey(items[i].id),
            padding: EdgeInsets.only(top: first ? 0 : groupedItemGap, bottom: last ? Insets.md : 0),
            child: first && key != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, Insets.sm),
                        child: Semantics(
                          header: true,
                          child: Text(
                            formatMonth(context, key),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      card,
                    ],
                  )
                : card,
          );
        },
      ),
    );
  }

  static PaperlessDocument _withHit(PaperlessDocument doc, PaperlessDocument hit) => PaperlessDocument(
    id: doc.id,
    title: doc.title,
    created: doc.created,
    added: doc.added,
    modified: doc.modified,
    correspondentId: doc.correspondentId,
    documentTypeId: doc.documentTypeId,
    storagePathId: doc.storagePathId,
    tagIds: doc.tagIds,
    archiveSerialNumber: doc.archiveSerialNumber,
    originalFileName: doc.originalFileName,
    archivedFileName: doc.archivedFileName,
    mimeType: doc.mimeType,
    pageCount: doc.pageCount,
    notesCount: doc.notesCount,
    searchHit: hit.searchHit,
  );
}
