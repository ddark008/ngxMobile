import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/utils/json.dart';
import 'custom_field.dart';

/// Sort keys supported by the Paperless-ngx `ordering` parameter.
enum SortField {
  created('created'),
  added('added'),
  modified('modified'),
  title('title'),
  correspondent('correspondent__name'),
  documentType('document_type__name'),
  archiveSerialNumber('archive_serial_number'),

  /// Relevance; only meaningful together with a full-text query.
  score('score');

  const SortField(this.apiName);
  final String apiName;
}

/// How [DocumentFilter.text] is matched.
enum SearchMode {
  /// Matches title and OCR content (`title_content`) – fast, substring based.
  titleContent,

  /// Whoosh full-text index (`query`) with ranking, highlights and
  /// advanced syntax such as `tag:invoice created:[2024 to 2025]`.
  fullText,

  /// Title only (`title__icontains`).
  title,
}

@immutable
class DocumentFilter {
  const DocumentFilter({
    this.text = '',
    this.searchMode = SearchMode.titleContent,
    this.tagIds = const {},
    this.excludedTagIds = const {},
    this.correspondentIds = const {},
    this.documentTypeIds = const {},
    this.storagePathIds = const {},
    this.createdFrom,
    this.createdTo,
    this.addedFrom,
    this.addedTo,
    this.inboxOnly = false,
    this.customFields = const [],
    this.sortField = SortField.created,
    this.sortDescending = true,
  });

  factory DocumentFilter.fromJson(Map<String, Object?> json) {
    Set<int> ids(String key) => asIntList(json[key]).toSet();
    return DocumentFilter(
      text: asString(json['text']) ?? '',
      searchMode: SearchMode.values.asNameMap()[json['mode']] ?? SearchMode.titleContent,
      tagIds: ids('tags'),
      excludedTagIds: ids('excluded_tags'),
      correspondentIds: ids('correspondents'),
      documentTypeIds: ids('document_types'),
      storagePathIds: ids('storage_paths'),
      createdFrom: asDate(json['created_from']),
      createdTo: asDate(json['created_to']),
      addedFrom: asDate(json['added_from']),
      addedTo: asDate(json['added_to']),
      inboxOnly: asBool(json['inbox']),
      customFields: [
        if (json['custom_fields'] case final List<Object?> list)
          for (final c in list) CustomFieldCondition.fromJson(asMap(c)),
      ],
      sortField: SortField.values.asNameMap()[json['sort']] ?? SortField.created,
      sortDescending: asBool(json['desc'], fallback: true),
    );
  }

  factory DocumentFilter.decode(String source) => DocumentFilter.fromJson(asMap(jsonDecode(source)));

  final String text;
  final SearchMode searchMode;

  /// Documents must carry *all* of these tags.
  final Set<int> tagIds;

  /// Documents must carry *none* of these tags.
  final Set<int> excludedTagIds;
  final Set<int> correspondentIds;
  final Set<int> documentTypeIds;
  final Set<int> storagePathIds;
  final DateTime? createdFrom;
  final DateTime? createdTo;
  final DateTime? addedFrom;
  final DateTime? addedTo;
  final bool inboxOnly;

  /// Custom field criteria; all of them must match.
  final List<CustomFieldCondition> customFields;
  final SortField sortField;
  final bool sortDescending;

  bool get hasText => text.trim().isNotEmpty;

  /// Number of active filter criteria (excluding text and sorting).
  int get activeFilterCount =>
      (tagIds.isNotEmpty ? 1 : 0) +
      (excludedTagIds.isNotEmpty ? 1 : 0) +
      (correspondentIds.isNotEmpty ? 1 : 0) +
      (documentTypeIds.isNotEmpty ? 1 : 0) +
      (storagePathIds.isNotEmpty ? 1 : 0) +
      (createdFrom != null || createdTo != null ? 1 : 0) +
      (addedFrom != null || addedTo != null ? 1 : 0) +
      (inboxOnly ? 1 : 0) +
      customFields.length;

  bool get isEmpty => !hasText && activeFilterCount == 0;

  /// The effective ordering: relevance sorting only works with full-text
  /// queries, so it silently falls back to the creation date otherwise.
  SortField get effectiveSortField =>
      sortField == SortField.score && !(hasText && searchMode == SearchMode.fullText) ? SortField.created : sortField;

  /// Query parameters for `GET /api/documents/`.
  Map<String, String> toQueryParameters() {
    String join(Set<int> ids) => (ids.toList()..sort()).join(',');
    final params = <String, String>{};
    final trimmed = text.trim();
    if (trimmed.isNotEmpty) {
      switch (searchMode) {
        case SearchMode.titleContent:
          params['title_content'] = trimmed;
        case SearchMode.fullText:
          params['query'] = trimmed;
        case SearchMode.title:
          params['title__icontains'] = trimmed;
      }
    }
    if (tagIds.isNotEmpty) params['tags__id__all'] = join(tagIds);
    if (excludedTagIds.isNotEmpty) params['tags__id__none'] = join(excludedTagIds);
    if (correspondentIds.isNotEmpty) params['correspondent__id__in'] = join(correspondentIds);
    if (documentTypeIds.isNotEmpty) params['document_type__id__in'] = join(documentTypeIds);
    if (storagePathIds.isNotEmpty) params['storage_path__id__in'] = join(storagePathIds);
    if (createdFrom != null) params['created__date__gte'] = formatApiDate(createdFrom!);
    if (createdTo != null) params['created__date__lte'] = formatApiDate(createdTo!);
    if (addedFrom != null) params['added__date__gte'] = formatApiDate(addedFrom!);
    if (addedTo != null) params['added__date__lte'] = formatApiDate(addedTo!);
    if (inboxOnly) params['is_in_inbox'] = 'true';
    if (customFields.isNotEmpty) {
      params['custom_field_query'] = jsonEncode([
        'AND',
        [for (final c in customFields) c.toQuery()],
      ]);
    }
    final field = effectiveSortField;
    // Relevance is the natural order of full-text results: omit `ordering`.
    if (field != SortField.score) {
      params['ordering'] = '${sortDescending ? '-' : ''}${field.apiName}';
    }
    return params;
  }

  Map<String, Object?> toJson() => {
    if (text.isNotEmpty) 'text': text,
    'mode': searchMode.name,
    if (tagIds.isNotEmpty) 'tags': tagIds.toList(),
    if (excludedTagIds.isNotEmpty) 'excluded_tags': excludedTagIds.toList(),
    if (correspondentIds.isNotEmpty) 'correspondents': correspondentIds.toList(),
    if (documentTypeIds.isNotEmpty) 'document_types': documentTypeIds.toList(),
    if (storagePathIds.isNotEmpty) 'storage_paths': storagePathIds.toList(),
    if (createdFrom != null) 'created_from': formatApiDate(createdFrom!),
    if (createdTo != null) 'created_to': formatApiDate(createdTo!),
    if (addedFrom != null) 'added_from': formatApiDate(addedFrom!),
    if (addedTo != null) 'added_to': formatApiDate(addedTo!),
    if (inboxOnly) 'inbox': true,
    if (customFields.isNotEmpty) 'custom_fields': [for (final c in customFields) c.toJson()],
    'sort': sortField.name,
    'desc': sortDescending,
  };

  String encode() => jsonEncode(toJson());

  static const _unset = Object();

  DocumentFilter copyWith({
    String? text,
    SearchMode? searchMode,
    Set<int>? tagIds,
    Set<int>? excludedTagIds,
    Set<int>? correspondentIds,
    Set<int>? documentTypeIds,
    Set<int>? storagePathIds,
    Object? createdFrom = _unset,
    Object? createdTo = _unset,
    Object? addedFrom = _unset,
    Object? addedTo = _unset,
    bool? inboxOnly,
    List<CustomFieldCondition>? customFields,
    SortField? sortField,
    bool? sortDescending,
  }) => DocumentFilter(
    text: text ?? this.text,
    searchMode: searchMode ?? this.searchMode,
    tagIds: tagIds ?? this.tagIds,
    excludedTagIds: excludedTagIds ?? this.excludedTagIds,
    correspondentIds: correspondentIds ?? this.correspondentIds,
    documentTypeIds: documentTypeIds ?? this.documentTypeIds,
    storagePathIds: storagePathIds ?? this.storagePathIds,
    createdFrom: identical(createdFrom, _unset) ? this.createdFrom : createdFrom as DateTime?,
    createdTo: identical(createdTo, _unset) ? this.createdTo : createdTo as DateTime?,
    addedFrom: identical(addedFrom, _unset) ? this.addedFrom : addedFrom as DateTime?,
    addedTo: identical(addedTo, _unset) ? this.addedTo : addedTo as DateTime?,
    inboxOnly: inboxOnly ?? this.inboxOnly,
    customFields: customFields ?? this.customFields,
    sortField: sortField ?? this.sortField,
    sortDescending: sortDescending ?? this.sortDescending,
  );

  /// Keeps sorting and search mode, removes all criteria.
  DocumentFilter cleared() =>
      DocumentFilter(searchMode: searchMode, sortField: sortField, sortDescending: sortDescending);

  @override
  bool operator ==(Object other) =>
      other is DocumentFilter &&
      other.text == text &&
      other.searchMode == searchMode &&
      setEquals(other.tagIds, tagIds) &&
      setEquals(other.excludedTagIds, excludedTagIds) &&
      setEquals(other.correspondentIds, correspondentIds) &&
      setEquals(other.documentTypeIds, documentTypeIds) &&
      setEquals(other.storagePathIds, storagePathIds) &&
      other.createdFrom == createdFrom &&
      other.createdTo == createdTo &&
      other.addedFrom == addedFrom &&
      other.addedTo == addedTo &&
      other.inboxOnly == inboxOnly &&
      listEquals(other.customFields, customFields) &&
      other.sortField == sortField &&
      other.sortDescending == sortDescending;

  @override
  int get hashCode => Object.hash(
    text,
    searchMode,
    Object.hashAllUnordered(tagIds),
    Object.hashAllUnordered(excludedTagIds),
    Object.hashAllUnordered(correspondentIds),
    Object.hashAllUnordered(documentTypeIds),
    Object.hashAllUnordered(storagePathIds),
    createdFrom,
    createdTo,
    addedFrom,
    addedTo,
    inboxOnly,
    Object.hashAll(customFields),
    sortField,
    sortDescending,
  );
}
