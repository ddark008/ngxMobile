import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/sync_controller.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/label.dart';
import '../../domain/models/sync_models.dart';
import '../../shared/widgets/label_chips.dart';
import '../../shared/widgets/label_picker.dart';
import '../../shared/widgets/states.dart';
import 'upload_actions.dart';

/// A file handed to the upload page (picked, scanned or shared from another
/// app).
class SharedFile {
  SharedFile({required this.path, String? name, this.temporary = false}) : name = name ?? p.basename(path);

  final String path;
  final String name;

  /// Delete the source after it was copied into the upload queue.
  final bool temporary;
}

/// Select files, set optional metadata and queue them for upload. Paperless
/// applies matching rules and OCR on the server; everything here is optional.
/// Files plus prefilled metadata for the upload form (receipts, ASN stickers).
class UploadRequest {
  const UploadRequest({this.files = const [], this.title, this.asn, this.tagIds = const {}, this.documentTypeId});

  final List<SharedFile> files;
  final String? title;
  final int? asn;
  final Set<int> tagIds;
  final int? documentTypeId;
}

class UploadPage extends ConsumerStatefulWidget {
  const UploadPage({super.key, this.initialFiles = const [], this.startScan = false, this.request});

  final List<SharedFile> initialFiles;

  /// Prefilled metadata.
  final UploadRequest? request;

  /// Opens the scanner immediately (app shortcut "Scan document").
  final bool startScan;

  @override
  ConsumerState<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends ConsumerState<UploadPage> {
  late final List<SharedFile> _files = [...widget.initialFiles, ...?widget.request?.files];
  late final _title = TextEditingController(text: widget.request?.title ?? '');
  late final _asn = TextEditingController(text: widget.request?.asn?.toString() ?? '');
  DateTime? _created;
  int? _correspondent;
  late int? _type = widget.request?.documentTypeId;
  int? _storagePath;
  late Set<int> _tags = {...?widget.request?.tagIds};
  bool _queueing = false;

  @override
  void initState() {
    super.initState();
    if (widget.startScan) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _add(() async => [?await scanDocument(context, ref)]));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _asn.dispose();
    super.dispose();
  }

  Future<void> _add(Future<List<SharedFile>> Function() picker) async {
    try {
      final picked = await picker();
      if (mounted && picked.isNotEmpty) setState(() => _files.addAll(picked));
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  Future<void> _queue() async {
    final session = ref.read(sessionProvider);
    if (session == null || _files.isEmpty) return;
    setState(() => _queueing = true);
    final base = UploadMetadata(
      created: _created,
      correspondentId: _correspondent,
      documentTypeId: _type,
      storagePathId: _storagePath,
      tagIds: _tags.toList(),
      archiveSerialNumber: _files.length == 1 ? int.tryParse(_asn.text.trim()) : null,
    );
    try {
      for (final f in _files) {
        final title = _files.length == 1 && _title.text.trim().isNotEmpty ? _title.text.trim() : null;
        await session.uploads.enqueue(
          File(f.path),
          fileName: f.name,
          metadata: base.withTitle(title),
          deleteSource: f.temporary,
        );
      }
      ref.read(syncControllerProvider.notifier).schedulePush(delay: Duration.zero);
      if (!mounted) return;
      final l = context.l10n;
      showSnack(
        context,
        ref.read(isOfflineProvider) ? l.uploadQueuedOffline(_files.length) : l.uploadQueued(_files.length),
      );
      context.pushReplacement(Routes.uploads);
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _queueing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final store = ref.watch(labelStoreProvider);

    Widget picker(LabelKind kind, IconData icon, int? value, ValueChanged<int?> apply) => Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: InkWell(
        borderRadius: Radii.all(Radii.md),
        onTap: () async {
          final result = await pickLabel(context, kind: kind, selected: value);
          if (result != null) setState(() => apply(result.id));
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: labelKindName(l, kind),
            prefixIcon: Icon(icon),
            suffixIcon: value == null
                ? const Icon(Icons.arrow_drop_down)
                : IconButton(
                    icon: const Icon(Icons.clear),
                    tooltip: l.clear,
                    onPressed: () => setState(() => apply(null)),
                  ),
          ),
          child: Text(store.find(kind, value)?.name ?? l.automatic),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l.upload),
        actions: [
          IconButton(
            tooltip: l.uploadQueue,
            icon: const Icon(Icons.pending_actions_outlined),
            onPressed: () => context.push(Routes.uploads),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, Insets.md),
          child: FilledButton.icon(
            onPressed: _files.isEmpty || _queueing ? null : _queue,
            icon: const Icon(Icons.cloud_upload_outlined),
            label: Text(_files.isEmpty ? l.upload : l.uploadFiles(_files.length)),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: Insets.sm),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.page),
            child: Wrap(
              spacing: Insets.sm,
              runSpacing: Insets.sm,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => _add(() async => [?await scanDocument(context, ref)]),
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: Text(l.scan),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _add(() => pickDocumentFiles(ref)),
                  icon: const Icon(Icons.attach_file),
                  label: Text(l.chooseFiles),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _add(() => pickImages(ref)),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l.gallery),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _add(() async => [?await takePhoto(ref)]),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l.camera),
                ),
              ],
            ),
          ),
          SectionHeader(title: l.selectedFiles),
          if (_files.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.page),
              child: Text(
                l.noFilesSelected,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          for (final (i, f) in _files.indexed)
            ListTile(
              leading: Icon(
                f.name.toLowerCase().endsWith('.pdf')
                    ? Icons.picture_as_pdf_outlined
                    : Icons.insert_drive_file_outlined,
              ),
              title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(_size(context, f.path)),
              trailing: IconButton(
                tooltip: l.remove,
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _files.removeAt(i)),
              ),
            ),
          SectionHeader(title: l.metadataOptional),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.page),
            child: Column(
              children: [
                if (_files.length <= 1) ...[
                  TextField(
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l.title,
                      hintText: l.titleFromFile,
                      prefixIcon: const Icon(Icons.title),
                    ),
                  ),
                  const SizedBox(height: Insets.md),
                ],
                InkWell(
                  borderRadius: Radii.all(Radii.md),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _created ?? DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime(DateTime.now().year + 5),
                    );
                    if (picked != null) setState(() => _created = picked);
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l.created,
                      prefixIcon: const Icon(Icons.event_outlined),
                      suffixIcon: _created == null
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              tooltip: l.clear,
                              onPressed: () => setState(() => _created = null),
                            ),
                    ),
                    child: Text(_created == null ? l.automatic : formatDate(context, _created)),
                  ),
                ),
                const SizedBox(height: Insets.md),
                picker(LabelKind.correspondent, Icons.person_outline, _correspondent, (v) => _correspondent = v),
                picker(LabelKind.documentType, Icons.category_outlined, _type, (v) => _type = v),
                picker(LabelKind.storagePath, Icons.folder_outlined, _storagePath, (v) => _storagePath = v),
                InkWell(
                  borderRadius: Radii.all(Radii.md),
                  onTap: () async {
                    final result = await pickLabels(context, kind: LabelKind.tag, selected: _tags);
                    if (result != null) setState(() => _tags = result);
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l.tags,
                      prefixIcon: const Icon(Icons.sell_outlined),
                      suffixIcon: const Icon(Icons.arrow_drop_down),
                    ),
                    child: _tags.isEmpty
                        ? Text(l.automatic)
                        : Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              for (final id in _tags)
                                if (store.tags[id] case final tag?) TagPill(tag: tag),
                            ],
                          ),
                  ),
                ),
                if (_files.length <= 1) ...[
                  const SizedBox(height: Insets.md),
                  TextField(
                    controller: _asn,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(labelText: l.asn, prefixIcon: const Icon(Icons.tag)),
                  ),
                ],
                const SizedBox(height: Insets.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 16, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: Insets.sm),
                    Expanded(child: Text(l.uploadOcrHint, style: theme.textTheme.bodySmall)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _size(BuildContext context, String path) {
    try {
      return formatBytes(context, File(path).lengthSync());
    } on FileSystemException {
      return '';
    }
  }
}
