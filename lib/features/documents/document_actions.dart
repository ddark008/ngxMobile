import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/sync_controller.dart';
import '../../core/errors/app_exception.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/api/paperless_api.dart';
import '../../domain/models/document.dart';
import '../../domain/models/label.dart';
import '../../shared/widgets/label_chips.dart';
import '../../shared/widgets/label_picker.dart';
import '../../shared/widgets/states.dart';
import '../lock/app_lock_controller.dart';
import 'document_list_controller.dart';

/// Shows a blocking progress dialog while [task] runs. The dialog offers
/// cancellation through [CancelToken].
Future<T?> runWithProgress<T>(
  BuildContext context, {
  required String title,
  required Future<T> Function(void Function(int, int) onProgress, CancelToken cancel) task,
}) async {
  final progress = ValueNotifier<double?>(null);
  final cancel = CancelToken();
  final navigator = Navigator.of(context, rootNavigator: true);
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(title),
          content: ValueListenableBuilder<double?>(
            valueListenable: progress,
            builder: (context, value, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(value: value),
                const SizedBox(height: Insets.sm),
                Text(value == null ? context.l10n.loading : '${(value * 100).round()} %'),
              ],
            ),
          ),
          actions: [TextButton(onPressed: () => cancel.cancel(), child: Text(context.l10n.cancel))],
        ),
      ),
    ),
  );
  try {
    return await task((received, total) {
      if (total > 0) progress.value = received / total;
    }, cancel);
  } finally {
    navigator.pop();
    progress.dispose();
  }
}

Future<File?> _obtainFile(BuildContext context, WidgetRef ref, PaperlessDocument doc, {bool original = false}) async {
  final session = ref.read(sessionProvider);
  if (session == null) return null;
  final l = context.l10n;
  try {
    return await runWithProgress<File>(
      context,
      title: l.downloading,
      task: (onProgress, cancel) => ref
          .read(fileStoreProvider)
          .obtain(
            session.api,
            session.profileId,
            doc,
            original: original,
            allowStale: ref.read(isOfflineProvider),
            onProgress: onProgress,
            cancelToken: cancel,
          ),
    );
  } catch (e) {
    if (context.mounted && AppException.from(e).kind != AppErrorKind.cancelled) showErrorSnack(context, e);
    return null;
  }
}

Future<void> shareDocument(BuildContext context, WidgetRef ref, PaperlessDocument doc) async {
  final file = await _obtainFile(context, ref, doc);
  if (file == null || !context.mounted) return;
  final copy = await ref.read(fileStoreProvider).exportCopy(file, doc.downloadFileName);
  if (!context.mounted) return;
  final box = context.findRenderObject() as RenderBox?;
  await ref
      .read(appLockProvider.notifier)
      .withoutLocking(
        () => SharePlus.instance.share(
          ShareParams(
            files: [XFile(copy.path, mimeType: doc.isPdf ? 'application/pdf' : doc.mimeType)],
            subject: doc.title,
            sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
          ),
        ),
      );
}

/// Saves the archived PDF (or the original) to a user-chosen location.
Future<void> saveDocumentToDevice(
  BuildContext context,
  WidgetRef ref,
  PaperlessDocument doc, {
  bool original = false,
}) async {
  final file = await _obtainFile(context, ref, doc, original: original);
  if (file == null || !context.mounted) return;
  final l = context.l10n;
  try {
    final name = original ? (doc.originalFileName ?? doc.downloadFileName) : doc.downloadFileName;
    final uri = await ref
        .read(appLockProvider.notifier)
        .withoutLocking(
          () async => FilePicker.saveFile(
            fileName: name,
            bytes: await file.readAsBytes(),
            mimeType: doc.isPdf && !original ? 'application/pdf' : (doc.mimeType ?? 'application/octet-stream'),
            dialogTitle: l.saveToDevice,
          ),
        );
    if (uri != null && context.mounted) showSnack(context, l.savedToDevice);
  } catch (e) {
    if (context.mounted) showErrorSnack(context, e);
  }
}

Future<void> toggleFavorite(WidgetRef ref, PaperlessDocument doc, bool favorite) async {
  final session = ref.read(sessionProvider);
  if (session == null) return;
  await session.documents.setFavorite(doc.id, favorite);
  if (favorite && ref.read(settingsProvider).autoOfflineFavorites && !ref.read(isOfflineProvider)) {
    unawaited(ref.read(fileStoreProvider).pin(session.api, session.profileId, doc).catchError((Object _) {}));
  }
}

Future<void> setOfflineAvailable(
  BuildContext context,
  WidgetRef ref,
  List<PaperlessDocument> docs,
  bool available,
) async {
  final session = ref.read(sessionProvider);
  if (session == null) return;
  final l = context.l10n;
  final files = ref.read(fileStoreProvider);
  if (!available) {
    for (final d in docs) {
      await files.unpin(session.profileId, d.id);
    }
    if (context.mounted) showSnack(context, l.offlineRemoved(docs.length));
    return;
  }
  try {
    await runWithProgress<void>(
      context,
      title: l.makingOffline,
      task: (onProgress, cancel) async {
        for (var i = 0; i < docs.length; i++) {
          if (cancel.isCancelled) break;
          await files.pin(
            session.api,
            session.profileId,
            docs[i],
            onProgress: (r, t) {
              if (docs.length == 1) onProgress(r, t);
            },
          );
          if (docs.length > 1) onProgress(i + 1, docs.length);
        }
      },
    );
    if (context.mounted) showSnack(context, l.offlineAdded(docs.length));
  } catch (e) {
    if (context.mounted) showErrorSnack(context, e);
  }
}

Future<bool> deleteDocuments(BuildContext context, WidgetRef ref, List<PaperlessDocument> docs) async {
  final l = context.l10n;
  final ok = await confirm(
    context,
    title: l.deleteDocumentsTitle(docs.length),
    message: l.deleteDocumentsMessage(docs.length),
    confirmLabel: l.delete,
    destructive: true,
    icon: Icons.delete_outline,
  );
  if (!ok) return false;
  final session = ref.read(sessionProvider);
  if (session == null) return false;
  await session.documents.queueDelete(docs);
  for (final d in docs) {
    await ref.read(fileStoreProvider).remove(session.profileId, d.id);
  }
  ref.read(syncControllerProvider.notifier).schedulePush();
  if (context.mounted) {
    showSnack(context, ref.read(isOfflineProvider) ? l.deletedOffline(docs.length) : l.deleted(docs.length));
  }
  return true;
}

/// "Archive" in Paperless-ngx terms: remove all inbox tags.
Future<bool> archiveDocuments(BuildContext context, WidgetRef ref, List<PaperlessDocument> docs) async {
  final l = context.l10n;
  final inbox = ref.read(labelStoreProvider).inboxTagIds;
  if (inbox.isEmpty) {
    showSnack(context, l.noInboxTags);
    return false;
  }
  final affected = docs.where((d) => d.tagIds.any(inbox.contains)).toList();
  if (affected.isEmpty) {
    showSnack(context, l.alreadyArchived);
    return false;
  }
  return _bulk(context, ref, affected, BulkMethod.modifyTags, {
    'add_tags': <int>[],
    'remove_tags': inbox.toList(),
  }, success: l.archived(affected.length));
}

Future<bool> _bulk(
  BuildContext context,
  WidgetRef ref,
  List<PaperlessDocument> docs,
  BulkMethod method,
  Map<String, Object?> params, {
  required String success,
}) async {
  final session = ref.read(sessionProvider);
  if (session == null) return false;
  final l = context.l10n;
  try {
    final online = await session.sync.bulkEdit(docs, method, params);
    if (!online) ref.read(syncControllerProvider.notifier).schedulePush();
    if (context.mounted) showSnack(context, online ? success : l.savedOffline);
    return true;
  } catch (e) {
    if (context.mounted) showErrorSnack(context, e);
    return false;
  }
}

Future<bool> bulkSetLabel(BuildContext context, WidgetRef ref, List<PaperlessDocument> docs, LabelKind kind) async {
  final l = context.l10n;
  final current = docs
      .map(
        (d) => switch (kind) {
          LabelKind.correspondent => d.correspondentId,
          LabelKind.documentType => d.documentTypeId,
          LabelKind.storagePath => d.storagePathId,
          LabelKind.tag => null,
        },
      )
      .toSet();
  final selection = await pickLabel(context, kind: kind, selected: current.length == 1 ? current.first : null);
  if (selection == null || !context.mounted) return false;
  final (method, key) = switch (kind) {
    LabelKind.correspondent => (BulkMethod.setCorrespondent, 'correspondent'),
    LabelKind.documentType => (BulkMethod.setDocumentType, 'document_type'),
    LabelKind.storagePath => (BulkMethod.setStoragePath, 'storage_path'),
    LabelKind.tag => throw ArgumentError('Use bulkEditTags'),
  };
  return _bulk(context, ref, docs, method, {key: selection.id}, success: l.updatedDocuments(docs.length));
}

/// Tri-state tag editor for several documents: tags on all documents are
/// checked, on some documents indeterminate, on none unchecked.
Future<bool> bulkEditTags(BuildContext context, WidgetRef ref, List<PaperlessDocument> docs) async {
  final l = context.l10n;
  final result = await showModalBottomSheet<(Set<int>, Set<int>)>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _BulkTagSheet(docs: docs),
  );
  if (result == null || !context.mounted) return false;
  final (add, remove) = result;
  if (add.isEmpty && remove.isEmpty) return false;
  return _bulk(context, ref, docs, BulkMethod.modifyTags, {
    'add_tags': add.toList(),
    'remove_tags': remove.toList(),
  }, success: l.updatedDocuments(docs.length));
}

class _BulkTagSheet extends ConsumerStatefulWidget {
  const _BulkTagSheet({required this.docs});

  final List<PaperlessDocument> docs;

  @override
  ConsumerState<_BulkTagSheet> createState() => _BulkTagSheetState();
}

class _BulkTagSheetState extends ConsumerState<_BulkTagSheet> {
  /// true = add to all, false = remove from all, absent = unchanged.
  final Map<int, bool> _changes = {};
  String _query = '';

  int _countWith(int tagId) => widget.docs.where((d) => d.tagIds.contains(tagId)).length;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tags = ref.watch(labelStoreProvider).sorted(LabelKind.tag);
    final visible = _query.isEmpty ? tags : tags.where((t) => t.name.toLowerCase().contains(_query)).toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, 0, Insets.sm, Insets.sm),
            child: Row(
              children: [
                Expanded(child: Text(l.editTags, style: Theme.of(context).textTheme.titleLarge)),
                FilledButton(
                  onPressed: () => Navigator.pop(context, (
                    {
                      for (final e in _changes.entries)
                        if (e.value) e.key,
                    },
                    {
                      for (final e in _changes.entries)
                        if (!e.value) e.key,
                    },
                  )),
                  child: Text(l.apply),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.page),
            child: TextField(
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchLabels(l.tags)),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: ListView(
              controller: controller,
              children: [
                for (final tag in visible)
                  Builder(
                    builder: (context) {
                      final count = _countWith(tag.id);
                      final change = _changes[tag.id];
                      final bool? value = change ?? (count == widget.docs.length ? true : (count == 0 ? false : null));
                      return CheckboxListTile(
                        tristate: true,
                        value: value,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Align(
                          alignment: Alignment.centerLeft,
                          child: TagPill(tag: tag),
                        ),
                        subtitle: Text(l.onDocuments(count, widget.docs.length)),
                        onChanged: (_) => setState(() {
                          // Cycle: unchanged → add to all → remove from all → unchanged
                          if (change == null) {
                            _changes[tag.id] = count != widget.docs.length;
                          } else if (change) {
                            _changes[tag.id] = false;
                          } else {
                            _changes.remove(tag.id);
                          }
                        }),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> createShareLink(BuildContext context, WidgetRef ref, PaperlessDocument doc) async {
  final session = ref.read(sessionProvider);
  if (session == null) return;
  final l = context.l10n;
  final days = await showDialog<int>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l.shareLinkExpiry),
      children: [
        for (final (value, label) in [(1, l.days(1)), (7, l.days(7)), (30, l.days(30)), (0, l.never)])
          SimpleDialogOption(onPressed: () => Navigator.pop(context, value), child: Text(label)),
      ],
    ),
  );
  if (days == null || !context.mounted) return;
  try {
    final url = await session.api.createShareLink(
      doc.id,
      expiration: days == 0 ? null : DateTime.now().add(Duration(days: days)),
    );
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) showSnack(context, l.shareLinkCopied);
  } catch (e) {
    if (context.mounted) showErrorSnack(context, e);
  }
}

Future<void> openInBrowser(WidgetRef ref, PaperlessDocument doc) async {
  final session = ref.read(sessionProvider);
  if (session == null) return;
  await launchUrl(
    Uri.parse('${session.profile.baseUrl}/documents/${doc.id}/details'),
    mode: LaunchMode.externalApplication,
  );
}

String labelName(LabelStore store, LabelKind kind, int? id) => store.find(kind, id)?.name ?? '';

/// Opens a file with another app (used for non-PDF originals).
Future<void> openExternally(BuildContext context, WidgetRef ref, File file, String mimeType) async {
  await ref
      .read(appLockProvider.notifier)
      .withoutLocking(() => SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: mimeType)])));
}

String kindTitle(AppLocalizations l, LabelKind kind) => labelKindName(l, kind);

/// Opens a web link from document data in the browser (http/https only).
Future<void> openExternalUrl(Uri uri) async {
  if (uri.scheme != 'http' && uri.scheme != 'https') return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

// -----------------------------------------------------------------------------
// Page operations (rotate, delete pages, merge, split) – server side
// -----------------------------------------------------------------------------

/// Runs a page operation with a blocking progress dialog. Returns true on
/// success. Paperless-ngx edits the PDF in its task queue, which can take a
/// few seconds (OCR of new documents runs afterwards).
Future<bool> runPageOperation(
  BuildContext context,
  WidgetRef ref,
  List<PaperlessDocument> docs,
  BulkMethod method,
  Map<String, Object?> parameters, {
  required String success,
}) async {
  final session = ref.read(sessionProvider);
  if (session == null) return false;
  final l = context.l10n;
  if (ref.read(isOfflineProvider)) {
    showSnack(context, l.pageOperationsOnline);
    return false;
  }
  final navigator = Navigator.of(context, rootNavigator: true);
  // Outlives this screen (the delayed refresh below).
  final container = ProviderScope.containerOf(context, listen: false);
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const SizedBox.square(dimension: 32, child: CircularProgressIndicator()),
              const SizedBox(width: Insets.lg),
              Expanded(child: Text(context.l10n.pageOperationRunning)),
            ],
          ),
        ),
      ),
    ),
  );
  try {
    await session.sync.editPages(docs, method, parameters);
    navigator.pop();
    // Lists show server data: reload them so thumbnails and new documents
    // appear. New documents of merge/split are consumed (OCR) afterwards.
    container.invalidate(documentListProvider);
    if (method == BulkMethod.merge || method == BulkMethod.split) {
      unawaited(
        Future<void>.delayed(const Duration(seconds: 20), () {
          container.invalidate(documentListProvider);
          unawaited(container.read(syncControllerProvider.notifier).sync(fullReconcile: true));
        }),
      );
    }
    if (context.mounted) showSnack(context, success);
    return true;
  } catch (e) {
    navigator.pop();
    if (context.mounted) showErrorSnack(context, e);
    return false;
  }
}

Future<bool> rotateDocuments(BuildContext context, WidgetRef ref, List<PaperlessDocument> docs) async {
  final l = context.l10n;
  final degrees = await showDialog<int>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l.rotate),
      children: [
        for (final (value, label, icon) in [
          (270, l.rotateLeft, Icons.rotate_left),
          (90, l.rotateRight, Icons.rotate_right),
          (180, l.rotate180, Icons.sync),
        ])
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, value),
            child: Row(
              children: [
                Icon(icon),
                const SizedBox(width: Insets.lg),
                Text(label),
              ],
            ),
          ),
      ],
    ),
  );
  if (degrees == null || !context.mounted) return false;
  return runPageOperation(context, ref, docs, BulkMethod.rotate, {
    'degrees': degrees,
  }, success: l.updatedDocuments(docs.length));
}

/// Merges documents into a new one. The user chooses the order, the
/// document whose metadata the result takes over and whether the originals
/// are deleted afterwards.
Future<bool> mergeDocuments(BuildContext context, WidgetRef ref, List<PaperlessDocument> docs) async {
  final l = context.l10n;
  final result = await showModalBottomSheet<(List<PaperlessDocument>, int, bool)>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => _MergeSheet(docs: docs),
  );
  if (result == null || !context.mounted) return false;
  final (ordered, metadataId, deleteOriginals) = result;
  return runPageOperation(context, ref, ordered, BulkMethod.merge, {
    'metadata_document_id': metadataId,
    'delete_originals': deleteOriginals,
  }, success: l.mergeQueued);
}

class _MergeSheet extends StatefulWidget {
  const _MergeSheet({required this.docs});

  final List<PaperlessDocument> docs;

  @override
  State<_MergeSheet> createState() => _MergeSheetState();
}

class _MergeSheetState extends State<_MergeSheet> {
  late final List<PaperlessDocument> _order = [...widget.docs];
  late int _metadataId = widget.docs.first.id;
  bool _deleteOriginals = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, 0, Insets.sm, Insets.xs),
            child: Row(
              children: [
                Expanded(child: Text(l.mergeDocuments, style: theme.textTheme.titleLarge)),
                FilledButton(
                  onPressed: () => Navigator.pop(context, (_order, _metadataId, _deleteOriginals)),
                  child: Text(l.merge),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.page),
            child: Text(l.mergeHint, style: theme.textTheme.bodySmall),
          ),
          Expanded(
            child: RadioGroup<int>(
              groupValue: _metadataId,
              onChanged: (v) => setState(() => _metadataId = v ?? _metadataId),
              child: ReorderableListView(
                scrollController: controller,
                buildDefaultDragHandles: false,
                onReorderItem: (from, to) => setState(() => _order.insert(to, _order.removeAt(from))),
                children: [
                  for (final (i, d) in _order.indexed)
                    ListTile(
                      key: ValueKey(d.id),
                      leading: Radio<int>(value: d.id),
                      title: Text(d.title.isEmpty ? l.untitled : d.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        [
                          if (d.pageCount != null) l.pageCount(d.pageCount!),
                          if (d.id == _metadataId) l.metadataSource,
                        ].join(' · '),
                      ),
                      trailing: ReorderableDragStartListener(index: i, child: const Icon(Icons.drag_handle)),
                    ),
                ],
              ),
            ),
          ),
          SwitchListTile(
            title: Text(l.deleteOriginals),
            subtitle: Text(l.deleteOriginalsHint),
            value: _deleteOriginals,
            onChanged: (v) => setState(() => _deleteOriginals = v),
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }
}
