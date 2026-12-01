import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/json.dart';
import '../../domain/models/custom_field.dart';
import '../../domain/models/document.dart';
import '../../domain/models/document_filter.dart';

IconData customFieldIcon(CustomFieldType type) => switch (type) {
  CustomFieldType.string => Icons.short_text,
  CustomFieldType.longText => Icons.notes,
  CustomFieldType.url => Icons.link,
  CustomFieldType.date => Icons.event_outlined,
  CustomFieldType.boolean => Icons.check_box_outlined,
  CustomFieldType.integer => Icons.pin_outlined,
  CustomFieldType.float => Icons.functions,
  CustomFieldType.monetary => Icons.payments_outlined,
  CustomFieldType.documentLink => Icons.description_outlined,
  CustomFieldType.select => Icons.list_alt,
};

String formatMoney(BuildContext context, MonetaryValue money, String? defaultCurrency) {
  final currency = money.currency ?? defaultCurrency;
  final locale = Localizations.localeOf(context).toLanguageTag();
  if (currency == null) return NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: 2).format(money.amount);
  return NumberFormat.simpleCurrency(locale: locale, name: currency).format(money.amount);
}

/// Human readable value; document links are formatted by the caller.
String formatCustomFieldValue(BuildContext context, CustomField field, Object? value) {
  final l = context.l10n;
  if (value == null || (value is String && value.isEmpty) || (value is List && value.isEmpty)) return l.notAssigned;
  return switch (field.type) {
    CustomFieldType.date => formatDate(context, asDate(value)),
    CustomFieldType.boolean => asBool(value) ? l.yes : l.no,
    CustomFieldType.integer ||
    CustomFieldType.float => value is num ? formatNumber(context, value) : (num.tryParse('$value') ?? value).toString(),
    CustomFieldType.monetary => switch (MonetaryValue.parse(value)) {
      final money? => formatMoney(context, money, field.defaultCurrency),
      null => '$value',
    },
    CustomFieldType.select => field.option(value)?.label ?? '$value',
    CustomFieldType.documentLink => l.linkedDocuments(asIntList(value).length),
    _ => '$value',
  };
}

/// Title of a document from the local mirror, falling back to `#id`.
class LinkedDocumentTitle extends ConsumerWidget {
  const LinkedDocumentTitle({super.key, required this.documentId, this.style});

  final int documentId;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doc = ref.watch(documentProvider(documentId)).value;
    return Text(doc?.title ?? '#$documentId', style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
  }
}

/// Bottom sheet listing the server's custom fields (minus [exclude]).
Future<CustomField?> pickCustomField(BuildContext context, {Set<int> exclude = const {}}) =>
    showModalBottomSheet<CustomField>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _FieldPickerSheet(exclude: exclude),
    );

class _FieldPickerSheet extends ConsumerStatefulWidget {
  const _FieldPickerSheet({required this.exclude});

  final Set<int> exclude;

  @override
  ConsumerState<_FieldPickerSheet> createState() => _FieldPickerSheetState();
}

class _FieldPickerSheetState extends ConsumerState<_FieldPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final all =
        (ref.watch(customFieldsProvider).value ?? const {}).values.where((f) => !widget.exclude.contains(f.id)).toList()
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final visible = _query.isEmpty ? all : all.where((f) => f.name.toLowerCase().contains(_query)).toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, 0, Insets.page, Insets.sm),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(l.customFields, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          if (all.length > 8)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.page),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l.searchLabels(l.customFields),
                ),
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              ),
            ),
          Expanded(
            child: all.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(Insets.page),
                    child: Text(l.noCustomFieldsOnServer, textAlign: TextAlign.center),
                  )
                : ListView(
                    controller: controller,
                    children: [
                      for (final f in visible)
                        ListTile(
                          leading: Icon(customFieldIcon(f.type)),
                          title: Text(f.name),
                          subtitle: Text(customFieldTypeName(l, f.type)),
                          onTap: () => Navigator.pop(context, f),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

String customFieldTypeName(AppLocalizations l, CustomFieldType type) => switch (type) {
  CustomFieldType.string => l.cfTypeText,
  CustomFieldType.longText => l.cfTypeLongText,
  CustomFieldType.url => l.cfTypeUrl,
  CustomFieldType.date => l.cfTypeDate,
  CustomFieldType.boolean => l.cfTypeBoolean,
  CustomFieldType.integer => l.cfTypeInteger,
  CustomFieldType.float => l.cfTypeNumber,
  CustomFieldType.monetary => l.cfTypeMonetary,
  CustomFieldType.documentLink => l.cfTypeDocumentLink,
  CustomFieldType.select => l.cfTypeSelect,
};

/// Editor for one custom field value. Emits API representations.
class CustomFieldEditor extends StatefulWidget {
  const CustomFieldEditor({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
    required this.onRemove,
  });

  final CustomField field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final VoidCallback onRemove;

  @override
  State<CustomFieldEditor> createState() => _CustomFieldEditorState();
}

class _CustomFieldEditorState extends State<CustomFieldEditor> {
  TextEditingController? _text;
  String? _currency;

  CustomField get field => widget.field;

  @override
  void initState() {
    super.initState();
    final v = widget.value;
    switch (field.type) {
      case CustomFieldType.monetary:
        final money = MonetaryValue.parse(v);
        _currency = money?.currency ?? field.defaultCurrency;
        _text = TextEditingController(text: money == null ? '' : money.amount.toStringAsFixed(2));
      case CustomFieldType.string ||
          CustomFieldType.longText ||
          CustomFieldType.url ||
          CustomFieldType.integer ||
          CustomFieldType.float:
        _text = TextEditingController(text: v == null ? '' : '$v');
      default:
        break;
    }
  }

  @override
  void dispose() {
    _text?.dispose();
    super.dispose();
  }

  void _emitText(String raw) {
    final text = raw.trim();
    widget.onChanged(switch (field.type) {
      CustomFieldType.integer => text.isEmpty ? null : int.tryParse(text),
      CustomFieldType.float => text.isEmpty ? null : num.tryParse(text.replaceAll(',', '.')),
      CustomFieldType.monetary => _money(text),
      _ => text.isEmpty ? null : raw,
    });
  }

  String? _money(String text) {
    if (text.isEmpty) return null;
    final amount = double.tryParse(text.replaceAll(',', '.'));
    if (amount == null) return null;
    return MonetaryValue(currency: _currency, amount: amount).toApi();
  }

  String? _validate(String? raw) {
    final l = context.l10n;
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return null;
    return switch (field.type) {
      CustomFieldType.integer when int.tryParse(text) == null => l.invalidNumber,
      CustomFieldType.float ||
      CustomFieldType.monetary when double.tryParse(text.replaceAll(',', '.')) == null => l.invalidNumber,
      CustomFieldType.url when !(Uri.tryParse(text)?.hasScheme ?? false) => l.invalidUrl,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final remove = IconButton(
      tooltip: l.removeField(field.name),
      icon: const Icon(Icons.remove_circle_outline),
      onPressed: widget.onRemove,
    );
    final decoration = InputDecoration(
      labelText: field.name,
      prefixIcon: Icon(customFieldIcon(field.type)),
      suffixIcon: remove,
    );
    final v = widget.value;

    switch (field.type) {
      case CustomFieldType.string || CustomFieldType.longText || CustomFieldType.url:
        return TextFormField(
          controller: _text,
          decoration: decoration,
          minLines: field.type == CustomFieldType.longText ? 2 : 1,
          maxLines: field.type == CustomFieldType.longText ? 8 : 1,
          keyboardType: field.type == CustomFieldType.url ? TextInputType.url : TextInputType.text,
          textCapitalization: field.type == CustomFieldType.url
              ? TextCapitalization.none
              : TextCapitalization.sentences,
          validator: _validate,
          onChanged: _emitText,
        );
      case CustomFieldType.integer || CustomFieldType.float:
        return TextFormField(
          controller: _text,
          decoration: decoration,
          keyboardType: TextInputType.numberWithOptions(signed: true, decimal: field.type == CustomFieldType.float),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]'))],
          validator: _validate,
          onChanged: _emitText,
        );
      case CustomFieldType.monetary:
        return TextFormField(
          controller: _text,
          decoration: decoration.copyWith(
            prefixIcon: SizedBox(
              width: 72,
              child: Center(
                child: TextButton(onPressed: _pickCurrency, child: Text(_currency ?? l.currency)),
              ),
            ),
          ),
          keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]'))],
          validator: _validate,
          onChanged: _emitText,
        );
      case CustomFieldType.date:
        final date = asDate(v);
        return InkWell(
          borderRadius: Radii.all(Radii.md),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: date ?? DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime(DateTime.now().year + 50),
            );
            if (picked != null) widget.onChanged(formatApiDate(picked));
          },
          child: InputDecorator(
            decoration: decoration,
            child: Text(date == null ? l.notAssigned : formatDate(context, date)),
          ),
        );
      case CustomFieldType.boolean:
        return InputDecorator(
          decoration: decoration.copyWith(contentPadding: const EdgeInsets.symmetric(horizontal: Insets.md)),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(asBool(v) ? l.yes : l.no),
            value: asBool(v),
            onChanged: widget.onChanged,
          ),
        );
      case CustomFieldType.select:
        final selected = field.option(v);
        return DropdownButtonFormField<Object>(
          initialValue: selected?.id,
          isExpanded: true,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: decoration,
          items: [
            for (final o in field.selectOptions)
              DropdownMenuItem(
                value: o.id,
                child: Text(o.label, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: widget.onChanged,
        );
      case CustomFieldType.documentLink:
        final ids = asIntList(v);
        return InputDecorator(
          decoration: decoration,
          child: Wrap(
            spacing: Insets.xs,
            runSpacing: Insets.xs,
            children: [
              for (final id in ids)
                InputChip(
                  label: LinkedDocumentTitle(documentId: id),
                  onDeleted: () => widget.onChanged(ids.where((i) => i != id).toList()),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 18),
                label: Text(l.linkDocument),
                onPressed: () async {
                  final doc = await pickDocument(context, exclude: ids.toSet());
                  if (doc != null) widget.onChanged([...ids, doc.id]);
                },
              ),
            ],
          ),
        );
    }
  }

  Future<void> _pickCurrency() async {
    final l = context.l10n;
    final controller = TextEditingController(text: _currency ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.currency),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 3,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[A-Za-z]'))],
          decoration: InputDecoration(helperText: l.currencyHint),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l.apply)),
        ],
      ),
    );
    controller.dispose();
    if (result == null || !mounted) return;
    final code = result.trim().toUpperCase();
    setState(() => _currency = code.length == 3 ? code : null);
    _emitText(_text!.text);
  }
}

/// Searches documents by title (online, local mirror as fallback).
Future<PaperlessDocument?> pickDocument(BuildContext context, {Set<int> exclude = const {}}) =>
    showModalBottomSheet<PaperlessDocument>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _DocumentPickerSheet(exclude: exclude),
    );

class _DocumentPickerSheet extends ConsumerStatefulWidget {
  const _DocumentPickerSheet({required this.exclude});

  final Set<int> exclude;

  @override
  ConsumerState<_DocumentPickerSheet> createState() => _DocumentPickerSheetState();
}

class _DocumentPickerSheetState extends ConsumerState<_DocumentPickerSheet> {
  Timer? _debounce;
  List<PaperlessDocument> _results = const [];
  bool _loading = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _search(String text) async {
    final session = ref.read(sessionProvider);
    if (session == null) return;
    final generation = ++_generation;
    setState(() => _loading = true);
    try {
      final page = await session.documents.fetchPage(
        DocumentFilter(text: text, searchMode: SearchMode.title),
        page: 1,
        pageSize: 30,
      );
      if (mounted && generation == _generation) setState(() => _results = page.items);
    } catch (_) {
      if (mounted && generation == _generation) setState(() => _results = const []);
    } finally {
      if (mounted && generation == _generation) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final visible = _results.where((d) => !widget.exclude.contains(d.id)).toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.page, 0, Insets.page, Insets.sm),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchDocuments),
              onChanged: (v) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 350), () => _search(v.trim()));
              },
            ),
          ),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: ListView(
              controller: controller,
              children: [
                for (final d in visible)
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(d.title.isEmpty ? l.untitled : d.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(formatDate(context, d.created)),
                    onTap: () => Navigator.pop(context, d),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
