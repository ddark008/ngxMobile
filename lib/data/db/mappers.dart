import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/models/custom_field.dart';
import '../../domain/models/document.dart';
import '../../domain/models/label.dart';
import '../../domain/models/server.dart';
import '../../domain/models/sync_models.dart';
import 'app_database.dart';

String encodeTagIds(List<int> ids) => ids.isEmpty ? ',' : ',${ids.join(',')},';

List<int> decodeTagIds(String raw) => raw.split(',').where((s) => s.isNotEmpty).map(int.parse).toList();

extension CachedDocumentMapping on CachedDocument {
  PaperlessDocument toDomain() => PaperlessDocument(
    id: id,
    title: title,
    content: content,
    created: created,
    added: added,
    modified: modified,
    correspondentId: correspondentId,
    documentTypeId: documentTypeId,
    storagePathId: storagePathId,
    tagIds: decodeTagIds(tagIds),
    archiveSerialNumber: archiveSerialNumber,
    originalFileName: originalFileName,
    archivedFileName: archivedFileName,
    mimeType: mimeType,
    pageCount: pageCount,
    ownerId: ownerId,
    userCanChange: userCanChange,
    notesCount: notesCount,
    customFields: parseCustomFieldValues(jsonDecode(customFields)),
  );
}

extension DocumentToCompanion on PaperlessDocument {
  /// [withContent] = false leaves an existing locally stored content untouched
  /// (list responses only contain truncated content).
  CachedDocumentsCompanion toCompanion(int profileId, {required bool withContent}) => CachedDocumentsCompanion(
    profileId: Value(profileId),
    id: Value(id),
    title: Value(title),
    content: withContent ? Value(content) : const Value.absent(),
    created: Value(created),
    added: Value(added),
    modified: Value(modified),
    correspondentId: Value(correspondentId),
    documentTypeId: Value(documentTypeId),
    storagePathId: Value(storagePathId),
    tagIds: Value(encodeTagIds(tagIds)),
    archiveSerialNumber: Value(archiveSerialNumber),
    originalFileName: Value(originalFileName),
    archivedFileName: Value(archivedFileName),
    mimeType: Value(mimeType),
    pageCount: Value(pageCount),
    ownerId: Value(ownerId),
    userCanChange: Value(userCanChange),
    notesCount: Value(notesCount),
    customFields: Value(jsonEncode(customFieldsToJson(customFields))),
    cachedAt: Value(DateTime.now()),
  );
}

extension CachedLabelMapping on CachedLabel {
  Label toDomain() => Label(
    kind: LabelKind.values[kind],
    id: id,
    name: name,
    color: parseHexColor(color),
    textColor: parseHexColor(textColor),
    isInboxTag: isInboxTag,
    documentCount: documentCount,
    path: path,
    userCanChange: userCanChange,
  );
}

extension LabelToCompanion on Label {
  CachedLabelsCompanion toCompanion(int profileId) => CachedLabelsCompanion.insert(
    profileId: profileId,
    kind: kind.index,
    id: id,
    name: name,
    color: Value(color == null ? null : toHexColor(color!)),
    textColor: Value(textColor == null ? null : toHexColor(textColor!)),
    isInboxTag: Value(isInboxTag),
    documentCount: Value(documentCount),
    path: Value(path),
    userCanChange: Value(userCanChange),
  );
}

extension ServerProfileMapping on ServerProfileRow {
  ServerProfile toDomain() => ServerProfile(
    id: id,
    name: name,
    baseUrl: baseUrl,
    username: username,
    apiVersion: apiVersion,
    serverVersion: serverVersion,
    lastUsedAt: lastUsedAt,
  );
}

extension PendingChangeMapping on PendingChangeRow {
  PendingChange toDomain({String? title}) => PendingChange(
    id: id,
    profileId: profileId,
    documentId: documentId,
    type: PendingChangeType.values.asNameMap()[type] ?? PendingChangeType.update,
    state: PendingChangeState.values.asNameMap()[state] ?? PendingChangeState.pending,
    createdAt: createdAt,
    changes: PendingChange.decodeMap(changes),
    base: PendingChange.decodeMap(base),
    baseModified: baseModified,
    serverValues: serverValues == null ? null : PendingChange.decodeMap(serverValues),
    attempts: attempts,
    lastError: lastError,
    documentTitle: title,
  );
}

extension UploadJobMapping on UploadJobRow {
  UploadJob toDomain() => UploadJob(
    id: id,
    profileId: profileId,
    filePath: filePath,
    fileName: fileName,
    mimeType: mimeType,
    sizeBytes: sizeBytes,
    metadata: UploadMetadata.fromJson(PendingChange.decodeMap(metadata)),
    state: UploadState.values.asNameMap()[state] ?? UploadState.queued,
    progress: progress,
    taskId: taskId,
    documentId: documentId,
    error: error,
    attempts: attempts,
    createdAt: createdAt,
  );
}

String encodeMap(Map<String, Object?> map) => jsonEncode(map);
