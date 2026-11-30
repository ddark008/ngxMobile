import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/api/paperless_api.dart';
import '../../domain/models/document.dart';
import '../../shared/widgets/states.dart';
import 'document_actions.dart';

enum PageEditMode { rotate, delete, split }

/// Converts split points ("split after page n") into the page ranges of
/// Paperless' `split` operation, e.g. `{2, 3}` with 5 pages → `1-2,3,4-5`.
String splitRanges(Set<int> splitAfter, int pageCount) {
  final points = (splitAfter.where((p) => p >= 1 && p < pageCount).toList()..sort());
  final ranges = <String>[];
  var start = 1;
  for (final end in [...points, pageCount]) {
    ranges.add(start == end ? '$start' : '$start-$end');
    start = end + 1;
  }
  return ranges.join(',');
}

/// Rotate, delete pages and split – performed by Paperless-ngx on the
/// server. The pages are previewed from the downloaded PDF.
class PageEditorPage extends ConsumerStatefulWidget {
  const PageEditorPage({super.key, required this.documentId});

  final int documentId;

  @override
  ConsumerState<PageEditorPage> createState() => _PageEditorPageState();
}

class _PageEditorPageState extends ConsumerState<PageEditorPage> {
  PageEditMode _mode = PageEditMode.rotate;
  File? _file;
  Object? _error;

  /// Pending rotation in degrees (applied to all pages).
  int _rotation = 0;
  final Set<int> _deleted = {};
  final Set<int> _splitAfter = {};
  bool _deleteOriginal = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final session = ref.read(sessionProvider);
    final doc = ref.read(documentProvider(widget.documentId)).value;
    if (session == null || doc == null) return;
    setState(() => _error = null);
    try {
      final file = await ref.read(fileStoreProvider).obtain(session.api, session.profileId, doc);
      if (mounted) setState(() => _file = file);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  bool get _hasChanges => switch (_mode) {
    PageEditMode.rotate => _rotation % 360 != 0,
    PageEditMode.delete => _deleted.isNotEmpty,
    PageEditMode.split => _splitAfter.isNotEmpty,
  };

  Future<void> _apply(PaperlessDocument doc, int pageCount) async {
    final l = context.l10n;
    final bool ok;
    switch (_mode) {
      case PageEditMode.rotate:
        ok = await runPageOperation(
          context,
          ref,
          [doc],
          BulkMethod.rotate,
          {'degrees': _rotation % 360},
          success: l.pagesUpdated,
        );
      case PageEditMode.delete:
        if (_deleted.length >= pageCount) {
          showSnack(context, l.cannotDeleteAllPages);
          return;
        }
        final confirmed = await confirm(
          context,
          title: l.deletePages,
          message: l.deletePagesConfirm(_deleted.length),
          confirmLabel: l.delete,
          destructive: true,
          icon: Icons.delete_outline,
        );
        if (!confirmed || !mounted) return;
        ok = await runPageOperation(
          context,
          ref,
          [doc],
          BulkMethod.deletePages,
          {'pages': _deleted.toList()..sort()},
          success: l.pagesUpdated,
        );
      case PageEditMode.split:
        ok = await runPageOperation(
          context,
          ref,
          [doc],
          BulkMethod.split,
          {'pages': splitRanges(_splitAfter, pageCount), 'delete_originals': _deleteOriginal},
          success: l.splitQueued(_splitAfter.length + 1),
        );
    }
    if (!ok || !mounted) return;
    if (_mode == PageEditMode.split && _deleteOriginal) {
      // The original is removed once the parts were consumed.
      context.go('/documents');
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final doc = ref.watch(documentProvider(widget.documentId)).value;
    final file = _file;
    return Scaffold(
      appBar: AppBar(title: Text(l.editPages)),
      body: switch ((doc, file, _error)) {
        (_, _, final Object error) => ErrorState(error: error, onRetry: _load),
        (final PaperlessDocument doc, final File file, _) => PdfDocumentViewBuilder(
          documentRef: PdfDocumentRefFile(file.path),
          builder: (context, pdf) {
            if (pdf == null) return const Center(child: CircularProgressIndicator());
            return _editor(context, doc, pdf);
          },
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _editor(BuildContext context, PaperlessDocument doc, PdfDocument pdf) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final pageCount = pdf.pages.length;
    final quarterTurns = (_rotation ~/ 90) % 4;
    final summary = switch (_mode) {
      PageEditMode.rotate => _rotation % 360 == 0 ? l.rotateHint : l.rotationDegrees(_rotation % 360),
      PageEditMode.delete => _deleted.isEmpty ? l.deletePagesHint : l.pagesSelected(_deleted.length),
      PageEditMode.split => _splitAfter.isEmpty ? l.splitHint : l.splitParts(_splitAfter.length + 1),
    };

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, Insets.sm),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<PageEditMode>(
              segments: [
                ButtonSegment(value: PageEditMode.rotate, icon: const Icon(Icons.rotate_right), label: Text(l.rotate)),
                ButtonSegment(
                  value: PageEditMode.delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l.delete),
                ),
                ButtonSegment(value: PageEditMode.split, icon: const Icon(Icons.content_cut), label: Text(l.split)),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
          ),
        ),
        if (_mode == PageEditMode.rotate)
          Wrap(
            spacing: Insets.sm,
            children: [
              OutlinedButton.icon(
                onPressed: () => setState(() => _rotation = (_rotation + 270) % 360),
                icon: const Icon(Icons.rotate_left),
                label: Text(l.rotateLeft),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() => _rotation = (_rotation + 90) % 360),
                icon: const Icon(Icons.rotate_right),
                label: Text(l.rotateRight),
              ),
            ],
          ),
        if (_mode == PageEditMode.split)
          SwitchListTile(
            title: Text(l.deleteOriginal),
            value: _deleteOriginal,
            onChanged: (v) => setState(() => _deleteOriginal = v),
          ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(Insets.lg),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 160,
              childAspectRatio: 0.62,
              mainAxisSpacing: Insets.md,
              crossAxisSpacing: Insets.md,
            ),
            itemCount: pageCount,
            itemBuilder: (context, i) {
              final page = i + 1;
              final deleted = _deleted.contains(page);
              final splitHere = _splitAfter.contains(page);
              final thumb = Container(
                decoration: BoxDecoration(
                  borderRadius: Radii.all(Radii.sm),
                  border: Border.all(color: deleted ? scheme.error : scheme.outlineVariant, width: deleted ? 3 : 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RotatedBox(
                      quarterTurns: _mode == PageEditMode.rotate ? quarterTurns : 0,
                      child: PdfPageView(document: pdf, pageNumber: page),
                    ),
                    if (deleted)
                      ColoredBox(
                        color: scheme.error.withValues(alpha: 0.35),
                        child: Icon(Icons.delete_outline, size: 40, color: scheme.onError),
                      ),
                  ],
                ),
              );
              return Semantics(
                label: l.pageNumber(page),
                selected: deleted || splitHere,
                child: Column(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: Radii.all(Radii.sm),
                        onTap: _mode == PageEditMode.delete
                            ? () => setState(() => deleted ? _deleted.remove(page) : _deleted.add(page))
                            : null,
                        child: thumb,
                      ),
                    ),
                    SizedBox(
                      height: 40,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('$page', style: Theme.of(context).textTheme.labelMedium),
                          if (_mode == PageEditMode.split && page < pageCount)
                            IconButton(
                              tooltip: l.splitAfterPage(page),
                              isSelected: splitHere,
                              icon: const Icon(Icons.content_cut),
                              selectedIcon: Icon(Icons.content_cut, color: scheme.primary),
                              onPressed: () =>
                                  setState(() => splitHere ? _splitAfter.remove(page) : _splitAfter.add(page)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, Insets.sm, Insets.page, Insets.md),
            child: Row(
              children: [
                Expanded(child: Text(summary, style: Theme.of(context).textTheme.bodyMedium)),
                const SizedBox(width: Insets.md),
                FilledButton(onPressed: _hasChanges ? () => _apply(doc, pageCount) : null, child: Text(l.apply)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
