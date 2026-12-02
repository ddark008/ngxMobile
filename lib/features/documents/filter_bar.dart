import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/document_filter.dart';
import '../../domain/models/label.dart';
import '../../shared/widgets/expressive_list.dart';
import '../../shared/widgets/label_picker.dart';
import 'custom_field_filter.dart';

/// Rounded filter button of the [FilterBar]: tonal when active, with a small
/// arrow when it opens a picker.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.selected = false,
    this.dropdown = true,
    this.background,
    this.foreground,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool selected;
  final bool dropdown;

  /// Overrides the colours, e.g. for the search mode.
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = background ?? (selected ? scheme.secondaryContainer : settingsCardColor(scheme));
    final fg = foreground ?? (selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: bg,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 36,
            padding: EdgeInsets.only(
              left: icon == null ? Insets.lg : Insets.md,
              right: dropdown ? Insets.sm : Insets.lg,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: Insets.sm - 2)],
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 200),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: selected || foreground != null ? fg : scheme.onSurface,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (dropdown) ...[const SizedBox(width: 2), Icon(Icons.arrow_drop_down, size: 20, color: fg)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal row of filter pills. Each pill opens a picker; active pills
/// show the selection so the current filter is always visible.
class FilterBar extends ConsumerWidget {
  const FilterBar({
    super.key,
    required this.filter,
    required this.onChanged,
    this.showInbox = true,
    this.leading = const [],
  });

  final DocumentFilter filter;
  final ValueChanged<DocumentFilter> onChanged;
  final bool showInbox;

  /// Pills shown before the filters, e.g. the search mode.
  final List<Widget> leading;

  String _summary(LabelStore store, LabelKind kind, Set<int> ids, String fallback) {
    if (ids.isEmpty) return fallback;
    if (ids.length == 1) return store.find(kind, ids.first)?.name ?? fallback;
    return '$fallback · ${ids.length}';
  }

  Future<void> _pick(BuildContext context, LabelKind kind) async {
    final current = switch (kind) {
      LabelKind.tag => filter.tagIds,
      LabelKind.correspondent => filter.correspondentIds,
      LabelKind.documentType => filter.documentTypeIds,
      LabelKind.storagePath => filter.storagePathIds,
    };
    final result = await pickLabels(context, kind: kind, selected: current, allowCreate: false);
    if (result == null) return;
    onChanged(switch (kind) {
      LabelKind.tag => filter.copyWith(tagIds: result),
      LabelKind.correspondent => filter.copyWith(correspondentIds: result),
      LabelKind.documentType => filter.copyWith(documentTypeIds: result),
      LabelKind.storagePath => filter.copyWith(storagePathIds: result),
    });
  }

  Future<void> _pickDate(BuildContext context) async {
    final l = context.l10n;
    final now = DateTime.now();
    final choice = await showModalBottomSheet<Object>(
      useRootNavigator: true,
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (label, months) in [(l.last30Days, 1), (l.last3Months, 3), (l.lastYear, 12)])
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(label),
                onTap: () => Navigator.pop(context, months),
              ),
            ListTile(
              leading: const Icon(Icons.date_range),
              title: Text(l.customRange),
              onTap: () => Navigator.pop(context, 'custom'),
            ),
            if (filter.createdFrom != null || filter.createdTo != null)
              ListTile(
                leading: const Icon(Icons.clear),
                title: Text(l.clearDateFilter),
                onTap: () => Navigator.pop(context, 'clear'),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'clear') {
      onChanged(filter.copyWith(createdFrom: null, createdTo: null));
    } else if (choice == 'custom') {
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(1900),
        lastDate: DateTime(now.year + 1, 12, 31),
        initialDateRange: filter.createdFrom != null && filter.createdTo != null
            ? DateTimeRange(start: filter.createdFrom!, end: filter.createdTo!)
            : null,
      );
      if (range != null) onChanged(filter.copyWith(createdFrom: range.start, createdTo: range.end));
    } else if (choice is int) {
      onChanged(filter.copyWith(createdFrom: DateTime(now.year, now.month - choice, now.day), createdTo: null));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final store = ref.watch(labelStoreProvider);
    final customFields = ref.watch(customFieldsProvider).value ?? const {};
    final hasCustomFields = customFields.isNotEmpty;
    final hasDate = filter.createdFrom != null || filter.createdTo != null;
    final dateLabel = !hasDate
        ? l.filterDate
        : '${filter.createdFrom == null ? '…' : formatDateShort(context, filter.createdFrom)} – '
              '${filter.createdTo == null ? '…' : formatDateShort(context, filter.createdTo)}';

    Widget chip({
      required String label,
      required bool selected,
      required VoidCallback onTap,
      IconData? icon,
      bool dropdown = true,
    }) => Padding(
      padding: const EdgeInsets.only(right: Insets.sm),
      child: FilterPill(
        label: label,
        icon: selected ? Icons.check : icon,
        selected: selected,
        dropdown: dropdown,
        onTap: onTap,
      ),
    );

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(Insets.md, Insets.sm, Insets.md, Insets.sm),
        children: [
          for (final pill in leading)
            Padding(
              padding: const EdgeInsets.only(right: Insets.sm),
              child: pill,
            ),
          if (filter.activeFilterCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: Insets.sm),
              child: Tooltip(
                message: l.resetFilters,
                child: FilterPill(
                  label: '${filter.activeFilterCount}',
                  icon: Icons.filter_alt_off_outlined,
                  dropdown: false,
                  background: Theme.of(context).colorScheme.tertiaryContainer,
                  foreground: Theme.of(context).colorScheme.onTertiaryContainer,
                  onTap: () => onChanged(filter.cleared().copyWith(text: filter.text)),
                ),
              ),
            ),
          if (showInbox)
            chip(
              label: l.inbox,
              icon: Icons.inbox_outlined,
              selected: filter.inboxOnly,
              dropdown: false,
              onTap: () => onChanged(filter.copyWith(inboxOnly: !filter.inboxOnly)),
            ),
          chip(
            label: _summary(store, LabelKind.tag, filter.tagIds, l.tags),
            icon: Icons.sell_outlined,
            selected: filter.tagIds.isNotEmpty,
            onTap: () => _pick(context, LabelKind.tag),
          ),
          chip(
            label: _summary(store, LabelKind.correspondent, filter.correspondentIds, l.correspondent),
            icon: Icons.person_outline,
            selected: filter.correspondentIds.isNotEmpty,
            onTap: () => _pick(context, LabelKind.correspondent),
          ),
          chip(
            label: _summary(store, LabelKind.documentType, filter.documentTypeIds, l.documentType),
            icon: Icons.category_outlined,
            selected: filter.documentTypeIds.isNotEmpty,
            onTap: () => _pick(context, LabelKind.documentType),
          ),
          chip(
            label: _summary(store, LabelKind.storagePath, filter.storagePathIds, l.storagePath),
            icon: Icons.folder_outlined,
            selected: filter.storagePathIds.isNotEmpty,
            onTap: () => _pick(context, LabelKind.storagePath),
          ),
          chip(label: dateLabel, icon: Icons.event_outlined, selected: hasDate, onTap: () => _pickDate(context)),
          if (hasCustomFields || filter.customFields.isNotEmpty)
            chip(
              label: switch (filter.customFields) {
                [] => l.customFieldsShort,
                [final c] => describeCondition(context, customFields[c.fieldId], c),
                final all => '${l.customFieldsShort} · ${all.length}',
              },
              icon: Icons.dashboard_customize_outlined,
              selected: filter.customFields.isNotEmpty,
              onTap: () async {
                final result = await editCustomFieldFilter(context, filter.customFields);
                if (result != null) onChanged(filter.copyWith(customFields: result));
              },
            ),
        ],
      ),
    );
  }
}

String sortFieldLabel(AppLocalizations l, SortField field) => switch (field) {
  SortField.created => l.sortCreated,
  SortField.added => l.sortAdded,
  SortField.modified => l.sortModified,
  SortField.title => l.sortTitle,
  SortField.correspondent => l.correspondent,
  SortField.documentType => l.documentType,
  SortField.archiveSerialNumber => l.asn,
  SortField.score => l.sortRelevance,
};

/// Sort menu button with field selection and direction toggle.
class SortMenuButton extends StatelessWidget {
  const SortMenuButton({super.key, required this.filter, required this.onChanged, this.includeRelevance = false});

  final DocumentFilter filter;
  final ValueChanged<DocumentFilter> onChanged;
  final bool includeRelevance;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fields = [
      if (includeRelevance) SortField.score,
      SortField.created,
      SortField.added,
      SortField.modified,
      SortField.title,
      SortField.correspondent,
      SortField.documentType,
      SortField.archiveSerialNumber,
    ];
    return MenuAnchor(
      builder: (context, controller, _) => IconButton(
        tooltip: l.sort,
        icon: const Icon(Icons.sort),
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
      menuChildren: [
        for (final f in fields)
          MenuItemButton(
            leadingIcon: Icon(filter.sortField == f ? Icons.radio_button_checked : Icons.radio_button_unchecked),
            onPressed: () => onChanged(filter.copyWith(sortField: f)),
            child: Text(sortFieldLabel(l, f)),
          ),
        const Divider(),
        MenuItemButton(
          leadingIcon: Icon(filter.sortDescending ? Icons.arrow_downward : Icons.arrow_upward),
          onPressed: () => onChanged(filter.copyWith(sortDescending: !filter.sortDescending)),
          child: Text(filter.sortDescending ? l.sortDescending : l.sortAscending),
        ),
      ],
    );
  }
}
