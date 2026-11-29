import 'dart:convert';

import '../../core/utils/json.dart';

enum PendingChangeType { update, delete }

enum PendingChangeState {
  /// Waiting to be sent.
  pending,

  /// The server copy changed in a way that cannot be merged automatically.
  conflict,

  /// Sending failed permanently (e.g. validation or permission error).
  failed,
}

/// A local modification that has not yet been confirmed by the server.
class PendingChange {
  const PendingChange({
    required this.id,
    required this.profileId,
    required this.documentId,
    required this.type,
    required this.state,
    required this.createdAt,
    this.changes = const {},
    this.base = const {},
    this.baseModified,
    this.serverValues,
    this.attempts = 0,
    this.lastError,
    this.documentTitle,
  });

  final int id;
  final int profileId;
  final int documentId;
  final PendingChangeType type;
  final PendingChangeState state;
  final DateTime createdAt;

  /// New values of the edited fields (API representation).
  final Map<String, Object?> changes;

  /// Values of the same fields before the local edit (the common ancestor
  /// used for three-way merging).
  final Map<String, Object?> base;

  /// `modified` timestamp of the server copy the edit was based on.
  final DateTime? baseModified;

  /// Current server values of conflicting fields (only for conflicts).
  final Map<String, Object?>? serverValues;
  final int attempts;
  final String? lastError;
  final String? documentTitle;

  static Map<String, Object?> decodeMap(String? source) =>
      source == null || source.isEmpty ? const {} : asMap(jsonDecode(source));
}

enum UploadState { queued, uploading, processing, done, failed }

class UploadMetadata {
  const UploadMetadata({
    this.title,
    this.created,
    this.correspondentId,
    this.documentTypeId,
    this.storagePathId,
    this.tagIds = const [],
    this.archiveSerialNumber,
    this.removeInboxTags = false,
  });

  factory UploadMetadata.fromJson(Map<String, Object?> json) => UploadMetadata(
    title: asString(json['title']),
    created: asDate(json['created']),
    correspondentId: asInt(json['correspondent']),
    documentTypeId: asInt(json['document_type']),
    storagePathId: asInt(json['storage_path']),
    tagIds: asIntList(json['tags']),
    archiveSerialNumber: asInt(json['asn']),
    removeInboxTags: asBool(json['noInbox']),
  );

  final String? title;
  final DateTime? created;
  final int? correspondentId;
  final int? documentTypeId;
  final int? storagePathId;
  final List<int> tagIds;
  final int? archiveSerialNumber;

  /// Remove the inbox tags Paperless assigns to new documents once the
  /// upload was consumed (letters you wrote yourself need no review).
  final bool removeInboxTags;

  Map<String, Object?> toJson() => {
    if (title != null) 'title': title,
    if (created != null) 'created': formatApiDate(created!),
    if (correspondentId != null) 'correspondent': correspondentId,
    if (documentTypeId != null) 'document_type': documentTypeId,
    if (storagePathId != null) 'storage_path': storagePathId,
    if (tagIds.isNotEmpty) 'tags': tagIds,
    if (archiveSerialNumber != null) 'asn': archiveSerialNumber,
    if (removeInboxTags) 'noInbox': true,
  };

  UploadMetadata withTitle(String? newTitle) => UploadMetadata(
    title: newTitle,
    created: created,
    correspondentId: correspondentId,
    documentTypeId: documentTypeId,
    storagePathId: storagePathId,
    tagIds: tagIds,
    archiveSerialNumber: archiveSerialNumber,
    removeInboxTags: removeInboxTags,
  );
}

class UploadJob {
  const UploadJob({
    required this.id,
    required this.profileId,
    required this.filePath,
    required this.fileName,
    required this.state,
    required this.createdAt,
    this.mimeType,
    this.sizeBytes,
    this.metadata = const UploadMetadata(),
    this.progress = 0,
    this.taskId,
    this.documentId,
    this.error,
    this.attempts = 0,
  });

  final int id;
  final int profileId;
  final String filePath;
  final String fileName;
  final UploadState state;
  final DateTime createdAt;
  final String? mimeType;
  final int? sizeBytes;
  final UploadMetadata metadata;
  final double progress;
  final String? taskId;
  final int? documentId;
  final String? error;
  final int attempts;

  bool get isActive => state == UploadState.queued || state == UploadState.uploading || state == UploadState.processing;
}

/// Snapshot of the synchronisation subsystem shown in the UI.
class SyncStatus {
  const SyncStatus({
    this.isSyncing = false,
    this.lastSuccess,
    this.lastError,
    this.pendingCount = 0,
    this.conflictCount = 0,
    this.failedCount = 0,
    this.progressLabel,
  });

  final bool isSyncing;
  final DateTime? lastSuccess;
  final String? lastError;
  final int pendingCount;
  final int conflictCount;
  final int failedCount;
  final String? progressLabel;

  SyncStatus copyWith({
    bool? isSyncing,
    DateTime? lastSuccess,
    String? lastError,
    bool clearError = false,
    int? pendingCount,
    int? conflictCount,
    int? failedCount,
    String? progressLabel,
    bool clearProgress = false,
  }) => SyncStatus(
    isSyncing: isSyncing ?? this.isSyncing,
    lastSuccess: lastSuccess ?? this.lastSuccess,
    lastError: clearError ? null : (lastError ?? this.lastError),
    pendingCount: pendingCount ?? this.pendingCount,
    conflictCount: conflictCount ?? this.conflictCount,
    failedCount: failedCount ?? this.failedCount,
    progressLabel: clearProgress ? null : (progressLabel ?? this.progressLabel),
  );
}
