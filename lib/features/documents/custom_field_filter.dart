import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/json.dart';
import '../../domain/models/custom_field.dart';
import '../../shared/widgets/custom_field_widgets.dart';

/// Short text for a criterion, e.g. "Amount ≥ 10" or "Status: Open".
String describeCondition(BuildContext context, CustomField? field, CustomFieldCondition c) {
  final l = context.l10n;
  final name = field?.name ?? '#${c.fieldId}';
  String value(Object? v) => field == null ? '$v' : formatCustomFieldValue(context, field, v);
  return switch (c.op) {
    CustomFieldOp.exists => l.cfConditionExists(name),
    CustomFieldOp.contains => l.cfConditionContains(name, '${c.value}'),
    CustomFieldOp.exact => '$name: ${value(c.value)}',
    CustomFieldOp.anyOf =>
      '$name: ${[
        for (final o in (c.value is List ? c.value! as List : [c.value])) value(o),
      ].join(', ')}',
    CustomFieldOp.gte => '$name ≥ ${field?.type == CustomFieldType.date ? value(c.value) : c.value}',
    CustomFieldOp.lte => '$name ≤ ${field?.type == CustomFieldType.date ? value(c.value) : c.value}',
  };
}

/// Sheet to edit the custom field criteria of a filter. Returns the new list
/// or null when dismissed.
Future<List<CustomFieldCondition>?> editCustomFieldFilter(BuildContext context, List<CustomFieldCondition> current) =>
    showModalBottomSheet<List<CustomFieldCondition>>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _FilterSheet(initial: current),
    );

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet({required this.initial});

  final List<CustomFieldCondition> initial;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late final List<CustomFieldCondition> _conditions = [...widget.initial];

  Future<void> _add() async {
    final field = await pickCustomField(context);
    if (field == null || !mounted) return;
    final added = await showDialog<List<CustomFieldCondition>>(
      context: context,
      builder: (_) => _ConditionDialog(field: field),
    );
    if (added != null && added.isNotEmpty) setState(() => _conditions.addAll(added));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fields = ref.watch(customFieldsProvider).value ?? const <int, CustomField>{};
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, 0, Insets.sm, Insets.sm),
            child: Row(
              children: [
                Expanded(child: Text(l.customFields, style: Theme.of(context).textTheme.titleLarge)),
                FilledButton(onPressed: () => Navigator.pop(context, _conditions), child: Text(l.apply)),
              ],
            ),
          ),
          if (_conditions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.page, vertical: Insets.md),
              child: Text(fields.isEmpty ? l.noCustomFieldsOnServer : l.cfFilterEmpty),
            ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final (i, c) in _conditions.indexed)
                  ListTile(
                    leading: Icon(customFieldIcon(fields[c.fieldId]?.type ?? CustomFieldType.string)),
                    title: Text(describeCondition(context, fields[c.fieldId], c)),
                    trailing: IconButton(
                      tooltip: l.remove,
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _conditions.removeAt(i)),
                    ),
                  ),
              ],
            ),
          ),
          ListTile(
            enabled: fields.isNotEmpty,
            leading: const Icon(Icons.add),
            title: Text(l.cfAddCondition),
            onTap: _add,
          ),
        ],
      ),
    );
  }
}

enum _Kind { exists, value }

class _ConditionDialog extends StatefulWidget {
  const _ConditionDialog({required this.field});

  final CustomField field;

  @override
  State<_ConditionDialog> createState() => _ConditionDialogState();
}

class _ConditionDialogState extends State<_ConditionDialog> {
  late _Kind _kind = widget.field.type == CustomFieldType.documentLink ? _Kind.exists : _Kind.value;
  final _text = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();
  DateTime? _from;
  DateTime? _to;
  bool _bool = true;
  final Set<Object> _options = {};

  CustomField get field => widget.field;

  @override
  void dispose() {
    _text.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  List<CustomFieldCondition> _result() {
    final id = field.id;
    if (_kind == _Kind.exists) return [CustomFieldCondition(fieldId: id, op: CustomFieldOp.exists)];
    num? number(String s) => num.tryParse(s.trim().replaceAll(',', '.'));
    return switch (field.type) {
      CustomFieldType.string || CustomFieldType.longText || CustomFieldType.url => [
        if (_text.text.trim().isNotEmpty)
          CustomFieldCondition(fieldId: id, op: CustomFieldOp.contains, value: _text.text.trim()),
      ],
      CustomFieldType.integer || CustomFieldType.float || CustomFieldType.monetary => [
        if (number(_min.text) case final v?) CustomFieldCondition(fieldId: id, op: CustomFieldOp.gte, value: v),
        if (number(_max.text) case final v?) CustomFieldCondition(fieldId: id, op: CustomFieldOp.lte, value: v),
      ],
      CustomFieldType.date => [
        if (_from != null) CustomFieldCondition(fieldId: id, op: CustomFieldOp.gte, value: formatApiDate(_from!)),
        if (_to != null) CustomFieldCondition(fieldId: id, op: CustomFieldOp.lte, value: formatApiDate(_to!)),
      ],
      CustomFieldType.boolean => [CustomFieldCondition(fieldId: id, op: CustomFieldOp.exact, value: _bool)],
      CustomFieldType.select => [
        if (_options.isNotEmpty) CustomFieldCondition(fieldId: id, op: CustomFieldOp.anyOf, value: _options.toList()),
      ],
      CustomFieldType.documentLink => [CustomFieldCondition(fieldId: id, op: CustomFieldOp.exists)],
    };
  }

  Future<void> _pickDate(bool from) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (from ? _from : _to) ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(DateTime.now().year + 50),
    );
    if (picked != null) setState(() => from ? _from = picked : _to = picked);
  }

  Widget _valueEditor(BuildContext context) {
    final l = context.l10n;
    final numberFormatter = [FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]'))];
    const numberKeyboard = TextInputType.numberWithOptions(signed: true, decimal: true);
    return switch (field.type) {
      CustomFieldType.string || CustomFieldType.longText || CustomFieldType.url => TextField(
        controller: _text,
        autofocus: true,
        decoration: InputDecoration(labelText: l.cfContains),
      ),
      CustomFieldType.integer || CustomFieldType.float || CustomFieldType.monetary => Row(
        children: [
          Expanded(
            child: TextField(
              controller: _min,
              keyboardType: numberKeyboard,
              inputFormatters: numberFormatter,
              decoration: InputDecoration(labelText: l.cfFrom),
            ),
          ),
          const SizedBox(width: Insets.md),
          Expanded(
            child: TextField(
              controller: _max,
              keyboardType: numberKeyboard,
              inputFormatters: numberFormatter,
              decoration: InputDecoration(labelText: l.cfTo),
            ),
          ),
        ],
      ),
      CustomFieldType.date => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(l.cfFrom),
            subtitle: Text(_from == null ? '–' : formatDate(context, _from)),
            onTap: () => _pickDate(true),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(l.cfTo),
            subtitle: Text(_to == null ? '–' : formatDate(context, _to)),
            onTap: () => _pickDate(false),
          ),
        ],
      ),
      CustomFieldType.boolean => SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: true, label: Text(l.yes)),
          ButtonSegment(value: false, label: Text(l.no)),
        ],
        selected: {_bool},
        onSelectionChanged: (s) => setState(() => _bool = s.first),
      ),
      CustomFieldType.select => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final o in field.selectOptions)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(o.label),
              value: _options.contains(o.id),
              onChanged: (v) => setState(() => v! ? _options.add(o.id) : _options.remove(o.id)),
            ),
        ],
      ),
      CustomFieldType.documentLink => const SizedBox.shrink(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(field.name),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (field.type != CustomFieldType.documentLink)
            SegmentedButton<_Kind>(
              segments: [
                ButtonSegment(value: _Kind.value, label: Text(l.cfByValue)),
                ButtonSegment(value: _Kind.exists, label: Text(l.cfHasField)),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
          if (_kind == _Kind.value) ...[const SizedBox(height: Insets.lg), _valueEditor(context)],
          if (_kind == _Kind.exists || field.type == CustomFieldType.documentLink)
            Padding(
              padding: const EdgeInsets.only(top: Insets.md),
              child: Text(l.cfHasFieldHint(field.name)),
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _result()), child: Text(l.add)),
      ],
    );
  }
}
