import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens.dart';
import '../../domain/models/label.dart';

/// Compact, colour-coded tag pill as known from the Paperless web UI.
class TagPill extends StatelessWidget {
  const TagPill({super.key, required this.tag, this.dense = false});

  final Label tag;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = tag.color ?? scheme.secondaryContainer;
    final fg =
        tag.textColor ?? (ThemeData.estimateBrightnessForColor(bg) == Brightness.dark ? Colors.white : Colors.black87);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 6 : 8, vertical: dense ? 1 : 3),
      decoration: BoxDecoration(color: bg, borderRadius: Radii.all(Radii.xs + 2)),
      child: Text(
        tag.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: (dense ? Theme.of(context).textTheme.labelSmall : Theme.of(context).textTheme.labelMedium)?.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class TagPillRow extends StatelessWidget {
  const TagPillRow({super.key, required this.tags, this.dense = true, this.maxCount = 4});

  final List<Label> tags;
  final bool dense;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();
    final shown = tags.take(maxCount).toList();
    final more = tags.length - shown.length;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final t in shown) TagPill(tag: t, dense: dense),
        if (more > 0)
          Padding(
            padding: const EdgeInsets.only(left: 2, top: 1),
            child: Text('+$more', style: Theme.of(context).textTheme.labelSmall),
          ),
      ],
    );
  }
}

IconData labelKindIcon(LabelKind kind) => switch (kind) {
  LabelKind.tag => Icons.sell_outlined,
  LabelKind.correspondent => Icons.person_outline,
  LabelKind.documentType => Icons.category_outlined,
  LabelKind.storagePath => Icons.folder_outlined,
};
