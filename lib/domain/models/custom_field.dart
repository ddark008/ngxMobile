import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/utils/json.dart';

/// Data types of Paperless-ngx custom fields (`data_type`).
enum CustomFieldType {
  string('string'),
  longText('longtext'),
  url('url'),
  date('date'),
  boolean('boolean'),
  integer('integer'),
  float('float'),
  monetary('monetary'),
  documentLink('documentlink'),
  select('select');

  const CustomFieldType(this.apiName);
  final String apiName;

  static CustomFieldType? fromApi(String? name) => values.where((t) => t.apiName == name).firstOrNull;

  bool get isNumeric => this == integer || this == float || this == monetary;
  bool get isText => this == string || this == longText || this == url;
}

/// An option of a select field. Since Paperless-ngx 2.15 options have a
/// stable string id; older servers store the option's index instead.
@immutable
class SelectOption {
  const SelectOption({required this.id, required this.label});

  /// The value stored in documents: a `String` id or a legacy `int` index.
  final Object id;
  final String label;

  @override
  bool operator ==(Object other) => other is SelectOption && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);
}

/// Definition of a custom field (`GET /api/custom_fields/`).
@immutable
class CustomField {
  const CustomField({
    required this.id,
    required this.name,
    required this.type,
    this.selectOptions = const [],
    this.defaultCurrency,
    this.documentCount,
  });

  factory CustomField.fromJson(Map<String, Object?> json) {
    final extra = asMap(json['extra_data']);
    final rawOptions = extra['select_options'];
    final options = <SelectOption>[];
    if (rawOptions is List) {
      for (final (i, o) in rawOptions.indexed) {
        if (o is Map) {
          final m = asMap(o);
          options.add(SelectOption(id: asString(m['id']) ?? '$i', label: asString(m['label']) ?? ''));
        } else if (o != null) {
          options.add(SelectOption(id: i, label: '$o'));
        }
      }
    }
    return CustomField(
      id: asInt(json['id'])!,
      name: asString(json['name']) ?? '',
      // Unknown future types are shown read-only as text.
      type: CustomFieldType.fromApi(asString(json['data_type'])) ?? CustomFieldType.string,
      selectOptions: options,
      defaultCurrency: asString(extra['default_currency']),
      documentCount: asInt(json['document_count']),
    );
  }

  factory CustomField.decode(String source) => CustomField.fromJson(asMap(jsonDecode(source)));

  final int id;
  final String name;
  final CustomFieldType type;
  final List<SelectOption> selectOptions;

  /// ISO 4217 code used for monetary values without an explicit currency.
  final String? defaultCurrency;
  final int? documentCount;

  SelectOption? option(Object? value) {
    if (value == null) return null;
    return selectOptions.where((o) => '${o.id}' == '$value').firstOrNull;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'data_type': type.apiName,
    'extra_data': {
      if (selectOptions.isNotEmpty)
        'select_options': [
          for (final o in selectOptions)
            if (o.id is int) o.label else {'id': o.id, 'label': o.label},
        ],
      'default_currency': ?defaultCurrency,
    },
    'document_count': ?documentCount,
  };

  String encode() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is CustomField &&
      other.id == id &&
      other.name == name &&
      other.type == type &&
      listEquals(other.selectOptions, selectOptions) &&
      other.defaultCurrency == defaultCurrency;

  @override
  int get hashCode => Object.hash(id, name, type, Object.hashAll(selectOptions), defaultCurrency);
}

/// The value of one custom field on a document (`{"field": 3, "value": …}`).
/// Values use the API representation:
///
/// * text, url, date (`YYYY-MM-DD`), select (option id): `String`
/// * integer: `int`, float: `num`, boolean: `bool`
/// * monetary: `String` such as `EUR12.50` or `12.50`
/// * document link: `List<int>` of document ids
@immutable
class CustomFieldValue {
  const CustomFieldValue(this.fieldId, this.value);

  final int fieldId;
  final Object? value;

  Map<String, Object?> toJson() => {'field': fieldId, 'value': value};

  @override
  bool operator ==(Object other) =>
      other is CustomFieldValue && other.fieldId == fieldId && customValueEquals(other.value, value);

  @override
  int get hashCode => Object.hash(fieldId, jsonEncode(value));
}

/// Parses `custom_fields` of a document response or a stored JSON list.
List<CustomFieldValue> parseCustomFieldValues(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final e in raw)
      if (asInt(asMap(e)['field']) case final id?) CustomFieldValue(id, _normalize(asMap(e)['value'])),
  ];
}

Object? _normalize(Object? value) => value is List ? asIntList(value) : value;

/// API list representation, sorted by field id (stable for comparisons).
List<Map<String, Object?>> customFieldsToJson(Iterable<CustomFieldValue> values) =>
    (values.toList()..sort((a, b) => a.fieldId.compareTo(b.fieldId))).map((v) => v.toJson()).toList();

/// Field id → value.
Map<int, Object?> customFieldMap(Object? raw) => {for (final v in parseCustomFieldValues(raw)) v.fieldId: v.value};

bool customValueEquals(Object? a, Object? b) {
  if (a is List && b is List) return listEquals(a.map((e) => '$e').toList(), b.map((e) => '$e').toList());
  if (a is num && b is num) return a == b;
  return a == b;
}

/// Monetary values are stored as `EUR12.50` (currency + amount) or `12.50`.
@immutable
class MonetaryValue {
  const MonetaryValue({this.currency, required this.amount});

  static final _pattern = RegExp(r'^([A-Za-z]{3})?\s*(-?\d+(?:[.,]\d+)?)$');

  static MonetaryValue? parse(Object? raw) {
    if (raw is num) return MonetaryValue(amount: raw.toDouble());
    if (raw is! String) return null;
    final match = _pattern.firstMatch(raw.trim());
    if (match == null) return null;
    final amount = double.tryParse(match.group(2)!.replaceAll(',', '.'));
    if (amount == null) return null;
    return MonetaryValue(currency: match.group(1)?.toUpperCase(), amount: amount);
  }

  final String? currency;
  final double amount;

  String toApi() => '${currency ?? ''}${amount.toStringAsFixed(2)}';
}

/// Comparison operators of `custom_field_query` that the app uses.
enum CustomFieldOp {
  exists('exists'),
  contains('icontains'),
  exact('exact'),
  anyOf('in'),
  gte('gte'),
  lte('lte');

  const CustomFieldOp(this.apiName);
  final String apiName;
}

/// One custom field criterion of a [DocumentFilter].
@immutable
class CustomFieldCondition {
  const CustomFieldCondition({required this.fieldId, required this.op, this.value});

  factory CustomFieldCondition.fromJson(Map<String, Object?> json) => CustomFieldCondition(
    fieldId: asInt(json['field']) ?? 0,
    op: CustomFieldOp.values.asNameMap()[json['op']] ?? CustomFieldOp.exists,
    value: json['value'],
  );

  final int fieldId;
  final CustomFieldOp op;

  /// `exists`: unused; `contains`: String; `exact`: bool / String;
  /// `anyOf`: List of option ids; `gte`/`lte`: num or `YYYY-MM-DD`.
  final Object? value;

  /// Query term for `custom_field_query`.
  List<Object?> toQuery() => [fieldId, op.apiName, op == CustomFieldOp.exists ? true : value];

  Map<String, Object?> toJson() => {'field': fieldId, 'op': op.name, 'value': ?value};

  @override
  bool operator ==(Object other) =>
      other is CustomFieldCondition &&
      other.fieldId == fieldId &&
      other.op == op &&
      jsonEncode(other.value) == jsonEncode(value);

  @override
  int get hashCode => Object.hash(fieldId, op, jsonEncode(value));
}
