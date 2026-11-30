import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../domain/models/document_filter.dart';
import '../../domain/models/label.dart';
import 'document_actions.dart';
import 'document_list_controller.dart';
import 'document_list_view.dart';

/// Contextual app bar shown while documents are selected.
class SelectionAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const SelectionAppBar({super.key, required this.selection, required this.filter});

  final DocumentSelection selection;
  final DocumentFilter filter;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final docs = selection.documents;
    final offline = ref.watch(isOfflineProvider);

    Future<void> after(Future<bool> action, {bool removes = false}) async {
      final ok = await action;
      if (!ok) return;
      if (removes) ref.read(documentListProvider(filter).notifier).removeLocally(docs.map((d) => d.id));
      selection.clear();
    }

    return AppBar(
      backgroundColor: scheme.secondaryContainer,
      foregroundColor: scheme.onSecondaryContainer,
      leading: IconButton(tooltip: l.clearSelection, icon: const Icon(Icons.close), onPressed: selection.clear),
      title: Text(l.selectedCount(selection.count)),
      actions: [
        IconButton(
          tooltip: l.selectAll,
          icon: const Icon(Icons.select_all),
          onPressed: () => selection.selectAll(ref.read(documentListProvider(filter)).items),
        ),
        IconButton(
          tooltip: l.editTags,
          icon: const Icon(Icons.sell_outlined),
          onPressed: () => after(bulkEditTags(context, ref, docs)),
        ),
        MenuAnchor(
          builder: (context, controller, _) => IconButton(
            tooltip: l.moreActions,
            icon: const Icon(Icons.more_vert),
            onPressed: () => controller.isOpen ? controller.close() : controller.open(),
          ),
          menuChildren: [
            MenuItemButton(
              leadingIcon: const Icon(Icons.person_outline),
              onPressed: () => after(bulkSetLabel(context, ref, docs, LabelKind.correspondent)),
              child: Text(l.setCorrespondent),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.category_outlined),
              onPressed: () => after(bulkSetLabel(context, ref, docs, LabelKind.documentType)),
              child: Text(l.setDocumentType),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.folder_outlined),
              onPressed: () => after(bulkSetLabel(context, ref, docs, LabelKind.storagePath)),
              child: Text(l.setStoragePath),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.rotate_right),
              onPressed: offline ? null : () => after(rotateDocuments(context, ref, docs)),
              child: Text(l.rotate),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.merge),
              onPressed: offline || docs.length < 2 ? null : () => after(mergeDocuments(context, ref, docs)),
              child: Text(l.merge),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.archive_outlined),
              onPressed: () => after(archiveDocuments(context, ref, docs), removes: filter.inboxOnly),
              child: Text(l.archive),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.offline_pin_outlined),
              onPressed: offline
                  ? null
                  : () async {
                      await setOfflineAvailable(context, ref, docs, true);
                      selection.clear();
                    },
              child: Text(l.makeAvailableOffline),
            ),
            const Divider(),
            MenuItemButton(
              leadingIcon: Icon(Icons.delete_outline, color: scheme.error),
              onPressed: () => after(deleteDocuments(context, ref, docs), removes: true),
              child: Text(l.delete, style: TextStyle(color: scheme.error)),
            ),
          ],
        ),
      ],
    );
  }
}
