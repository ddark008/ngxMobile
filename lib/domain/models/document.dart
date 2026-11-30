import '../../core/utils/json.dart';
import 'custom_field.dart';

/// Fields of a document the app can edit. The names are the Paperless-ngx API
/// field names and are used for PATCH payloads and conflict detection.
abstract final class DocumentField {
  static const title = 'title';
  static const created = 'created';
  static const correspondent = 'correspondent';
  static const documentType = 'document_type';
  static const storagePath = 'storage_path';
  static const tags = 'tags';
  static const archiveSerialNumber = 'archive_serial_number';

  /// List of `{field, value}` maps, sorted by field id.
  static const customFields = 'custom_fields';

  static const all = [
    title,
    created,
    correspondent,
    documentType,
    storagePath,
    tags,
    archiveSerialNumber,
    customFields,
  ];
}

class SearchHit {
  const SearchHit({this.score, this.highlights, this.noteHighlights, this.rank});

  factory SearchHit.fromJson(Map<String, Object?> json) => SearchHit(
    score: (json['score'] as num?)?.toDouble(),
    highlights: asString(json['highlights']),
    noteHighlights: asString(json['note_highlights']),
    rank: asInt(json['rank']),
  );

  final double? score;

  /// HTML snippet with `<span class="match">` around hits.
  final String? highlights;
  final String? noteHighlights;
  final int? rank;
}

class PaperlessDocument {
  const PaperlessDocument({
    required this.id,
    required this.title,
    this.content,
    this.created,
    this.added,
    this.modified,
    this.correspondentId,
    this.documentTypeId,
    this.storagePathId,
    this.tagIds = const [],
    this.archiveSerialNumber,
    this.originalFileName,
    this.archivedFileName,
    this.mimeType,
    this.pageCount,
    this.ownerId,
    this.userCanChange = true,
    this.notesCount = 0,
    this.customFields = const [],
    this.searchHit,
  });

  factory PaperlessDocument.fromJson(Map<String, Object?> json) {
    final notes = json['notes'];
    return PaperlessDocument(
      id: asInt(json['id'])!,
      title: asString(json['title']) ?? '',
      content: asString(json['content']),
      created: asDate(json['created_date']) ?? asDate(json['created']),
      added: asDateTime(json['added']),
      modified: asDateTime(json['modified']),
      correspondentId: asInt(json['correspondent']),
      documentTypeId: asInt(json['document_type']),
      storagePathId: asInt(json['storage_path']),
      tagIds: asIntList(json['tags']),
      archiveSerialNumber: asInt(json['archive_serial_number']),
      originalFileName: asString(json['original_file_name']),
      archivedFileName: asString(json['archived_file_name']),
      mimeType: asString(json['mime_type']),
      pageCount: asInt(json['page_count']),
      ownerId: asInt(json['owner']),
      userCanChange: asBool(json['user_can_change'], fallback: true),
      notesCount: notes is List ? notes.length : (asInt(json['num_notes']) ?? 0),
      customFields: parseCustomFieldValues(json['custom_fields']),
      searchHit: json['__search_hit__'] is Map ? SearchHit.fromJson(asMap(json['__search_hit__'])) : null,
    );
  }

  final int id;
  final String title;
  final String? content;
  final DateTime? created;
  final DateTime? added;
  final DateTime? modified;
  final int? correspondentId;
  final int? documentTypeId;
  final int? storagePathId;
  final List<int> tagIds;
  final int? archiveSerialNumber;
  final String? originalFileName;
  final String? archivedFileName;
  final String? mimeType;
  final int? pageCount;
  final int? ownerId;
  final bool userCanChange;
  final int notesCount;

  /// Custom field values in server order.
  final List<CustomFieldValue> customFields;
  final SearchHit? searchHit;

  bool get isPdf => mimeType == 'application/pdf' || archivedFileName != null;
  bool get isImage => mimeType?.startsWith('image/') ?? false;

  /// The file that is downloaded by default: the archived PDF if Paperless
  /// produced one, the original otherwise.
  String get downloadFileName {
    final base = title.trim().isEmpty ? 'document-$id' : title.trim();
    final safe = base.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    if (archivedFileName != null || mimeType == 'application/pdf') return '$safe.pdf';
    final original = originalFileName;
    final dot = original?.lastIndexOf('.') ?? -1;
    return dot > 0 ? '$safe${original!.substring(dot)}' : safe;
  }

  /// Values of the editable fields in API representation.
  Map<String, Object?> editableValues() => {
    DocumentField.title: title,
    DocumentField.created: created == null ? null : formatApiDate(created!),
    DocumentField.correspondent: correspondentId,
    DocumentField.documentType: documentTypeId,
    DocumentField.storagePath: storagePathId,
    DocumentField.tags: List<int>.from(tagIds)..sort(),
    DocumentField.archiveSerialNumber: archiveSerialNumber,
    DocumentField.customFields: customFieldsToJson(customFields),
  };

  /// Returns a copy with API-formatted field values applied (used for
  /// optimistic local updates).
  PaperlessDocument applyFields(Map<String, Object?> fields) {
    return PaperlessDocument(
      id: id,
      title: fields.containsKey(DocumentField.title) ? asString(fields[DocumentField.title]) ?? '' : title,
      content: content,
      created: fields.containsKey(DocumentField.created) ? asDate(fields[DocumentField.created]) : created,
      added: added,
      modified: modified,
      correspondentId: fields.containsKey(DocumentField.correspondent)
          ? asInt(fields[DocumentField.correspondent])
          : correspondentId,
      documentTypeId: fields.containsKey(DocumentField.documentType)
          ? asInt(fields[DocumentField.documentType])
          : documentTypeId,
      storagePathId: fields.containsKey(DocumentField.storagePath)
          ? asInt(fields[DocumentField.storagePath])
          : storagePathId,
      tagIds: fields.containsKey(DocumentField.tags) ? asIntList(fields[DocumentField.tags]) : tagIds,
      archiveSerialNumber: fields.containsKey(DocumentField.archiveSerialNumber)
          ? asInt(fields[DocumentField.archiveSerialNumber])
          : archiveSerialNumber,
      originalFileName: originalFileName,
      archivedFileName: archivedFileName,
      mimeType: mimeType,
      pageCount: pageCount,
      ownerId: ownerId,
      userCanChange: userCanChange,
      notesCount: notesCount,
      customFields: fields.containsKey(DocumentField.customFields)
          ? parseCustomFieldValues(fields[DocumentField.customFields])
          : customFields,
      searchHit: searchHit,
    );
  }

  @override
  bool operator ==(Object other) => other is PaperlessDocument && other.id == id && other.modified == modified;

  @override
  int get hashCode => Object.hash(id, modified);
}

class DocumentNote {
  const DocumentNote({required this.id, required this.note, this.created, this.user});

  factory DocumentNote.fromJson(Map<String, Object?> json) {
    final user = json['user'];
    return DocumentNote(
      id: asInt(json['id'])!,
      note: asString(json['note']) ?? '',
      created: asDateTime(json['created']),
      user: user is Map ? asString(asMap(user)['username']) : asString(user),
    );
  }

  final int id;
  final String note;
  final DateTime? created;
  final String? user;
}

class DocumentHistoryEntry {
  const DocumentHistoryEntry({required this.timestamp, required this.action, this.actor, this.changes = const {}});

  factory DocumentHistoryEntry.fromJson(Map<String, Object?> json) {
    final actor = json['actor'];
    final rawChanges = asMap(json['changes']);
    return DocumentHistoryEntry(
      timestamp: asDateTime(json['timestamp']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      action: asString(json['action']) ?? '',
      actor: actor is Map ? asString(asMap(actor)['username']) : null,
      changes: rawChanges.map((key, value) {
        if (value is List && value.length == 2) {
          return MapEntry(key, ('${value[0] ?? ''}', '${value[1] ?? ''}'));
        }
        if (value is Map) {
          // Many-to-many changes (tags): {type: m2m, operation: add, objects: [..]}
          final m = asMap(value);
          final objects = m['objects'];
          return MapEntry(key, (
            asString(m['operation']) ?? '',
            objects is List ? objects.join(', ') : '${objects ?? ''}',
          ));
        }
        return MapEntry(key, ('', '$value'));
      }),
    );
  }

  final DateTime timestamp;

  /// `create`, `update` or `delete`.
  final String action;
  final String? actor;

  /// Field name → (old value, new value).
  final Map<String, (String, String)> changes;
}

class DocumentMetadata {
  const DocumentMetadata({
    this.originalChecksum,
    this.originalSize,
    this.originalMimeType,
    this.mediaFilename,
    this.hasArchiveVersion = false,
    this.archiveSize,
    this.archiveChecksum,
    this.lang,
  });

  factory DocumentMetadata.fromJson(Map<String, Object?> json) => DocumentMetadata(
    originalChecksum: asString(json['original_checksum']),
    originalSize: asInt(json['original_size']),
    originalMimeType: asString(json['original_mime_type']),
    mediaFilename: asString(json['media_filename']),
    hasArchiveVersion: asBool(json['has_archive_version']),
    archiveSize: asInt(json['archive_size']),
    archiveChecksum: asString(json['archive_checksum']),
    lang: asString(json['lang']),
  );

  final String? originalChecksum;
  final int? originalSize;
  final String? originalMimeType;
  final String? mediaFilename;
  final bool hasArchiveVersion;
  final int? archiveSize;
  final String? archiveChecksum;
  final String? lang;
}

class DocumentSuggestions {
  const DocumentSuggestions({
    this.correspondents = const [],
    this.documentTypes = const [],
    this.storagePaths = const [],
    this.tags = const [],
    this.dates = const [],
  });

  factory DocumentSuggestions.fromJson(Map<String, Object?> json) => DocumentSuggestions(
    correspondents: asIntList(json['correspondents']),
    documentTypes: asIntList(json['document_types']),
    storagePaths: asIntList(json['storage_paths']),
    tags: asIntList(json['tags']),
    dates: (json['dates'] is List ? json['dates']! as List : const []).map(asDate).whereType<DateTime>().toList(),
  );

  final List<int> correspondents;
  final List<int> documentTypes;
  final List<int> storagePaths;
  final List<int> tags;
  final List<DateTime> dates;

  bool get isEmpty =>
      correspondents.isEmpty && documentTypes.isEmpty && storagePaths.isEmpty && tags.isEmpty && dates.isEmpty;
}

class Paginated<T> {
  const Paginated({required this.count, required this.results, this.hasNext = false});

  final int count;
  final List<T> results;
  final bool hasNext;
}
