import '../../core/utils/json.dart';

/// A configured Paperless-ngx server. The API token is *not* part of this
/// object; it lives in the platform's secure storage.
class ServerProfile {
  const ServerProfile({
    required this.id,
    required this.name,
    required this.baseUrl,
    this.username,
    this.apiVersion,
    this.serverVersion,
    this.lastUsedAt,
  });

  final int id;
  final String name;

  /// Normalised server URL without trailing slash and without `/api`.
  final String baseUrl;
  final String? username;
  final int? apiVersion;
  final String? serverVersion;
  final DateTime? lastUsedAt;

  bool get usesHttps => baseUrl.startsWith('https://');

  String get host => Uri.tryParse(baseUrl)?.host ?? baseUrl;
}

/// Result of probing a server during setup or the connection test.
class ServerInfo {
  const ServerInfo({
    required this.apiVersion,
    required this.negotiatedApiVersion,
    this.serverVersion,
    this.username,
    this.userId,
    this.isSuperuser = false,
  });

  /// Highest API version the server supports (from `X-Api-Version`).
  final int apiVersion;

  /// Version this client will use: `min(server, client)`.
  final int negotiatedApiVersion;
  final String? serverVersion;
  final String? username;
  final int? userId;
  final bool isSuperuser;
}

class ServerStatistics {
  const ServerStatistics({
    this.documentsTotal,
    this.documentsInbox,
    this.tagCount,
    this.correspondentCount,
    this.documentTypeCount,
    this.storagePathCount,
    this.characterCount,
  });

  factory ServerStatistics.fromJson(Map<String, Object?> json) => ServerStatistics(
    documentsTotal: asInt(json['documents_total']),
    documentsInbox: asInt(json['documents_inbox']),
    tagCount: asInt(json['tag_count']),
    correspondentCount: asInt(json['correspondent_count']),
    documentTypeCount: asInt(json['document_type_count']),
    storagePathCount: asInt(json['storage_path_count']),
    characterCount: asInt(json['character_count']),
  );

  final int? documentsTotal;
  final int? documentsInbox;
  final int? tagCount;
  final int? correspondentCount;
  final int? documentTypeCount;
  final int? storagePathCount;
  final int? characterCount;
}

enum TaskState { pending, started, success, failure, revoked, unknown }

/// A Paperless-ngx background task (e.g. consuming an uploaded file).
///
/// Supports both the classic task format (API ≤ 9: `status: "SUCCESS"`,
/// `related_document`) and the redesigned one (API ≥ 10: `status: "success"`,
/// `result_data.document_id`).
class PaperlessTask {
  const PaperlessTask({required this.taskId, required this.state, this.documentId, this.message, this.fileName});

  factory PaperlessTask.fromJson(Map<String, Object?> json) {
    final status = (asString(json['status']) ?? '').toLowerCase();
    final state = switch (status) {
      'pending' || 'queued' || 'received' => TaskState.pending,
      'started' || 'running' || 'retry' => TaskState.started,
      'success' => TaskState.success,
      'failure' || 'failed' || 'error' => TaskState.failure,
      'revoked' || 'cancelled' => TaskState.revoked,
      _ => TaskState.unknown,
    };
    final resultData = asMap(json['result_data']);
    final inputData = asMap(json['input_data']);
    String? message = asString(json['result']);
    if (message == null && resultData.isNotEmpty) {
      message = asString(resultData['error'] ?? resultData['message'] ?? resultData['reason']);
    }
    return PaperlessTask(
      taskId: asString(json['task_id']) ?? '',
      state: state,
      documentId:
          asInt(json['related_document']) ??
          asInt(resultData['document_id']) ??
          asIntList(json['related_document_ids']).firstOrNull,
      message: message,
      fileName: asString(json['task_file_name']) ?? asString(inputData['filename']),
    );
  }

  final String taskId;
  final TaskState state;
  final int? documentId;
  final String? message;
  final String? fileName;

  bool get isFinished => state == TaskState.success || state == TaskState.failure || state == TaskState.revoked;
}
