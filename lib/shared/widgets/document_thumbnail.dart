import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/document.dart';

/// Thumbnail bytes, cached on disk by [FileStore] and kept in memory for two
/// minutes after the last listener went away (smooth scrolling).
final thumbnailProvider = FutureProvider.autoDispose.family<Uint8List?, (int, DateTime?)>((ref, key) async {
  final session = ref.watch(sessionProvider);
  if (session == null) return null;
  final link = ref.keepAlive();
  Timer? timer;
  ref.onCancel(() => timer = Timer(const Duration(minutes: 2), link.close));
  ref.onResume(() => timer?.cancel());
  ref.onDispose(() => timer?.cancel());
  return ref.read(fileStoreProvider).thumbnail(session.api, session.profileId, key.$1, modified: key.$2);
});

class DocumentThumbnail extends ConsumerWidget {
  const DocumentThumbnail({
    super.key,
    required this.document,
    this.width = 44,
    this.height = 58,
    this.radius = Radii.sm,
    this.fit = BoxFit.cover,
  });

  final PaperlessDocument document;
  final double width;
  final double height;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final bytes = ref.watch(thumbnailProvider((document.id, document.modified)));
    final placeholder = Icon(
      document.isImage ? Icons.image_outlined : Icons.description_outlined,
      color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
      size: width * 0.45,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        color: scheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: switch (bytes) {
          AsyncData(value: final data?) => Image.memory(
            data,
            width: width,
            height: height,
            fit: fit,
            alignment: Alignment.topCenter,
            gaplessPlayback: true,
            cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
            errorBuilder: (_, _, _) => placeholder,
          ),
          _ => placeholder,
        },
      ),
    );
  }
}
