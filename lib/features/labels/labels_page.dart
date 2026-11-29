import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../domain/models/label.dart';
import '../../shared/widgets/label_chips.dart';
import '../../shared/widgets/label_picker.dart';
import '../../shared/widgets/states.dart';

/// List of tags / correspondents / document types / storage paths with
/// create, rename and delete.
class LabelsPage extends ConsumerStatefulWidget {
  const LabelsPage({super.key, required this.kind});

  final LabelKind kind;

  @override
  ConsumerState<LabelsPage> createState() => _LabelsPageState();
}

class _LabelsPageState extends ConsumerState<LabelsPage> {
  String _query = '';

  Future<void> _refresh() async {
    try {
      await ref.read(sessionProvider)?.labels.refresh();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final labels = ref.watch(labelsProvider);
    final offline = ref.watch(isOfflineProvider);
    final all = labels.value?.sorted(widget.kind) ?? const <Label>[];
    final items = _query.isEmpty ? all : all.where((e) => e.name.toLowerCase().contains(_query)).toList();
    final title = labelKindName(l, widget.kind, plural: true);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, 0, Insets.page, Insets.sm),
            child: SearchBar(
              hintText: l.searchLabels(title),
              leading: const Icon(Icons.search),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
        ),
      ),
      floatingActionButton: offline
          ? null
          : FloatingActionButton(
              heroTag: 'label-add',
              tooltip: l.createNew,
              onPressed: () => showLabelEditor(context, ref, kind: widget.kind),
              child: const Icon(Icons.add),
            ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: labels.isLoading && all.isEmpty
            ? const DocumentListSkeleton(compact: true)
            : items.isEmpty
            ? ListView(
                children: [
                  SizedBox(
                    height: 400,
                    child: EmptyState(icon: labelKindIcon(widget.kind), title: l.noLabelsFound),
                  ),
                ],
              )
            : ListView.builder(
                padding: EdgeInsets.only(bottom: 96 + MediaQuery.paddingOf(context).bottom),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final label = items[i];
                  return ListTile(
                    leading: label.kind == LabelKind.tag
                        ? CircleAvatar(
                            radius: 12,
                            backgroundColor: label.color ?? Theme.of(context).colorScheme.secondary,
                          )
                        : Icon(labelKindIcon(label.kind)),
                    title: Text(label.name),
                    subtitle: Text(
                      [
                        if (label.documentCount != null) l.documentCount(label.documentCount!),
                        if (label.isInboxTag) l.inboxTag,
                        if (label.path != null) label.path!,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => context.push(Routes.labelDocuments(label.kind, label.id)),
                    trailing: label.userCanChange && !offline
                        ? MenuAnchor(
                            builder: (context, c, _) => IconButton(
                              tooltip: l.moreActions,
                              icon: const Icon(Icons.more_vert),
                              onPressed: () => c.isOpen ? c.close() : c.open(),
                            ),
                            menuChildren: [
                              MenuItemButton(
                                leadingIcon: const Icon(Icons.edit_outlined),
                                onPressed: () => showLabelEditor(context, ref, kind: label.kind, label: label),
                                child: Text(l.edit),
                              ),
                              MenuItemButton(
                                leadingIcon: const Icon(Icons.delete_outline),
                                onPressed: () => _delete(label),
                                child: Text(l.delete),
                              ),
                            ],
                          )
                        : null,
                  );
                },
              ),
      ),
    );
  }

  Future<void> _delete(Label label) async {
    final l = context.l10n;
    final ok = await confirm(
      context,
      title: l.deleteLabelTitle(label.name),
      message: l.deleteLabelMessage,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(sessionProvider)?.labels.delete(label);
      if (mounted) showSnack(context, l.labelDeleted);
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    }
  }
}

const _tagPalette = [
  Color(0xFFE53935), Color(0xFFD81B60), Color(0xFF8E24AA), Color(0xFF5E35B1), Color(0xFF3949AB), //
  Color(0xFF1E88E5), Color(0xFF00897B), Color(0xFF43A047), Color(0xFFC0CA33), Color(0xFFFB8C00),
  Color(0xFF6D4C41), Color(0xFF546E7A),
];

Future<void> showLabelEditor(BuildContext context, WidgetRef ref, {required LabelKind kind, Label? label}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _LabelEditor(kind: kind, label: label),
    );

class _LabelEditor extends ConsumerStatefulWidget {
  const _LabelEditor({required this.kind, this.label});

  final LabelKind kind;
  final Label? label;

  @override
  ConsumerState<_LabelEditor> createState() => _LabelEditorState();
}

class _LabelEditorState extends ConsumerState<_LabelEditor> {
  late final _name = TextEditingController(text: widget.label?.name ?? '');
  late final _path = TextEditingController(
    text: widget.label?.path ?? '{{ created_year }}/{{ correspondent }}/{{ title }}',
  );
  late Color _color = widget.label?.color ?? _tagPalette[5];
  late bool _inbox = widget.label?.isInboxTag ?? false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _path.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    final repo = ref.read(sessionProvider)?.labels;
    if (repo == null) return;
    setState(() => _saving = true);
    try {
      if (widget.label == null) {
        await repo.create(widget.kind, name: _name.text, color: _color, isInbox: _inbox, path: _path.text);
      } else {
        await repo.update(widget.label!, name: _name.text, color: _color, isInbox: _inbox, path: _path.text);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.label == null ? l.createLabelTitle(labelKindName(l, widget.kind)) : l.editLabelTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l.name),
            ),
            if (widget.kind == LabelKind.storagePath) ...[
              const SizedBox(height: Insets.md),
              TextField(
                controller: _path,
                decoration: InputDecoration(labelText: l.pathTemplate),
              ),
            ],
            if (widget.kind == LabelKind.tag) ...[
              const SizedBox(height: Insets.lg),
              Text(l.color, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: Insets.sm),
              Wrap(
                spacing: Insets.sm,
                runSpacing: Insets.sm,
                children: [
                  for (final c in _tagPalette)
                    Semantics(
                      selected: c == _color,
                      button: true,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => setState(() => _color = c),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: c,
                          child: c.toARGB32() == _color.toARGB32()
                              ? const Icon(Icons.check, color: Colors.white, size: 18)
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Insets.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.inboxTag),
                subtitle: Text(l.inboxTagHint),
                value: _inbox,
                onChanged: (v) => setState(() => _inbox = v),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: _saving ? null : _save, child: Text(l.save)),
      ],
    );
  }
}
