import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/sync_controller.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/json.dart';
import '../../domain/models/custom_field.dart';
import '../../domain/models/document.dart';
import '../../domain/models/label.dart';
import '../../shared/widgets/custom_field_widgets.dart';
import '../../shared/widgets/label_chips.dart';
import '../../shared/widgets/label_picker.dart';
import '../../shared/widgets/states.dart';
import 'document_providers.dart';

class DocumentEditPage extends ConsumerWidget {
  const DocumentEditPage({super.key, required this.documentId});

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
    return _EditForm(document: doc);
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({required this.document});

  final PaperlessDocument document;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.document.title);
  late final _asn = TextEditingController(text: widget.document.archiveSerialNumber?.toString() ?? '');
  late DateTime? _created = widget.document.created;
  late int? _correspondent = widget.document.correspondentId;
  late int? _type = widget.document.documentTypeId;
  late int? _storagePath = widget.document.storagePathId;
  late Set<int> _tags = {...widget.document.tagIds};

  /// Field id → value (API representation), in display order.
  late final Map<int, Object?> _customFields = {for (final v in widget.document.customFields) v.fieldId: v.value};
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _asn.dispose();
    super.dispose();
  }

  Map<String, Object?> get _values => {
    DocumentField.title: _title.text.trim(),
    DocumentField.created: _created == null ? null : formatApiDate(_created!),
    DocumentField.correspondent: _correspondent,
    DocumentField.documentType: _type,
    DocumentField.storagePath: _storagePath,
    DocumentField.tags: _tags.toList()..sort(),
    DocumentField.archiveSerialNumber: int.tryParse(_asn.text.trim()),
    DocumentField.customFields: customFieldsToJson(_customFields.entries.map((e) => CustomFieldValue(e.key, e.value))),
  };

  bool get _dirty {
    final original = widget.document.editableValues();
    final now = _values;
    return now.entries.any((e) {
      final o = original[e.key];
      if (o is List && e.value is List) return o.join(',') != (e.value! as List).join(',');
      return o != e.value;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final session = ref.read(sessionProvider);
    if (session == null) return;
    setState(() => _saving = true);
    try {
      await session.documents.queueUpdate(widget.document, _values);
      await ref.read(syncControllerProvider.notifier).pushNow();
      if (!mounted) return;
      final stillPending = ref.read(documentPendingProvider(widget.document.id)).isNotEmpty;
      final l = context.l10n;
      showSnack(context, ref.read(isOfflineProvider) || stillPending ? l.savedOffline : l.saved);
      context.pop();
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    final l = context.l10n;
    return confirm(context, title: l.discardChanges, message: l.discardChangesMessage, confirmLabel: l.discard);
  }

  Future<void> _pickSingle(LabelKind kind, int? current, ValueChanged<int?> apply) async {
    final result = await pickLabel(context, kind: kind, selected: current);
    if (result != null) setState(() => apply(result.id));
  }

  List<Widget> _customFieldSection(BuildContext context) {
    final l = context.l10n;
    final definitions = ref.watch(customFieldsProvider).value ?? const <int, CustomField>{};
    if (definitions.isEmpty && _customFields.isEmpty) return const [];
    return [
      const SizedBox(height: Insets.xl),
      Text(l.customFields, style: Theme.of(context).textTheme.titleSmall),
      for (final entry in _customFields.entries) ...[
        const SizedBox(height: Insets.lg),
        if (definitions[entry.key] case final field?)
          CustomFieldEditor(
            key: ValueKey('cf-${entry.key}'),
            field: field,
            value: entry.value,
            onChanged: (v) => setState(() => _customFields[entry.key] = v),
            onRemove: () => setState(() => _customFields.remove(entry.key)),
          )
        else
          // Field not visible to this user: the value is kept unchanged.
          InputDecorator(
            decoration: InputDecoration(labelText: '#${entry.key}', prefixIcon: const Icon(Icons.lock_outline)),
            child: Text('${entry.value ?? l.notAssigned}'),
          ),
      ],
      const SizedBox(height: Insets.md),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: definitions.length <= _customFields.length
              ? null
              : () async {
                  final field = await pickCustomField(context, exclude: _customFields.keys.toSet());
                  if (field != null) {
                    setState(
                      () => _customFields[field.id] = switch (field.type) {
                        CustomFieldType.boolean => false,
                        CustomFieldType.documentLink => <int>[],
                        _ => null,
                      },
                    );
                  }
                },
          icon: const Icon(Icons.add),
          label: Text(l.addCustomField),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final store = ref.watch(labelStoreProvider);
    final suggestions = ref.watch(isOfflineProvider)
        ? null
        : ref.watch(documentSuggestionsProvider(widget.document.id)).value;

    Widget labelField(LabelKind kind, IconData icon, int? value, ValueChanged<int?> apply, List<int> suggested) {
      final label = store.find(kind, value);
      final sugg = suggested.where((id) => id != value && store.find(kind, id) != null).toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: Radii.all(Radii.md),
            onTap: () => _pickSingle(kind, value, apply),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: labelKindName(l, kind),
                prefixIcon: Icon(icon),
                suffixIcon: value == null
                    ? const Icon(Icons.arrow_drop_down)
                    : IconButton(
                        tooltip: l.clear,
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => apply(null)),
                      ),
              ),
              child: Text(label?.name ?? l.notAssigned),
            ),
          ),
          if (sugg.isNotEmpty)
            _Suggestions(
              children: [
                for (final id in sugg)
                  ActionChip(
                    avatar: const Icon(Icons.auto_awesome, size: 16),
                    label: Text(store.find(kind, id)!.name),
                    onPressed: () => setState(() => apply(id)),
                  ),
              ],
            ),
        ],
      );
    }

    final tagSuggestions = (suggestions?.tags ?? const <int>[])
        .where((id) => !_tags.contains(id) && store.tags[id] != null)
        .toList();
    final dateSuggestions = (suggestions?.dates ?? const <DateTime>[]).where((d) => d != _created).take(4).toList();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.editDocument),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: Insets.sm),
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l.save),
              ),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              Insets.page,
              Insets.sm,
              Insets.page,
              MediaQuery.paddingOf(context).bottom + Insets.xxl,
            ),
            children: [
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l.title, prefixIcon: const Icon(Icons.title)),
                validator: (v) => (v?.trim().isEmpty ?? true) ? l.fieldRequired : null,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: Insets.lg),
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
                  decoration: InputDecoration(labelText: l.created, prefixIcon: const Icon(Icons.event_outlined)),
                  child: Text(formatDate(context, _created)),
                ),
              ),
              if (dateSuggestions.isNotEmpty)
                _Suggestions(
                  children: [
                    for (final d in dateSuggestions)
                      ActionChip(
                        avatar: const Icon(Icons.auto_awesome, size: 16),
                        label: Text(formatDate(context, d)),
                        onPressed: () => setState(() => _created = d),
                      ),
                  ],
                ),
              const SizedBox(height: Insets.lg),
              labelField(
                LabelKind.correspondent,
                Icons.person_outline,
                _correspondent,
                (v) => _correspondent = v,
                suggestions?.correspondents ?? const [],
              ),
              const SizedBox(height: Insets.lg),
              labelField(
                LabelKind.documentType,
                Icons.category_outlined,
                _type,
                (v) => _type = v,
                suggestions?.documentTypes ?? const [],
              ),
              const SizedBox(height: Insets.lg),
              labelField(
                LabelKind.storagePath,
                Icons.folder_outlined,
                _storagePath,
                (v) => _storagePath = v,
                suggestions?.storagePaths ?? const [],
              ),
              const SizedBox(height: Insets.lg),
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
                      ? Text(l.noTags)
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
              if (tagSuggestions.isNotEmpty)
                _Suggestions(
                  children: [
                    for (final id in tagSuggestions)
                      ActionChip(
                        avatar: const Icon(Icons.add, size: 16),
                        label: Text(store.tags[id]!.name),
                        onPressed: () => setState(() => _tags = {..._tags, id}),
                      ),
                  ],
                ),
              const SizedBox(height: Insets.lg),
              TextFormField(
                controller: _asn,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: l.asn, prefixIcon: const Icon(Icons.tag)),
                onChanged: (_) => setState(() {}),
              ),
              ..._customFieldSection(context),
              if (ref.watch(isOfflineProvider)) ...[
                const SizedBox(height: Insets.xl),
                Row(
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 18),
                    const SizedBox(width: Insets.sm),
                    Expanded(child: Text(l.editOfflineHint, style: Theme.of(context).textTheme.bodySmall)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Insets.sm, left: Insets.xs),
    child: Wrap(spacing: Insets.sm, runSpacing: Insets.xs, children: children),
  );
}
