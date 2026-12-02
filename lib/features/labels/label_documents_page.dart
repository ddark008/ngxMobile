import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../domain/models/document_filter.dart';
import '../../domain/models/label.dart';
import '../../shared/widgets/expressive_list.dart';
import '../../shared/widgets/label_picker.dart';
import '../documents/document_detail_page.dart';
import '../documents/document_list_view.dart';
import '../documents/filter_bar.dart';
import '../documents/selection_app_bar.dart';

/// Documents of one tag / correspondent / type / storage path.
class LabelDocumentsPage extends ConsumerStatefulWidget {
  const LabelDocumentsPage({super.key, required this.kind, required this.labelId});

  final LabelKind kind;
  final int labelId;

  @override
  ConsumerState<LabelDocumentsPage> createState() => _LabelDocumentsPageState();
}

class _LabelDocumentsPageState extends ConsumerState<LabelDocumentsPage> {
  late DocumentFilter _filter = labelFilter(widget.kind, widget.labelId);
  final _selection = DocumentSelection();

  @override
  void initState() {
    super.initState();
    _selection.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final label = ref.watch(labelStoreProvider).find(widget.kind, widget.labelId);
    return PopScope(
      canPop: !_selection.active,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selection.clear();
      },
      child: Scaffold(
        backgroundColor: settingsBackground(Theme.of(context).colorScheme),
        appBar: _selection.active
            ? SelectionAppBar(selection: _selection, filter: _filter)
            : AppBar(
                backgroundColor: settingsBackground(Theme.of(context).colorScheme),
                scrolledUnderElevation: 0,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label?.name ?? '…'),
                    Text(labelKindName(l, widget.kind), style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                actions: [SortMenuButton(filter: _filter, onChanged: (f) => setState(() => _filter = f))],
              ),
        body: DocumentListView(filter: _filter, selection: _selection),
      ),
    );
  }
}
