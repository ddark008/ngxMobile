import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/document.dart';
import '../../domain/models/label.dart';
import 'document_thumbnail.dart';
import 'expressive_list.dart';
import 'label_chips.dart';

/// Strips the highlight markup of full-text hits (`<b>` in Paperless-ngx 3,
/// `<span class="match">` before) into plain text + match ranges.
List<TextSpan> highlightSpans(String html, TextStyle base, TextStyle match) {
  final spans = <TextSpan>[];
  final pattern = RegExp(r'<(b|span[^>]*)>(.*?)</(b|span)>', dotAll: true);
  var index = 0;
  String clean(String s) => s
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll(RegExp(r'\s+'), ' ');
  for (final m in pattern.allMatches(html)) {
    if (m.start > index) spans.add(TextSpan(text: clean(html.substring(index, m.start)), style: base));
    spans.add(TextSpan(text: clean(m.group(2) ?? ''), style: match));
    index = m.end;
  }
  if (index < html.length) spans.add(TextSpan(text: clean(html.substring(index)), style: base));
  return spans;
}

class DocumentTile extends ConsumerWidget {
  const DocumentTile({
    super.key,
    required this.document,
    required this.onTap,
    this.onLongPress,
    this.layout = DocumentListLayout.comfortable,
    this.selected = false,
    this.selectionMode = false,
    this.showHighlights = false,
  });

  final PaperlessDocument document;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final DocumentListLayout layout;
  final bool selected;
  final bool selectionMode;
  final bool showHighlights;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labels = ref.watch(labelStoreProvider);
    final isFavorite = ref.watch(favoriteIdsProvider.select((s) => s.value?.contains(document.id) ?? false));
    final isOffline = ref.watch(pinnedIdsProvider.select((s) => s.value?.contains(document.id) ?? false));
    final compact = layout == DocumentListLayout.compact;
    final correspondent = labels.find(LabelKind.correspondent, document.correspondentId);
    final type = labels.find(LabelKind.documentType, document.documentTypeId);
    final tags = document.tagIds.map((id) => labels.tags[id]).whereType<Label>().toList();
    final meta = [
      correspondent?.name,
      formatDate(context, document.created),
      if (!compact) type?.name,
    ].whereType<String>().join(' · ');
    final highlight = showHighlights ? document.searchHit?.highlights : null;

    final leading = selectionMode
        ? SizedBox(
            width: compact ? 40 : 48,
            height: compact ? 40 : 64,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                key: ValueKey(selected),
                color: selected ? scheme.primary : scheme.outline,
              ),
            ),
          )
        : compact
        ? null
        : DocumentThumbnail(document: document, width: 48, height: 64, radius: Radii.md);

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? scheme.secondaryContainer : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: Insets.page, vertical: compact ? 10 : Insets.md),
            child: Row(
              crossAxisAlignment: compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                if (leading != null) ...[leading, const SizedBox(width: Insets.lg)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              document.title.isEmpty ? context.l10n.untitled : document.title,
                              maxLines: compact ? 1 : 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          if (isFavorite)
                            Padding(
                              padding: const EdgeInsets.only(left: Insets.xs),
                              child: Icon(Icons.star_rounded, size: 18, color: scheme.tertiary),
                            ),
                          if (isOffline)
                            Padding(
                              padding: const EdgeInsets.only(left: Insets.xs),
                              child: Icon(Icons.offline_pin_outlined, size: 16, color: scheme.primary),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      if (highlight != null && highlight.isNotEmpty) ...[
                        const SizedBox(height: Insets.sm),
                        // Text around the match, as a quote under the metadata.
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: Radii.all(Radii.md),
                          ),
                          child: Text.rich(
                            TextSpan(
                              children: highlightSpans(
                                highlight,
                                theme.textTheme.bodySmall!.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                                theme.textTheme.bodySmall!.copyWith(
                                  color: scheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w700,
                                  height: 1.4,
                                  backgroundColor: scheme.primaryContainer,
                                ),
                              ),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      if (!compact && tags.isNotEmpty) ...[
                        const SizedBox(height: Insets.sm - 2),
                        TagPillRow(tags: tags),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Card for the grid layout: large thumbnail, title and date.
class DocumentGridTile extends ConsumerWidget {
  const DocumentGridTile({
    super.key,
    required this.document,
    required this.onTap,
    this.onLongPress,
    this.selected = false,
    this.selectionMode = false,
  });

  final PaperlessDocument document;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final bool selectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labels = ref.watch(labelStoreProvider);
    final correspondent = labels.find(LabelKind.correspondent, document.correspondentId);
    return Material(
      color: selected ? scheme.secondaryContainer : settingsCardColor(scheme),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(SettingsGroup.outerRadius)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Insets.sm, Insets.sm, Insets.sm, 0),
                    child: LayoutBuilder(
                      builder: (context, c) => DocumentThumbnail(
                        document: document,
                        width: c.maxWidth,
                        height: c.maxHeight,
                        radius: Radii.lg,
                      ),
                    ),
                  ),
                  if (selectionMode)
                    Positioned(
                      top: Insets.md + 2,
                      right: Insets.md + 2,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: selected ? scheme.primary : scheme.surface.withValues(alpha: 0.85),
                        child: Icon(
                          selected ? Icons.check : Icons.circle_outlined,
                          size: 18,
                          color: selected ? scheme.onPrimary : scheme.outline,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.md, Insets.sm + 2, Insets.md, Insets.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.title.isEmpty ? context.l10n.untitled : document.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [correspondent?.name, formatDateShort(context, document.created)].whereType<String>().join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
