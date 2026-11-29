/// Small helpers for defensive JSON parsing.
///
/// Paperless-ngx changed some field formats between API versions (for example
/// `created` is a date-time up to API v8 and a plain date afterwards), so all
/// parsing goes through these tolerant helpers.
library;

int? asInt(Object? value) => switch (value) {
  int v => v,
  num v => v.toInt(),
  String v => int.tryParse(v),
  _ => null,
};

String? asString(Object? value) => value == null ? null : '$value';

bool asBool(Object? value, {bool fallback = false}) => switch (value) {
  bool v => v,
  num v => v != 0,
  String v => v.toLowerCase() == 'true',
  _ => fallback,
};

DateTime? asDateTime(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value);
}

/// Parses a calendar date (`2026-11-25` or a full timestamp) into a local
/// midnight [DateTime] so that dates never shift across time zones.
DateTime? asDate(Object? value) {
  if (value is! String || value.length < 10) return null;
  final parsed = DateTime.tryParse(value.substring(0, 10));
  if (parsed == null) return null;
  return DateTime(parsed.year, parsed.month, parsed.day);
}

List<int> asIntList(Object? value) {
  if (value is! List) return const [];
  return value.map(asInt).whereType<int>().toList();
}

Map<String, Object?> asMap(Object? value) {
  if (value is Map<String, Object?>) return value;
  if (value is Map) return value.map((k, v) => MapEntry('$k', v));
  return const {};
}

String formatApiDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
