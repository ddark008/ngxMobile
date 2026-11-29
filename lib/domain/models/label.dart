import 'dart:ui';

import '../../core/utils/json.dart';

/// The four kinds of "labels" Paperless-ngx uses to organise documents.
enum LabelKind {
  tag('tags', 'tags__id__all'),
  correspondent('correspondents', 'correspondent__id__in'),
  documentType('document_types', 'document_type__id__in'),
  storagePath('storage_paths', 'storage_path__id__in');

  const LabelKind(this.endpoint, this.filterParam);

  /// REST collection name below `/api/`.
  final String endpoint;
  final String filterParam;
}

class Label {
  const Label({
    required this.kind,
    required this.id,
    required this.name,
    this.color,
    this.textColor,
    this.isInboxTag = false,
    this.documentCount,
    this.path,
    this.userCanChange = true,
  });

  factory Label.fromJson(LabelKind kind, Map<String, Object?> json) => Label(
    kind: kind,
    id: asInt(json['id'])!,
    name: asString(json['name']) ?? '',
    color: parseHexColor(asString(json['color'])),
    textColor: parseHexColor(asString(json['text_color'])),
    isInboxTag: asBool(json['is_inbox_tag']),
    documentCount: asInt(json['document_count']),
    path: asString(json['path']),
    userCanChange: asBool(json['user_can_change'], fallback: true),
  );

  final LabelKind kind;
  final int id;
  final String name;
  final Color? color;
  final Color? textColor;
  final bool isInboxTag;
  final int? documentCount;

  /// Storage path template (storage paths only).
  final String? path;
  final bool userCanChange;

  Label copyWith({String? name, Color? color, bool? isInboxTag, String? path}) => Label(
    kind: kind,
    id: id,
    name: name ?? this.name,
    color: color ?? this.color,
    textColor: textColor,
    isInboxTag: isInboxTag ?? this.isInboxTag,
    documentCount: documentCount,
    path: path ?? this.path,
    userCanChange: userCanChange,
  );

  @override
  bool operator ==(Object other) => other is Label && other.kind == kind && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(kind, id, name);
}

Color? parseHexColor(String? hex) {
  if (hex == null) return null;
  var value = hex.trim().replaceFirst('#', '');
  if (value.length == 3) value = value.split('').map((c) => '$c$c').join();
  if (value.length != 6) return null;
  final parsed = int.tryParse(value, radix: 16);
  return parsed == null ? null : Color(0xFF000000 | parsed);
}

String toHexColor(Color color) {
  final argb = color.toARGB32() & 0xFFFFFF;
  return '#${argb.toRadixString(16).padLeft(6, '0')}';
}

/// All labels of the active server, indexed by id for fast lookups.
class LabelStore {
  const LabelStore({
    this.tags = const {},
    this.correspondents = const {},
    this.documentTypes = const {},
    this.storagePaths = const {},
  });

  factory LabelStore.fromLabels(Iterable<Label> labels) {
    final maps = {for (final k in LabelKind.values) k: <int, Label>{}};
    for (final l in labels) {
      maps[l.kind]![l.id] = l;
    }
    return LabelStore(
      tags: maps[LabelKind.tag]!,
      correspondents: maps[LabelKind.correspondent]!,
      documentTypes: maps[LabelKind.documentType]!,
      storagePaths: maps[LabelKind.storagePath]!,
    );
  }

  final Map<int, Label> tags;
  final Map<int, Label> correspondents;
  final Map<int, Label> documentTypes;
  final Map<int, Label> storagePaths;

  Map<int, Label> of(LabelKind kind) => switch (kind) {
    LabelKind.tag => tags,
    LabelKind.correspondent => correspondents,
    LabelKind.documentType => documentTypes,
    LabelKind.storagePath => storagePaths,
  };

  /// Sorted alphabetically (case-insensitive).
  List<Label> sorted(LabelKind kind) =>
      of(kind).values.toList()..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Set<int> get inboxTagIds => {
    for (final t in tags.values)
      if (t.isInboxTag) t.id,
  };

  Label? find(LabelKind kind, int? id) => id == null ? null : of(kind)[id];
}
