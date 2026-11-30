import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../core/constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';
import '../../core/utils/json.dart';
import '../../domain/models/custom_field.dart';
import '../../domain/models/document.dart';
import '../../domain/models/document_filter.dart';
import '../../domain/models/label.dart';
import '../../domain/models/server.dart';
import '../../domain/models/sync_models.dart';
import '../../domain/models/tls_config.dart';
import 'tls.dart';

/// Normalises user input such as `paperless.local:8000/` or
/// `https://docs.example.com/api` to `https://docs.example.com`.
String normalizeServerUrl(String input) {
  var url = input.trim();
  if (url.isEmpty) return url;
  if (!url.contains('://')) url = 'https://$url';
  while (url.endsWith('/')) {
    url = url.substring(0, url.length - 1);
  }
  if (url.toLowerCase().endsWith('/api')) url = url.substring(0, url.length - 4);
  return url;
}

/// Bulk edit operations of `POST /api/documents/bulk_edit/` that the app uses.
enum BulkMethod {
  setCorrespondent('set_correspondent'),
  setDocumentType('set_document_type'),
  setStoragePath('set_storage_path'),
  addTag('add_tag'),
  removeTag('remove_tag'),
  modifyTags('modify_tags'),
  modifyCustomFields('modify_custom_fields'),
  delete('delete'),
  reprocess('reprocess'),

  /// Page operations (Paperless-ngx ≥ 2.3). They create new file versions or
  /// new documents in the server's task queue.
  rotate('rotate'),
  deletePages('delete_pages'),
  merge('merge'),
  split('split');

  const BulkMethod(this.apiName);
  final String apiName;
}

/// Thin, typed wrapper around the Paperless-ngx REST API.
///
/// Every endpoint used here is part of the official API
/// (see `docs/api.md` for the full list and version notes).
class PaperlessApi {
  PaperlessApi({
    required this.baseUrl,
    required String token,
    this.apiVersion = AppConstants.maxApiVersion,
    Dio? dio,
    HttpClientAdapter? adapter,
    TlsConfig? tls,
  }) : _dio = dio ?? createDio(baseUrl, token: token, apiVersion: apiVersion, adapter: adapter, tls: tls);

  final String baseUrl;
  final int apiVersion;
  final Dio _dio;

  Dio get dio => _dio;

  static const _tag = 'API';

  /// [tls] configures client certificates, extra CAs and trusted
  /// self-signed certificates; [capture] records a server certificate that
  /// failed validation (used by the setup screen to offer trusting it).
  static Dio createDio(
    String baseUrl, {
    String? token,
    int? apiVersion,
    HttpClientAdapter? adapter,
    TlsConfig? tls,
    CertificateCapture? capture,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: '${normalizeServerUrl(baseUrl)}/api/',
        connectTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(minutes: 5),
        receiveTimeout: const Duration(seconds: 60),
        headers: {
          HttpHeaders.acceptHeader: apiVersion == null ? 'application/json' : 'application/json; version=$apiVersion',
          if (token != null) HttpHeaders.authorizationHeader: 'Token $token',
          HttpHeaders.userAgentHeader: 'ngxMobile',
        },
        followRedirects: true,
        maxRedirects: 3,
      ),
    );
    final effective = adapter ?? tlsAdapter(tls, capture: capture);
    if (effective != null) dio.httpClientAdapter = effective;
    dio.interceptors.add(
      InterceptorsWrapper(
        onResponse: (response, handler) {
          AppLogger.debug(
            _tag,
            '${response.requestOptions.method} ${response.requestOptions.path} → ${response.statusCode}',
          );
          handler.next(response);
        },
        onError: (error, handler) {
          // Only method, path and status are logged – never headers, query
          // values (search terms) or bodies.
          AppLogger.warning(
            _tag,
            '${error.requestOptions.method} ${error.requestOptions.path} failed '
            '(${error.type.name}, ${error.response?.statusCode})',
          );
          handler.next(error);
        },
      ),
    );
    return dio;
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Authentication & server
  // ---------------------------------------------------------------------------

  /// Exchanges username and password for the user's API token
  /// (`POST /api/token/`). The password is not stored.
  static Future<String> obtainToken(
    String baseUrl, {
    required String username,
    required String password,
    HttpClientAdapter? adapter,
    TlsConfig? tls,
    CertificateCapture? capture,
  }) async {
    final dio = createDio(baseUrl, adapter: adapter, tls: tls, capture: capture);
    try {
      final response = await dio.post<Object?>(
        'token/',
        data: {'username': username, 'password': password},
        options: Options(contentType: Headers.jsonContentType),
      );
      final token = asString(asMap(response.data)['token']);
      if (token == null || token.isEmpty) {
        throw const AppException(AppErrorKind.server, message: 'No token in response');
      }
      return token;
    } on DioException catch (e) {
      final ex = AppException.from(e);
      // Wrong credentials are reported as 400 by Paperless-ngx.
      if (ex.kind == AppErrorKind.validation) {
        throw AppException(AppErrorKind.unauthorized, message: ex.message, statusCode: 400);
      }
      throw ex;
    } finally {
      dio.close();
    }
  }

  /// Verifies URL and token and determines the API version.
  ///
  /// Uses `GET /api/ui_settings/` which every authenticated user may read and
  /// which returns the current user. The response headers `X-Api-Version` and
  /// `X-Version` contain the server's maximum API version and release.
  static Future<ServerInfo> probe(
    String baseUrl, {
    required String token,
    HttpClientAdapter? adapter,
    TlsConfig? tls,
    CertificateCapture? capture,
  }) async {
    final dio = createDio(baseUrl, token: token, adapter: adapter, tls: tls, capture: capture);
    try {
      Response<Object?> response;
      Map<String, Object?> user;
      try {
        response = await dio.get<Object?>('ui_settings/');
        user = asMap(asMap(response.data)['user']);
      } on DioException catch (e) {
        // Users without any permission (typical for freshly created SSO users)
        // may not read the UI settings. The token is valid (otherwise 401), and
        // the profile endpoint is readable by every signed-in user.
        if (e.response?.statusCode != 403) rethrow;
        response = await dio.get<Object?>('profile/');
        final profile = asMap(response.data);
        user = {'username': asString(profile['email']) ?? asString(profile['first_name'])};
      }
      if (response.data is! Map) {
        throw const AppException(
          AppErrorKind.unsupportedServer,
          message: 'Unexpected response – is this a Paperless-ngx server?',
        );
      }
      final serverApi = int.tryParse(response.headers.value('x-api-version') ?? '');
      if (serverApi == null) {
        throw const AppException(
          AppErrorKind.unsupportedServer,
          message: 'Missing X-Api-Version header – is this a Paperless-ngx server?',
        );
      }
      if (serverApi < AppConstants.minApiVersion) {
        throw AppException(
          AppErrorKind.unsupportedServer,
          message: 'API version $serverApi is too old (minimum ${AppConstants.minApiVersion}).',
        );
      }
      return ServerInfo(
        apiVersion: serverApi,
        negotiatedApiVersion: serverApi < AppConstants.maxApiVersion ? serverApi : AppConstants.maxApiVersion,
        serverVersion: response.headers.value('x-version'),
        username: asString(user['username']),
        userId: asInt(user['id']),
        isSuperuser: asBool(user['is_superuser']),
      );
    } catch (e) {
      throw AppException.from(e);
    } finally {
      dio.close();
    }
  }

  Future<ServerStatistics> getStatistics() => _guard(() async {
    final r = await _dio.get<Object?>('statistics/');
    return ServerStatistics.fromJson(asMap(r.data));
  });

  // ---------------------------------------------------------------------------
  // Documents
  // ---------------------------------------------------------------------------

  Future<Paginated<PaperlessDocument>> getDocuments({
    DocumentFilter filter = const DocumentFilter(),
    Map<String, String> extraParams = const {},
    int page = 1,
    int pageSize = 25,
    CancelToken? cancelToken,
  }) => _guard(() async {
    final r = await _dio.get<Object?>(
      'documents/',
      queryParameters: {
        ...filter.toQueryParameters(),
        ...extraParams,
        'page': page,
        'page_size': pageSize,
        // Lists only need a snippet of the OCR text; keeps responses small.
        'truncate_content': 'true',
      },
      cancelToken: cancelToken,
    );
    return _parsePage(r.data, PaperlessDocument.fromJson);
  });

  /// Full listing without content truncation – used for the offline mirror.
  Future<Paginated<PaperlessDocument>> getDocumentsRaw(Map<String, Object> params, {CancelToken? cancelToken}) =>
      _guard(() async {
        final r = await _dio.get<Object?>('documents/', queryParameters: params, cancelToken: cancelToken);
        return _parsePage(r.data, PaperlessDocument.fromJson);
      });

  /// Returns all document ids visible to the user (for deletion detection).
  Future<Set<int>> getAllDocumentIds() => _guard(() async {
    final ids = <int>{};
    var page = 1;
    while (true) {
      final r = await _dio.get<Object?>(
        'documents/',
        queryParameters: {'fields': 'id', 'page_size': 1000, 'page': page},
      );
      final data = asMap(r.data);
      final results = data['results'];
      if (results is List) {
        ids.addAll(results.map((e) => asInt(asMap(e)['id'])).whereType<int>());
      }
      if (data['next'] == null) break;
      page++;
    }
    return ids;
  });

  Future<PaperlessDocument> getDocument(int id) => _guard(() async {
    final r = await _dio.get<Object?>('documents/$id/');
    return PaperlessDocument.fromJson(asMap(r.data));
  });

  Future<PaperlessDocument> updateDocument(int id, Map<String, Object?> fields) => _guard(() async {
    final r = await _dio.patch<Object?>(
      'documents/$id/',
      data: fields,
      options: Options(contentType: Headers.jsonContentType),
    );
    return PaperlessDocument.fromJson(asMap(r.data));
  });

  /// Moves the document to the trash (Paperless-ngx ≥ 2.10) or deletes it.
  Future<void> deleteDocument(int id) => _guard(() async {
    await _dio.delete<Object?>('documents/$id/');
  });

  /// Returns the id of the server task processing the edit. Paperless-ngx
  /// 3.x applies bulk edits asynchronously (`{"result": "OK", "task_id": …}`);
  /// older versions apply them synchronously and return no task id.
  Future<String?> bulkEdit(List<int> documentIds, BulkMethod method, [Map<String, Object?> parameters = const {}]) =>
      _guard(() async {
        final r = await _dio.post<Object?>(
          'documents/bulk_edit/',
          data: {'documents': documentIds, 'method': method.apiName, 'parameters': parameters},
          options: Options(contentType: Headers.jsonContentType),
        );
        return asString(asMap(r.data)['task_id']);
      });

  /// Polls a task until it finished or [timeout] elapsed (then returns the
  /// last known state, or null if the task is unknown).
  Future<PaperlessTask?> waitForTask(
    String taskId, {
    Duration timeout = const Duration(seconds: 30),
    Duration interval = const Duration(milliseconds: 700),
  }) async {
    final deadline = DateTime.now().add(timeout);
    PaperlessTask? task;
    while (DateTime.now().isBefore(deadline)) {
      task = await getTask(taskId);
      if (task != null && task.isFinished) return task;
      await Future<void>.delayed(interval);
    }
    return task;
  }

  Future<DocumentMetadata> getMetadata(int id) => _guard(() async {
    final r = await _dio.get<Object?>('documents/$id/metadata/');
    return DocumentMetadata.fromJson(asMap(r.data));
  });

  Future<DocumentSuggestions> getSuggestions(int id) => _guard(() async {
    final r = await _dio.get<Object?>('documents/$id/suggestions/');
    return DocumentSuggestions.fromJson(asMap(r.data));
  });

  Future<List<DocumentNote>> getNotes(int id) => _guard(() async {
    final r = await _dio.get<Object?>('documents/$id/notes/');
    return _parseList(r.data, DocumentNote.fromJson);
  });

  Future<List<DocumentNote>> addNote(int id, String note) => _guard(() async {
    final r = await _dio.post<Object?>(
      'documents/$id/notes/',
      data: {'note': note},
      options: Options(contentType: Headers.jsonContentType),
    );
    return _parseList(r.data, DocumentNote.fromJson);
  });

  Future<void> deleteNote(int documentId, int noteId) => _guard(() async {
    await _dio.delete<Object?>('documents/$documentId/notes/', queryParameters: {'id': noteId});
  });

  /// Audit log of a document. Requires the audit log to be enabled on the
  /// server (default) – otherwise the endpoint returns 404/403.
  Future<List<DocumentHistoryEntry>> getHistory(int id) => _guard(() async {
    final r = await _dio.get<Object?>('documents/$id/history/', queryParameters: {'page_size': 100});
    return _parseList(r.data, DocumentHistoryEntry.fromJson);
  });

  Future<Uint8List> getThumbnail(int id, {CancelToken? cancelToken}) => _guard(() async {
    final r = await _dio.get<List<int>>(
      'documents/$id/thumb/',
      options: Options(responseType: ResponseType.bytes),
      cancelToken: cancelToken,
    );
    return Uint8List.fromList(r.data ?? const []);
  });

  /// Downloads the archived PDF (default) or the original file to [savePath].
  Future<void> downloadDocument(
    int id,
    String savePath, {
    bool original = false,
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) => _guard(() async {
    final tmp = '$savePath.part';
    await _dio.download(
      'documents/$id/download/',
      tmp,
      queryParameters: {if (original) 'original': 'true'},
      onReceiveProgress: onProgress,
      cancelToken: cancelToken,
      options: Options(receiveTimeout: const Duration(minutes: 10)),
    );
    await File(tmp).rename(savePath);
  });

  /// `POST /api/documents/post_document/`. Returns the consumption task id.
  Future<String> uploadDocument(
    String filePath, {
    required String fileName,
    UploadMetadata metadata = const UploadMetadata(),
    void Function(int sent, int total)? onProgress,
    CancelToken? cancelToken,
  }) => _guard(() async {
    final form = FormData();
    form.files.add(MapEntry('document', await MultipartFile.fromFile(filePath, filename: fileName)));
    void add(String key, Object? value) {
      if (value != null) form.fields.add(MapEntry(key, '$value'));
    }

    add('title', metadata.title?.trim().isEmpty ?? true ? null : metadata.title!.trim());
    add('created', metadata.created == null ? null : formatApiDate(metadata.created!));
    add('correspondent', metadata.correspondentId);
    add('document_type', metadata.documentTypeId);
    add('storage_path', metadata.storagePathId);
    add('archive_serial_number', metadata.archiveSerialNumber);
    for (final tag in metadata.tagIds) {
      add('tags', tag);
    }
    final r = await _dio.post<Object?>(
      'documents/post_document/',
      data: form,
      onSendProgress: onProgress,
      cancelToken: cancelToken,
    );
    final data = r.data;
    final taskId = data is String ? data : asString(asMap(data)['task_id']);
    if (taskId == null || taskId.isEmpty) {
      throw const AppException(AppErrorKind.server, message: 'Upload returned no task id');
    }
    return taskId.replaceAll('"', '');
  });

  Future<PaperlessTask?> getTask(String taskId) => _guard(() async {
    final r = await _dio.get<Object?>('tasks/', queryParameters: {'task_id': taskId});
    final tasks = _parseList(r.data, PaperlessTask.fromJson);
    return tasks.firstOrNull;
  });

  Future<List<String>> autocomplete(String term, {int limit = 8}) => _guard(() async {
    final r = await _dio.get<Object?>('search/autocomplete/', queryParameters: {'term': term, 'limit': limit});
    final data = r.data;
    return data is List ? data.map((e) => '$e').toList() : const <String>[];
  });

  /// Creates a public share link (`POST /api/share_links/`) and returns its
  /// absolute URL.
  Future<String> createShareLink(int documentId, {DateTime? expiration, bool original = false}) => _guard(() async {
    final r = await _dio.post<Object?>(
      'share_links/',
      data: {
        'document': documentId,
        'file_version': original ? 'original' : 'archive',
        if (expiration != null) 'expiration': expiration.toUtc().toIso8601String(),
      },
      options: Options(contentType: Headers.jsonContentType),
    );
    final slug = asString(asMap(r.data)['slug']);
    if (slug == null) throw const AppException(AppErrorKind.server, message: 'No slug');
    return '$baseUrl/share/$slug';
  });

  // ---------------------------------------------------------------------------
  // Trash (Paperless-ngx ≥ 2.10)
  // ---------------------------------------------------------------------------

  Future<List<PaperlessDocument>> getTrash() => _guard(() async {
    final r = await _dio.get<Object?>('trash/', queryParameters: {'page_size': 250});
    return _parseList(r.data, PaperlessDocument.fromJson);
  });

  Future<void> restoreFromTrash(List<int> ids) => _trashAction('restore', ids);

  Future<void> emptyTrash(List<int> ids) => _trashAction('empty', ids);

  Future<void> _trashAction(String action, List<int> ids) => _guard(() async {
    await _dio.post<Object?>(
      'trash/',
      data: {'action': action, 'documents': ids},
      options: Options(contentType: Headers.jsonContentType),
    );
  });

  // ---------------------------------------------------------------------------
  // Custom fields
  // ---------------------------------------------------------------------------

  Future<List<CustomField>> getCustomFields() => _guard(() async {
    final fields = <CustomField>[];
    var page = 1;
    while (true) {
      final r = await _dio.get<Object?>('custom_fields/', queryParameters: {'page_size': 1000, 'page': page});
      final map = asMap(r.data);
      fields.addAll(_parseList(r.data, CustomField.fromJson));
      if (r.data is List || map['next'] == null) break;
      page++;
    }
    return fields;
  });

  // ---------------------------------------------------------------------------
  // Labels
  // ---------------------------------------------------------------------------

  Future<List<Label>> getLabels(LabelKind kind) => _guard(() async {
    final labels = <Label>[];
    var page = 1;
    while (true) {
      final r = await _dio.get<Object?>('${kind.endpoint}/', queryParameters: {'page_size': 1000, 'page': page});
      final data = r.data;
      if (data is List) {
        labels.addAll(data.map((e) => Label.fromJson(kind, asMap(e))));
        break;
      }
      final map = asMap(data);
      final results = map['results'];
      if (results is List) labels.addAll(results.map((e) => Label.fromJson(kind, asMap(e))));
      if (map['next'] == null) break;
      page++;
    }
    return labels;
  });

  Future<Label> createLabel(LabelKind kind, Map<String, Object?> fields) => _guard(() async {
    final r = await _dio.post<Object?>(
      '${kind.endpoint}/',
      data: {'matching_algorithm': 6, ...fields},
      options: Options(contentType: Headers.jsonContentType),
    );
    return Label.fromJson(kind, asMap(r.data));
  });

  Future<Label> updateLabel(LabelKind kind, int id, Map<String, Object?> fields) => _guard(() async {
    final r = await _dio.patch<Object?>(
      '${kind.endpoint}/$id/',
      data: fields,
      options: Options(contentType: Headers.jsonContentType),
    );
    return Label.fromJson(kind, asMap(r.data));
  });

  Future<void> deleteLabel(LabelKind kind, int id) => _guard(() async {
    await _dio.delete<Object?>('${kind.endpoint}/$id/');
  });

  void close() => _dio.close(force: true);

  // ---------------------------------------------------------------------------

  static Paginated<T> _parsePage<T>(Object? data, T Function(Map<String, Object?>) parse) {
    final map = asMap(data);
    final results = map['results'];
    final items = results is List ? results.map((e) => parse(asMap(e))).toList() : <T>[];
    return Paginated(count: asInt(map['count']) ?? items.length, results: items, hasNext: map['next'] != null);
  }

  static List<T> _parseList<T>(Object? data, T Function(Map<String, Object?>) parse) {
    final Object? list = data is Map ? asMap(data)['results'] : data;
    if (list is! List) return <T>[];
    return list.map((e) => parse(asMap(e))).toList();
  }
}

/// Encodes a JSON value for storage.
String encodeJson(Object? value) => jsonEncode(value);
