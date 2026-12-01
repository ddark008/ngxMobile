import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/label.dart';
import 'label_chips.dart';
import 'states.dart';

String labelKindName(AppLocalizations l, LabelKind kind, {bool plural = false}) => switch (kind) {
  LabelKind.tag => plural ? l.tags : l.tag,
  LabelKind.correspondent => plural ? l.correspondents : l.correspondent,
  LabelKind.documentType => plural ? l.documentTypes : l.documentType,
  LabelKind.storagePath => plural ? l.storagePaths : l.storagePath,
};

/// Result of a single selection. `null` result from the sheet means
/// "cancelled"; [LabelSelection.none] means "cleared".
class LabelSelection {
  const LabelSelection(this.id);
  static const none = LabelSelection(null);
  final int? id;
}

Future<LabelSelection?> pickLabel(
  BuildContext context, {
  required LabelKind kind,
  int? selected,
  bool allowNone = true,
  bool allowCreate = true,
}) => showModalBottomSheet<LabelSelection>(
  useRootNavigator: true,
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      _LabelPickerSheet(kind: kind, initial: {?selected}, multi: false, allowNone: allowNone, allowCreate: allowCreate),
);

Future<Set<int>?> pickLabels(
  BuildContext context, {
  required LabelKind kind,
  required Set<int> selected,
  bool allowCreate = true,
  String? title,
}) => showModalBottomSheet<Set<int>>(
  useRootNavigator: true,
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _LabelPickerSheet(
    kind: kind,
    initial: selected,
    multi: true,
    allowNone: false,
    allowCreate: allowCreate,
    title: title,
  ),
);

class _LabelPickerSheet extends ConsumerStatefulWidget {
  const _LabelPickerSheet({
    required this.kind,
    required this.initial,
    required this.multi,
    required this.allowNone,
    required this.allowCreate,
    this.title,
  });

  final LabelKind kind;
  final Set<int> initial;
  final bool multi;
  final bool allowNone;
  final bool allowCreate;
  final String? title;

  @override
  ConsumerState<_LabelPickerSheet> createState() => _LabelPickerSheetState();
}

class _LabelPickerSheetState extends ConsumerState<_LabelPickerSheet> {
  late final Set<int> _selected = {...widget.initial};
  final _search = TextEditingController();
  bool _creating = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _create(String name) async {
    final session = ref.read(sessionProvider);
    if (session == null) return;
    setState(() => _creating = true);
    try {
      final label = await session.labels.create(widget.kind, name: name);
      if (!mounted) return;
      if (widget.multi) {
        setState(() {
          _selected.add(label.id);
          _search.clear();
        });
      } else {
        Navigator.pop(context, LabelSelection(label.id));
      }
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final store = ref.watch(labelStoreProvider);
    final offline = ref.watch(isOfflineProvider);
    final query = _search.text.trim().toLowerCase();
    final all = store.sorted(widget.kind);
    final items = query.isEmpty ? all : all.where((e) => e.name.toLowerCase().contains(query)).toList();
    // Selected entries first for multi-select.
    if (widget.multi && query.isEmpty) {
      items.sort((a, b) {
        final sa = _selected.contains(a.id) ? 0 : 1;
        final sb = _selected.contains(b.id) ? 0 : 1;
        return sa != sb ? sa - sb : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    }
    final exactMatch = all.any((e) => e.name.toLowerCase() == query);
    final canCreate = widget.allowCreate && query.isNotEmpty && !exactMatch && !offline;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, 0, Insets.sm, Insets.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title ?? labelKindName(l, widget.kind, plural: widget.multi),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (widget.multi)
                  FilledButton(onPressed: () => Navigator.pop(context, _selected), child: Text(l.apply)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.page),
            child: TextField(
              controller: _search,
              autofocus: false,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l.searchLabels(labelKindName(l, widget.kind, plural: true)),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (value) {
                if (canCreate) _create(value.trim());
              },
            ),
          ),
          const SizedBox(height: Insets.sm),
          Expanded(
            child: ListView(
              controller: scrollController,
              children: [
                if (canCreate)
                  ListTile(
                    leading: _creating
                        ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.add),
                    title: Text(l.createLabel(_search.text.trim())),
                    onTap: _creating ? null : () => _create(_search.text.trim()),
                  ),
                if (widget.allowNone && query.isEmpty)
                  ListTile(
                    leading: const Icon(Icons.block),
                    title: Text(l.noneSelected),
                    trailing: widget.initial.isEmpty ? const Icon(Icons.check) : null,
                    onTap: () => Navigator.pop(context, LabelSelection.none),
                  ),
                for (final label in items)
                  widget.multi
                      ? CheckboxListTile(
                          value: _selected.contains(label.id),
                          onChanged: (v) => setState(() => v! ? _selected.add(label.id) : _selected.remove(label.id)),
                          title: Align(
                            alignment: Alignment.centerLeft,
                            child: _LabelTitle(label: label),
                          ),
                          subtitle: label.documentCount == null ? null : Text(l.documentCount(label.documentCount!)),
                          controlAffinity: ListTileControlAffinity.leading,
                        )
                      : ListTile(
                          leading: Icon(labelKindIcon(label.kind)),
                          title: _LabelTitle(label: label),
                          subtitle: label.documentCount == null ? null : Text(l.documentCount(label.documentCount!)),
                          trailing: widget.initial.contains(label.id) ? const Icon(Icons.check) : null,
                          onTap: () => Navigator.pop(context, LabelSelection(label.id)),
                        ),
                if (items.isEmpty && !canCreate)
                  Padding(
                    padding: const EdgeInsets.all(Insets.xl),
                    child: Text(l.noLabelsFound, textAlign: TextAlign.center),
                  ),
                SizedBox(height: MediaQuery.paddingOf(context).bottom + Insets.lg),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LabelTitle extends StatelessWidget {
  const _LabelTitle({required this.label});

  final Label label;

  @override
  Widget build(BuildContext context) => label.kind == LabelKind.tag ? TagPill(tag: label) : Text(label.name);
}
