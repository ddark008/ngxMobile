import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/errors/app_exception.dart';
import '../../domain/models/document.dart';
import '../../domain/models/document_filter.dart';

class DocumentListState {
  const DocumentListState({
    this.items = const [],
    this.total = 0,
    this.page = 0,
    this.hasMore = true,
    this.isLoading = true,
    this.isLoadingMore = false,
    this.error,
    this.fromCache = false,
  });

  final List<PaperlessDocument> items;
  final int total;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final Object? error;
  final bool fromCache;

  DocumentListState copyWith({
    List<PaperlessDocument>? items,
    int? total,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    Object? error,
    bool clearError = false,
    bool? fromCache,
  }) => DocumentListState(
    items: items ?? this.items,
    total: total ?? this.total,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    error: clearError ? null : (error ?? this.error),
    fromCache: fromCache ?? this.fromCache,
  );
}

/// Paginated document list for a filter (infinite scrolling).
final documentListProvider = NotifierProvider.autoDispose
    .family<DocumentListController, DocumentListState, DocumentFilter>(DocumentListController.new);

class DocumentListController extends Notifier<DocumentListState> {
  DocumentListController(this.filter);

  final DocumentFilter filter;
  static const pageSize = 25;
  int _generation = 0;

  @override
  DocumentListState build() {
    ref.watch(sessionProvider);
    final generation = ++_generation;
    Future.microtask(() => _load(1, generation));
    return const DocumentListState();
  }

  Future<void> refresh() async {
    final generation = ++_generation;
    state = state.copyWith(clearError: true, isLoading: state.items.isEmpty);
    await _load(1, generation);
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore || state.error != null) return;
    state = state.copyWith(isLoadingMore: true);
    await _load(state.page + 1, _generation);
  }

  Future<void> _load(int page, int generation) async {
    final session = ref.read(sessionProvider);
    if (session == null) return;
    try {
      final result = await session.documents.fetchPage(
        filter,
        page: page,
        pageSize: pageSize,
        inboxTagIds: ref.read(labelStoreProvider).inboxTagIds,
      );
      if (!ref.mounted || generation != _generation) return;
      ref.read(serverUnreachableProvider.notifier).report(result.fromCache);
      final items = page == 1 ? result.items : [...state.items, ...result.items];
      // De-duplicate (documents may shift between pages while paging).
      final seen = <int>{};
      state = DocumentListState(
        items: [
          for (final d in items)
            if (seen.add(d.id)) d,
        ],
        total: result.total,
        page: page,
        hasMore: result.hasMore,
        isLoading: false,
        fromCache: result.fromCache,
      );
    } catch (e) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(isLoading: false, isLoadingMore: false, error: AppException.from(e));
    }
  }

  /// Removes documents from the visible list immediately (after delete or
  /// when they no longer match, e.g. archived from the inbox).
  void removeLocally(Iterable<int> ids) {
    final set = ids.toSet();
    state = state.copyWith(
      items: state.items.where((d) => !set.contains(d.id)).toList(),
      total: (state.total - set.length).clamp(0, 1 << 31),
    );
  }
}
