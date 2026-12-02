import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/document_filter.dart';
import '../../shared/widgets/expressive_list.dart';
import 'document_list_view.dart';
import 'filter_bar.dart';
import 'selection_app_bar.dart';

class DocumentsPage extends ConsumerStatefulWidget {
  const DocumentsPage({super.key, this.initialFilter});

  final DocumentFilter? initialFilter;

  @override
  ConsumerState<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends ConsumerState<DocumentsPage> {
  late DocumentFilter _filter = widget.initialFilter ?? ref.read(settingsProvider).defaultFilter;
  final _selection = DocumentSelection();

  @override
  void initState() {
    super.initState();
    _selection.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(DocumentsPage old) {
    super.didUpdateWidget(old);
    if (widget.initialFilter != null && widget.initialFilter != old.initialFilter) {
      _filter = widget.initialFilter!;
    }
  }

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  void _setFilter(DocumentFilter f) => setState(() {
    _filter = f;
    _selection.clear();
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final layout = ref.watch(settingsProvider.select((s) => s.listLayout));
    final background = settingsBackground(Theme.of(context).colorScheme);

    return PopScope(
      canPop: !_selection.active,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selection.clear();
      },
      child: Scaffold(
        backgroundColor: background,
        appBar: _selection.active
            ? SelectionAppBar(selection: _selection, filter: _filter)
            : AppBar(
                backgroundColor: background,
                scrolledUnderElevation: 0,
                title: Text(l.navDocuments),
                actions: [
                  IconButton(
                    tooltip: l.navSearch,
                    icon: const Icon(Icons.search),
                    onPressed: () => context.go(Routes.search),
                  ),
                  SortMenuButton(filter: _filter, onChanged: _setFilter),
                  IconButton(
                    tooltip: l.changeLayout,
                    icon: Icon(switch (layout) {
                      DocumentListLayout.comfortable => Icons.view_agenda_outlined,
                      DocumentListLayout.compact => Icons.view_headline,
                      DocumentListLayout.grid => Icons.grid_view_outlined,
                    }),
                    onPressed: () => ref
                        .read(settingsProvider.notifier)
                        .update(
                          (s) => s.copyWith(
                            listLayout:
                                DocumentListLayout.values[(layout.index + 1) % DocumentListLayout.values.length],
                          ),
                        ),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(52),
                  child: FilterBar(filter: _filter, onChanged: _setFilter),
                ),
              ),
        floatingActionButton: _selection.active || !WindowSize.of(context).isCompact
            ? null
            : FloatingActionButton.extended(
                heroTag: 'documents-upload',
                onPressed: () => context.push(Routes.upload),
                icon: const Icon(Icons.upload_file_outlined),
                label: Text(l.upload),
              ),
        body: DocumentListView(filter: _filter, selection: _selection),
      ),
    );
  }
}
