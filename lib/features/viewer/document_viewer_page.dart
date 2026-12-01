import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../app/providers.dart';
import '../../core/errors/app_exception.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/document.dart';
import '../../shared/widgets/states.dart';
import '../documents/document_actions.dart';

/// In-app viewer for the archived PDF (or image originals).
///
/// The file is downloaded into the local cache first (with progress) and
/// opened from disk, which makes re-opening instant and works offline.
class DocumentViewerPage extends ConsumerWidget {
  const DocumentViewerPage({super.key, required this.documentId});

  final int documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doc = ref.watch(documentProvider(documentId)).value;
    if (doc == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return _Viewer(document: doc);
  }
}

class _Viewer extends ConsumerStatefulWidget {
  const _Viewer({required this.document});

  final PaperlessDocument document;

  @override
  ConsumerState<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends ConsumerState<_Viewer> {
  final _controller = PdfViewerController();
  CancelToken? _cancel;
  File? _file;
  Object? _error;
  double? _progress;
  int? _page;
  int? _pageCount;
  bool _fullscreen = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _cancel?.cancel();
    if (_fullscreen) SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _load() async {
    final session = ref.read(sessionProvider);
    if (session == null) return;
    setState(() {
      _error = null;
      _progress = null;
    });
    _cancel = CancelToken();
    try {
      final file = await ref
          .read(fileStoreProvider)
          .obtain(
            session.api,
            session.profileId,
            widget.document,
            allowStale: ref.read(isOfflineProvider),
            cancelToken: _cancel,
            onProgress: (received, total) {
              if (mounted && total > 0) setState(() => _progress = received / total);
            },
          );
      if (mounted) setState(() => _file = file);
    } catch (e) {
      final ex = AppException.from(e);
      if (ex.kind == AppErrorKind.cancelled) return;
      // Offline without a fresh copy: fall back to any stale copy.
      if (ex.isConnectivityProblem) {
        try {
          final stale = await ref
              .read(fileStoreProvider)
              .obtain(session.api, session.profileId, widget.document, allowStale: true);
          if (mounted) setState(() => _file = stale);
          return;
        } catch (_) {}
      }
      if (mounted) setState(() => _error = ex);
    }
  }

  void _toggleFullscreen() {
    setState(() => _fullscreen = !_fullscreen);
    SystemChrome.setEnabledSystemUIMode(_fullscreen ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
  }

  Future<void> _goToPageDialog() async {
    final count = _pageCount;
    if (count == null || count < 2) return;
    final l = context.l10n;
    final input = TextEditingController(text: '${_page ?? 1}');
    final page = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.goToPage),
        content: TextField(
          controller: input,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(helperText: l.pageRange(count)),
          onSubmitted: (v) => Navigator.pop(context, int.tryParse(v)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, int.tryParse(input.text)), child: Text(l.go)),
        ],
      ),
    );
    input.dispose();
    if (page != null && page >= 1 && page <= count) await _controller.goToPage(pageNumber: page);
  }

  void _showThumbnails() {
    final file = _file;
    if (file == null) return;
    showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        builder: (context, scroll) => PdfDocumentViewBuilder(
          documentRef: PdfDocumentRefFile(file.path),
          builder: (context, document) {
            if (document == null) return const Center(child: CircularProgressIndicator());
            return GridView.builder(
              controller: scroll,
              padding: const EdgeInsets.all(Insets.lg),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 140,
                childAspectRatio: 0.68,
                mainAxisSpacing: Insets.md,
                crossAxisSpacing: Insets.md,
              ),
              itemCount: document.pages.length,
              itemBuilder: (context, i) {
                final selected = _page == i + 1;
                final scheme = Theme.of(context).colorScheme;
                return InkWell(
                  borderRadius: Radii.all(Radii.sm),
                  onTap: () {
                    Navigator.pop(context);
                    _controller.goToPage(pageNumber: i + 1);
                  },
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: Radii.all(Radii.sm),
                            border: Border.all(
                              color: selected ? scheme.primary : scheme.outlineVariant,
                              width: selected ? 3 : 1,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: PdfPageView(document: document, pageNumber: i + 1),
                        ),
                      ),
                      const SizedBox(height: Insets.xs),
                      Text('${i + 1}', style: Theme.of(context).textTheme.labelMedium),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final doc = widget.document;
    final scheme = Theme.of(context).colorScheme;
    final file = _file;
    final isPdf = file != null && file.path.toLowerCase().endsWith('.pdf');

    final appBar = AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(doc.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (_pageCount != null)
            Text(
              l.pageOf(_page ?? 1, _pageCount!),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
        ],
      ),
      actions: [
        if (isPdf && (_pageCount ?? 0) > 1)
          IconButton(tooltip: l.pageOverview, icon: const Icon(Icons.grid_view), onPressed: _showThumbnails),
        IconButton(
          tooltip: l.share,
          icon: const Icon(Icons.share_outlined),
          onPressed: () => shareDocument(context, ref, doc),
        ),
        MenuAnchor(
          builder: (context, c, _) => IconButton(
            tooltip: l.moreActions,
            icon: const Icon(Icons.more_vert),
            onPressed: () => c.isOpen ? c.close() : c.open(),
          ),
          menuChildren: [
            MenuItemButton(
              leadingIcon: const Icon(Icons.fullscreen),
              onPressed: _toggleFullscreen,
              child: Text(l.fullscreen),
            ),
            if (isPdf)
              MenuItemButton(
                leadingIcon: const Icon(Icons.find_in_page_outlined),
                onPressed: _goToPageDialog,
                child: Text(l.goToPage),
              ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.download_outlined),
              onPressed: () => saveDocumentToDevice(context, ref, doc),
              child: Text(l.saveToDevice),
            ),
          ],
        ),
      ],
    );

    Widget body;
    if (_error != null) {
      body = ErrorState(error: _error!, onRetry: _load);
    } else if (file == null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(Insets.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 240, child: LinearProgressIndicator(value: _progress)),
              const SizedBox(height: Insets.md),
              Text(_progress == null ? l.loadingDocument : l.downloadProgress((_progress! * 100).round())),
            ],
          ),
        ),
      );
    } else if (isPdf) {
      body = PdfViewer.file(
        file.path,
        controller: _controller,
        params: PdfViewerParams(
          backgroundColor: scheme.surfaceContainerHighest,
          pageDropShadow: BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
          onViewerReady: (document, controller) {
            if (!mounted) return;
            setState(() {
              _pageCount = document.pages.length;
              _page = controller.pageNumber ?? 1;
            });
          },
          onPageChanged: (page) {
            if (mounted && page != null) setState(() => _page = page);
          },
          onGeneralTap: (context, controller, details) {
            if (details.type == PdfViewerGeneralTapType.tap && _fullscreen) {
              _toggleFullscreen();
              return true;
            }
            return false;
          },
          errorBannerBuilder: (context, error, stack, ref) => ErrorState(error: error),
          viewerOverlayBuilder: (context, size, handleLinkTap) => [
            PdfViewerScrollThumb(
              controller: _controller,
              orientation: ScrollbarOrientation.right,
              thumbSize: const Size(44, 28),
              thumbBuilder: (context, thumbSize, pageNumber, controller) => Container(
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${pageNumber ?? ''}',
                  style: TextStyle(color: scheme.onSecondaryContainer, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      );
    } else if (doc.isImage || _isImagePath(file.path)) {
      body = InteractiveViewer(
        maxScale: 8,
        child: Center(
          child: Image.file(file, errorBuilder: (_, e, _) => ErrorState(error: e)),
        ),
      );
    } else {
      body = EmptyState(
        icon: Icons.insert_drive_file_outlined,
        title: l.previewUnavailable,
        message: l.previewUnavailableMessage,
        action: FilledButton.icon(
          onPressed: () => shareDocument(context, ref, doc),
          icon: const Icon(Icons.open_in_new),
          label: Text(l.openWithOtherApp),
        ),
      );
    }

    return Scaffold(
      appBar: _fullscreen ? null : appBar,
      backgroundColor: scheme.surfaceContainerHighest,
      body: body,
      floatingActionButton: _fullscreen
          ? FloatingActionButton.small(
              heroTag: 'exit-fullscreen',
              tooltip: l.exitFullscreen,
              onPressed: _toggleFullscreen,
              child: const Icon(Icons.fullscreen_exit),
            )
          : null,
    );
  }

  static bool _isImagePath(String path) {
    final p = path.toLowerCase();
    return p.endsWith('.png') || p.endsWith('.jpg') || p.endsWith('.jpeg') || p.endsWith('.webp') || p.endsWith('.gif');
  }
}
