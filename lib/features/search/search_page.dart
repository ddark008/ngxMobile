import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/document_filter.dart';
import '../../shared/widgets/states.dart';
import '../documents/document_list_view.dart';
import '../documents/filter_bar.dart';
import '../documents/selection_app_bar.dart';

/// Central search: Paperless full-text index (with ranking and highlights),
/// title/content matching, combinable filters, history and saved searches.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, this.initialFilter});

  final DocumentFilter? initialFilter;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late final _controller = TextEditingController(text: widget.initialFilter?.text ?? '');
  final _focus = FocusNode();
  final _selection = DocumentSelection();
  late DocumentFilter _filter =
      widget.initialFilter ?? const DocumentFilter(searchMode: SearchMode.fullText, sortField: SortField.score);
  Timer? _debounce;
  Timer? _suggestDebounce;
  List<String> _suggestions = const [];

  @override
  void initState() {
    super.initState();
    _selection.addListener(() => setState(() {}));
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(SearchPage old) {
    super.didUpdateWidget(old);
    final f = widget.initialFilter;
    if (f != null && f != old.initialFilter) {
      _filter = f;
      _controller.text = f.text;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _suggestDebounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    _selection.dispose();
    super.dispose();
  }

  void _setFilter(DocumentFilter f) => setState(() {
    _filter = f;
    _selection.clear();
  });

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () => _setFilter(_filter.copyWith(text: value.trim())));
    _suggestDebounce?.cancel();
    final word = value.split(RegExp(r'\s+')).last;
    if (word.length < 2 || ref.read(isOfflineProvider)) {
      setState(() => _suggestions = const []);
      return;
    }
    _suggestDebounce = Timer(const Duration(milliseconds: 250), () async {
      try {
        final result = await ref.read(sessionProvider)?.api.autocomplete(word) ?? const <String>[];
        if (mounted && _controller.text.endsWith(word)) setState(() => _suggestions = result);
      } catch (_) {
        if (mounted) setState(() => _suggestions = const []);
      }
    });
  }

  void _submit(String value) {
    _debounce?.cancel();
    final text = value.trim();
    _focus.unfocus();
    setState(() => _suggestions = const []);
    _setFilter(_filter.copyWith(text: text));
    if (text.isNotEmpty) ref.read(searchStoreProvider)?.addToHistory(text);
  }

  void _applySuggestion(String word) {
    final parts = _controller.text.split(RegExp(r'\s+'))..removeLast();
    final text = [...parts, word].join(' ');
    _controller.text = '$text ';
    _controller.selection = TextSelection.collapsed(offset: _controller.text.length);
    _submit(text);
  }

  Future<void> _saveSearch() async {
    final l = context.l10n;
    final name = TextEditingController(text: _filter.text);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.saveSearch),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: InputDecoration(labelText: l.name),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, name.text), child: Text(l.save)),
        ],
      ),
    );
    name.dispose();
    if (result == null || result.trim().isEmpty) return;
    await ref.read(searchStoreProvider)?.save(result, _filter);
    if (mounted) showSnack(context, l.searchSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hasQuery = !_filter.isEmpty;
    final showSuggestions = _focus.hasFocus && _suggestions.isNotEmpty;

    return PopScope(
      canPop: !_selection.active,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selection.clear();
      },
      child: Scaffold(
        appBar: _selection.active
            ? SelectionAppBar(selection: _selection, filter: _filter)
            : AppBar(
                titleSpacing: Insets.sm,
                title: SearchBar(
                  controller: _controller,
                  focusNode: _focus,
                  hintText: _filter.searchMode == SearchMode.fullText ? l.searchFullTextHint : l.searchDocuments,
                  leading: const Icon(Icons.search),
                  textInputAction: TextInputAction.search,
                  onChanged: _onChanged,
                  onSubmitted: _submit,
                  trailing: [
                    if (_controller.text.isNotEmpty)
                      IconButton(
                        tooltip: l.clear,
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _controller.clear();
                          _submit('');
                        },
                      ),
                  ],
                ),
                actions: [
                  MenuAnchor(
                    builder: (context, c, _) => IconButton(
                      tooltip: l.searchMode,
                      icon: const Icon(Icons.tune),
                      onPressed: () => c.isOpen ? c.close() : c.open(),
                    ),
                    menuChildren: [
                      for (final (mode, label) in [
                        (SearchMode.fullText, l.searchModeFullText),
                        (SearchMode.titleContent, l.searchModeTitleContent),
                        (SearchMode.title, l.searchModeTitle),
                      ])
                        MenuItemButton(
                          leadingIcon: Icon(
                            _filter.searchMode == mode ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                          ),
                          onPressed: () => _setFilter(
                            _filter.copyWith(
                              searchMode: mode,
                              sortField: mode == SearchMode.fullText
                                  ? SortField.score
                                  : (_filter.sortField == SortField.score ? SortField.created : null),
                            ),
                          ),
                          child: Text(label),
                        ),
                      const Divider(),
                      MenuItemButton(
                        leadingIcon: const Icon(Icons.bookmark_add_outlined),
                        onPressed: hasQuery ? _saveSearch : null,
                        child: Text(l.saveSearch),
                      ),
                    ],
                  ),
                  SortMenuButton(
                    filter: _filter,
                    onChanged: _setFilter,
                    includeRelevance: _filter.searchMode == SearchMode.fullText,
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(48),
                  child: FilterBar(filter: _filter, onChanged: _setFilter),
                ),
              ),
        body: Stack(
          children: [
            if (hasQuery)
              DocumentListView(
                filter: _filter,
                selection: _selection,
                showHighlights: _filter.searchMode == SearchMode.fullText,
                emptyState: EmptyState(icon: Icons.search_off, title: l.noResults, message: l.noResultsMessage),
              )
            else
              _SearchStart(
                onQuery: (q) {
                  _controller.text = q;
                  _submit(q);
                },
                onFilter: (f) {
                  _controller.text = f.text;
                  _setFilter(f);
                },
              ),
            if (showSuggestions)
              Positioned(
                left: Insets.page,
                right: Insets.page,
                top: 0,
                child: Material(
                  elevation: 3,
                  borderRadius: Radii.all(Radii.md),
                  color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final s in _suggestions)
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.north_west, size: 18),
                          title: Text(s),
                          onTap: () => _applySuggestion(s),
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

class _SearchStart extends ConsumerWidget {
  const _SearchStart({required this.onQuery, required this.onFilter});

  final ValueChanged<String> onQuery;
  final ValueChanged<DocumentFilter> onFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final history = ref.watch(searchHistoryProvider).value ?? const [];
    final saved = ref.watch(savedSearchesProvider).value ?? const [];
    final store = ref.watch(searchStoreProvider);

    return ListView(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + Insets.xl),
      children: [
        if (saved.isNotEmpty) ...[
          SectionHeader(title: l.savedSearches),
          for (final s in saved)
            ListTile(
              leading: const Icon(Icons.saved_search),
              title: Text(s.name),
              subtitle: s.filter.text.isEmpty
                  ? null
                  : Text(s.filter.text, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => onFilter(s.filter),
              trailing: IconButton(
                tooltip: l.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => store?.delete(s.id),
              ),
            ),
        ],
        if (history.isNotEmpty) ...[
          SectionHeader(
            title: l.recentSearches,
            trailing: TextButton(onPressed: () => store?.clearHistory(), child: Text(l.clearHistory)),
          ),
          for (final q in history)
            ListTile(
              leading: const Icon(Icons.history),
              title: Text(q),
              onTap: () => onQuery(q),
              trailing: IconButton(
                tooltip: l.remove,
                icon: const Icon(Icons.close),
                onPressed: () => store?.removeFromHistory(q),
              ),
            ),
        ],
        SectionHeader(title: l.searchTips),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.page),
          child: Text(
            l.searchTipsBody,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
