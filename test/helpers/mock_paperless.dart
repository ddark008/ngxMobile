import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// In-memory implementation of the subset of the Paperless-ngx REST API used
/// by ngxMobile. Behaviour (field names, pagination, task formats, version
/// headers) mirrors Paperless-ngx 3.5 / API v10 and can emulate API v9.
///
/// Usable through [MockPaperlessServer] (real HTTP, for API tests) or
/// [MockPaperlessAdapter] (in-process Dio adapter, for widget tests).
class MockPaperless {
  MockPaperless({this.apiVersion = 10, this.serverVersion = '3.5.1', this.token = 'test-token'});

  final int apiVersion;
  final String serverVersion;
  final String token;
  String username = 'admin';
  String password = 'secret';

  /// HTML served at /accounts/login/ (unauthenticated), like Paperless-ngx.
  String loginPageHtml = '<html><form method="POST" action="/accounts/login/"><input name="password"></form></html>';

  /// A user without any permission (e.g. a fresh SSO user): UI settings are
  /// forbidden, the profile stays readable.
  bool restrictedUser = false;

  /// When true every request fails like an unreachable server.
  bool offline = false;

  /// Requests seen (method + path + query) for assertions.
  final List<MockRequest> requests = [];

  final Map<int, Map<String, Object?>> documents = {};
  final Map<String, Map<int, Map<String, Object?>>> labels = {
    'tags': {},
    'correspondents': {},
    'document_types': {},
    'storage_paths': {},
  };
  final Map<int, Map<String, Object?>> customFields = {};
  final Map<int, List<Map<String, Object?>>> notes = {};
  final Map<String, Map<String, Object?>> tasks = {};
  final List<int> trash = [];

  /// Like the real server, rotate / delete pages write the new file version
  /// in a follow-up task: the change becomes visible after this many reads
  /// of the document.
  int pageVersionDelayReads = 0;
  final Map<int, (int, void Function())> _pendingVersions = {};

  /// Bulk edit tasks fail (page operations on a broken PDF, …).
  bool failBulkTasks = false;

  /// Status of tasks created by uploads: `success` (default) or `failure`.
  String uploadOutcome = 'success';

  int _nextId = 1;
  int _clock = 0;

  /// Deterministic timestamps that always increase.
  String _now() {
    _clock++;
    return DateTime.utc(2026, 11, 1, 12).add(Duration(minutes: _clock)).toIso8601String();
  }

  int addLabel(String kind, String name, {String? color, bool inbox = false}) {
    final id = _nextId++;
    labels[kind]![id] = {
      'id': id,
      'name': name,
      'slug': name.toLowerCase(),
      if (kind == 'tags') ...{'color': color ?? '#a6cee3', 'text_color': '#000000', 'is_inbox_tag': inbox},
      if (kind == 'storage_paths') 'path': '{{ title }}',
      'document_count': 0,
      'user_can_change': true,
      'matching_algorithm': 6,
    };
    return id;
  }

  int addCustomField(String name, String type, {Map<String, Object?>? extra}) {
    final id = _nextId++;
    customFields[id] = {'id': id, 'name': name, 'data_type': type, 'extra_data': extra, 'document_count': 0};
    return id;
  }

  int addDocument({
    required String title,
    String content = '',
    String created = '2026-01-15',
    int? correspondent,
    int? documentType,
    int? storagePath,
    List<int> tags = const [],
    int? asn,
    int pageCount = 1,
    Map<int, Object?> customFieldValues = const {},
  }) {
    final id = _nextId++;
    final now = _now();
    documents[id] = {
      'id': id,
      'title': title,
      'content': content,
      'created': apiVersion >= 9 ? created : '${created}T00:00:00Z',
      'created_date': created,
      'added': now,
      'modified': now,
      'correspondent': correspondent,
      'document_type': documentType,
      'storage_path': storagePath,
      'tags': [...tags],
      'archive_serial_number': asn,
      'original_file_name': '$title.pdf',
      'archived_file_name': '$title.pdf',
      'mime_type': 'application/pdf',
      'page_count': pageCount,
      'custom_fields': [
        for (final e in customFieldValues.entries) {'field': e.key, 'value': e.value},
      ],
      'owner': 1,
      'user_can_change': true,
      'notes': <Object>[],
    };
    return id;
  }

  /// Simulates a change made by another client on the server.
  void serverEdit(int id, Map<String, Object?> fields) {
    documents[id]!.addAll(fields);
    documents[id]!['modified'] = _now();
  }

  Map<String, Object?> _docJson(Map<String, Object?> doc, {bool truncate = false, Set<String>? fields}) {
    final json = Map<String, Object?>.from(doc);
    json['notes'] = notes[doc['id']] ?? const <Object>[];
    if (truncate && (json['content'] as String? ?? '').length > 300) {
      json['content'] = (json['content'] as String).substring(0, 300);
    }
    if (fields != null) json.removeWhere((k, _) => !fields.contains(k));
    return json;
  }

  MockResponse handle(MockRequest request) {
    requests.add(request);
    final path = request.path.replaceFirst(RegExp(r'^/api'), '');
    final headers = {'x-api-version': '$apiVersion', 'x-version': serverVersion};

    if (request.path == '/accounts/login/') {
      return MockResponse(200, Uint8List.fromList(utf8.encode(loginPageHtml)), {'content-type': 'text/html'});
    }
    if (path == '/token/' && request.method == 'POST') {
      final body = request.jsonBody;
      if (body['username'] == username && body['password'] == password) {
        return MockResponse.json({'token': token}, headers: headers);
      }
      return MockResponse.json(
        {
          'non_field_errors': ['Unable to log in with provided credentials.'],
        },
        status: 400,
        headers: headers,
      );
    }
    if (request.headers['authorization'] != 'Token $token') {
      return MockResponse.json({'detail': 'Invalid token.'}, status: 401, headers: headers);
    }
    final accept = request.headers['accept'] ?? '';
    final requested = int.tryParse(RegExp(r'version=(\d+)').firstMatch(accept)?.group(1) ?? '');
    if (requested != null && requested > apiVersion) {
      return MockResponse.json({'detail': 'Invalid version in "Accept" header.'}, status: 406, headers: headers);
    }

    MockResponse ok(Object? data, [int status = 200]) => MockResponse.json(data, status: status, headers: headers);
    final segments = path.split('/').where((s) => s.isNotEmpty).toList();

    switch (segments) {
      case ['ui_settings'] when restrictedUser:
        return ok({'detail': 'You do not have permission to perform this action.'}, 403);
      case ['profile']:
        return ok({'email': 'anna@example.com', 'first_name': '', 'auth_token': token, 'social_accounts': <Object>[]});
      case ['ui_settings']:
        return ok({
          'user': {'id': 1, 'username': username, 'is_superuser': true},
          'settings': <String, Object?>{},
        });
      case ['statistics']:
        final inbox = labels['tags']!.values.where((t) => t['is_inbox_tag'] == true).map((t) => t['id']).toSet();
        return ok({
          'documents_total': documents.length,
          'documents_inbox': documents.values.where((d) => (d['tags']! as List).any(inbox.contains)).length,
          'tag_count': labels['tags']!.length,
        });
      case ['documents'] when request.method == 'GET':
        return ok(_listDocuments(request.query));
      case ['custom_fields'] when request.method == 'GET':
        return ok({'count': customFields.length, 'next': null, 'results': customFields.values.toList()});
      case ['documents', 'bulk_edit'] when request.method == 'POST':
        _bulkEdit(request.jsonBody);
        if (apiVersion < 10) return ok({'result': 'OK'});
        final taskId = 'bulk-${_nextId++}';
        tasks[taskId] = failBulkTasks
            ? {
                'task_id': taskId,
                'status': 'failure',
                'result_data': {'error': 'Error editing PDF'},
              }
            : {'task_id': taskId, 'status': 'success', 'result_data': <String, Object?>{}};
        return ok({'result': 'OK', 'task_id': taskId});
      case ['documents', 'post_document'] when request.method == 'POST':
        final taskId = 'task-${_nextId++}';
        final title = request.formFields['title'] ?? request.uploadFileName ?? 'Upload';
        final docId = uploadOutcome == 'success'
            ? addDocument(title: title, tags: (request.formFieldList['tags'] ?? const []).map(int.parse).toList())
            : null;
        tasks[taskId] = {
          'task_id': taskId,
          'status': apiVersion >= 10 ? uploadOutcome : uploadOutcome.toUpperCase(),
          if (apiVersion >= 10) 'result_data': docId != null ? {'document_id': docId} : {'error': 'Duplicate'},
          if (apiVersion < 10) 'related_document': docId,
          if (apiVersion < 10) 'result': docId != null ? 'Success' : 'Duplicate',
        };
        return ok(taskId);
      case ['documents', final id] when request.method == 'GET':
        final pending = _pendingVersions[int.parse(id)];
        if (pending != null) {
          if (pending.$1 <= 0) {
            _pendingVersions.remove(int.parse(id));
            pending.$2();
          } else {
            _pendingVersions[int.parse(id)] = (pending.$1 - 1, pending.$2);
          }
        }
        final doc = documents[int.parse(id)];
        return doc == null ? ok({'detail': 'Not found.'}, 404) : ok(_docJson(doc));
      case ['documents', final id] when request.method == 'PATCH':
        final doc = documents[int.parse(id)];
        if (doc == null) return ok({'detail': 'Not found.'}, 404);
        final body = request.jsonBody;
        if (body.containsKey('title') && (body['title'] as String? ?? '').isEmpty) {
          return ok({
            'title': ['This field may not be blank.'],
          }, 400);
        }
        doc.addAll(body);
        if (body.containsKey('created')) doc['created_date'] = body['created'];
        doc['modified'] = _now();
        return ok(_docJson(doc));
      case ['documents', final id] when request.method == 'DELETE':
        final removed = documents.remove(int.parse(id));
        if (removed == null) return ok({'detail': 'Not found.'}, 404);
        trash.add(int.parse(id));
        return MockResponse(204, Uint8List(0), headers);
      case ['documents', final id, 'thumb']:
        return documents.containsKey(int.parse(id))
            ? MockResponse(200, Uint8List.fromList(_tinyWebp), {...headers, 'content-type': 'image/webp'})
            : ok({'detail': 'Not found.'}, 404);
      case ['documents', final id, 'download']:
        return documents.containsKey(int.parse(id))
            ? MockResponse(200, Uint8List.fromList(utf8.encode(_minimalPdf)), {
                ...headers,
                'content-type': 'application/pdf',
              })
            : ok({'detail': 'Not found.'}, 404);
      case ['documents', final id, 'metadata']:
        return ok({
          'original_checksum': 'abc123',
          'original_size': 1234,
          'original_mime_type': 'application/pdf',
          'has_archive_version': true,
          'archive_size': 2345,
          'lang': 'de',
          'id': int.parse(id),
        });
      case ['documents', _, 'suggestions']:
        return ok({
          'correspondents': <int>[],
          'tags': <int>[],
          'document_types': <int>[],
          'storage_paths': <int>[],
          'dates': ['2026-03-11'],
        });
      case ['documents', final id, 'history']:
        return ok([
          {
            'id': 1,
            'timestamp': documents[int.parse(id)]?['modified'],
            'action': 'update',
            'changes': {
              'title': ['Old', 'New'],
            },
            'actor': {'id': 1, 'username': username},
          },
        ]);
      case ['documents', final id, 'notes']:
        final docId = int.parse(id);
        final list = notes.putIfAbsent(docId, () => []);
        if (request.method == 'POST') {
          list.add({
            'id': _nextId++,
            'note': request.jsonBody['note'],
            'created': _now(),
            'user': {'id': 1, 'username': username},
          });
        } else if (request.method == 'DELETE') {
          list.removeWhere((n) => '${n['id']}' == request.query['id']);
        }
        return ok(list);
      case ['tasks']:
        final task = tasks[request.query['task_id']];
        final results = task == null ? <Object>[] : [task];
        return ok(apiVersion >= 10 ? {'count': results.length, 'next': null, 'results': results} : results);
      case ['search', 'autocomplete']:
        final term = (request.query['term'] ?? '').toLowerCase();
        final words = documents.values
            .expand((d) => '${d['title']} ${d['content']}'.toLowerCase().split(RegExp(r'\W+')))
            .where((w) => w.startsWith(term) && w.isNotEmpty)
            .toSet()
            .take(10)
            .toList();
        return ok(words);
      case ['trash'] when request.method == 'GET':
        return ok({
          'count': trash.length,
          'next': null,
          'results': [
            for (final id in trash) {'id': id, 'title': 'Deleted $id'},
          ],
        });
      case [final kind] when labels.containsKey(kind) && request.method == 'GET':
        final all = labels[kind]!.values.toList();
        return ok({'count': all.length, 'next': null, 'results': all});
      case [final kind] when labels.containsKey(kind) && request.method == 'POST':
        final body = request.jsonBody;
        final id = addLabel(
          kind,
          body['name']! as String,
          color: body['color'] as String?,
          inbox: body['is_inbox_tag'] == true,
        );
        return ok(labels[kind]![id], 201);
      case [final kind, final id] when labels.containsKey(kind) && request.method == 'PATCH':
        final label = labels[kind]![int.parse(id)];
        if (label == null) return ok({'detail': 'Not found.'}, 404);
        label.addAll(request.jsonBody);
        return ok(label);
      case [final kind, final id] when labels.containsKey(kind) && request.method == 'DELETE':
        labels[kind]!.remove(int.parse(id));
        for (final d in documents.values) {
          if (kind == 'tags') (d['tags']! as List).remove(int.parse(id));
        }
        return MockResponse(204, Uint8List(0), headers);
    }
    return ok({'detail': 'Not found.'}, 404);
  }

  Map<String, Object?> _listDocuments(Map<String, String> q) {
    Iterable<Map<String, Object?>> docs = documents.values;
    List<int> ids(String key) => q[key]!.split(',').where((s) => s.isNotEmpty).map(int.parse).toList();
    if (q['id__in'] != null) docs = docs.where((d) => ids('id__in').contains(d['id']));
    if (q['title_content'] != null) {
      final t = q['title_content']!.toLowerCase();
      docs = docs.where((d) => '${d['title']} ${d['content']}'.toLowerCase().contains(t));
    }
    if (q['title__icontains'] != null) {
      docs = docs.where((d) => '${d['title']}'.toLowerCase().contains(q['title__icontains']!.toLowerCase()));
    }
    if (q['query'] != null) {
      final terms = q['query']!.toLowerCase().split(' ');
      docs = docs.where((d) => terms.every((t) => '${d['title']} ${d['content']}'.toLowerCase().contains(t)));
    }
    if (q['tags__id__all'] != null) docs = docs.where((d) => ids('tags__id__all').every((d['tags']! as List).contains));
    if (q['tags__id__none'] != null) {
      docs = docs.where((d) => !ids('tags__id__none').any((d['tags']! as List).contains));
    }
    if (q['correspondent__id__in'] != null) {
      docs = docs.where((d) => ids('correspondent__id__in').contains(d['correspondent']));
    }
    if (q['document_type__id__in'] != null) {
      docs = docs.where((d) => ids('document_type__id__in').contains(d['document_type']));
    }
    if (q['is_in_inbox'] == 'true') {
      final inbox = labels['tags']!.values
          .where((t) => t['is_in_inbox_tag'] == true || t['is_inbox_tag'] == true)
          .map((t) => t['id'])
          .toSet();
      docs = docs.where((d) => (d['tags']! as List).any(inbox.contains));
    }
    if (q['custom_field_query'] != null) {
      final query = jsonDecode(q['custom_field_query']!) as List;
      final terms = query.first == 'AND' ? (query[1] as List).cast<List<Object?>>() : [query.cast<Object?>()];
      docs = docs.where((d) => terms.every((t) => _matchesCustomField(d, t)));
    }
    if (q['modified__gt'] != null) {
      final since = DateTime.parse(q['modified__gt']!);
      docs = docs.where((d) => DateTime.parse(d['modified']! as String).isAfter(since));
    }
    if (q['added__gt'] != null) {
      final since = DateTime.parse(q['added__gt']!);
      docs = docs.where((d) => DateTime.parse(d['added']! as String).isAfter(since));
    }
    final list = docs.toList();
    final ordering = q['ordering'] ?? '-created';
    final desc = ordering.startsWith('-');
    final field = ordering.replaceFirst('-', '');
    int compare(Map<String, Object?> a, Map<String, Object?> b) {
      final key = field == 'created' ? 'created_date' : field;
      final av = '${a[key] ?? ''}';
      final bv = '${b[key] ?? ''}';
      final c = av.compareTo(bv);
      return c != 0 ? c : (a['id']! as int).compareTo(b['id']! as int);
    }

    list.sort((a, b) => desc ? compare(b, a) : compare(a, b));
    final pageSize = int.tryParse(q['page_size'] ?? '') ?? 25;
    final page = int.tryParse(q['page'] ?? '') ?? 1;
    final start = (page - 1) * pageSize;
    final slice = list.skip(start).take(pageSize).toList();
    final fields = q['fields']?.split(',').toSet();
    return {
      'count': list.length,
      'next': start + pageSize < list.length ? 'http://mock/api/documents/?page=${page + 1}' : null,
      'previous': null,
      'results': [
        for (final d in slice)
          {
            ..._docJson(d, truncate: q['truncate_content'] == 'true', fields: fields),
            if (q['query'] != null)
              '__search_hit__': {'score': 1.0, 'highlights': 'found <b>${q['query']}</b> here', 'rank': 0},
          },
      ],
    };
  }

  bool _matchesCustomField(Map<String, Object?> doc, List<Object?> term) {
    final [field, op, expected] = term;
    final instance = (doc['custom_fields']! as List)
        .cast<Map<String, Object?>>()
        .where((f) => f['field'] == field)
        .firstOrNull;
    if (instance == null) return false;
    final value = instance['value'];
    num? number(Object? v) => v is num ? v : num.tryParse('$v'.replaceAll(RegExp('^[A-Z]{3}'), ''));
    int cmp() =>
        value is String && expected is String ? value.compareTo(expected) : number(value)!.compareTo(number(expected)!);
    return switch (op) {
      'exists' => true,
      'icontains' => '$value'.toLowerCase().contains('$expected'.toLowerCase()),
      'exact' => value == expected,
      'in' => (expected! as List).contains(value),
      'gte' => value != null && cmp() >= 0,
      'lte' => value != null && cmp() <= 0,
      _ => throw UnsupportedError('custom field op $op'),
    };
  }

  /// Every page operation received: (method, document ids, parameters).
  final List<(String, List<int>, Map<String, Object?>)> pageOperations = [];

  Object? _bulkEdit(Map<String, Object?> body) {
    final ids = (body['documents']! as List).cast<int>();
    final params = (body['parameters'] as Map?)?.cast<String, Object?>() ?? const {};
    final method = body['method']! as String;
    if (const {'rotate', 'delete_pages', 'merge', 'split'}.contains(method)) {
      pageOperations.add((method, ids, params));
    }
    if (method == 'merge') {
      final sources = ids.map((id) => documents[id]!).toList();
      final meta = documents[params['metadata_document_id'] ?? ids.first]!;
      final merged = addDocument(
        title: '${meta['title']} (merged)',
        tags: (meta['tags']! as List).cast<int>(),
        pageCount: sources.fold(0, (sum, d) => sum + (d['page_count']! as int)),
      );
      if (params['delete_originals'] == true) ids.forEach(documents.remove);
      return {'result': 'OK', 'created': merged};
    }
    if (method == 'split') {
      final doc = documents[ids.single]!;
      final parts = '${params['pages']}'.split(',');
      for (final (i, range) in parts.indexed) {
        final bounds = range.split('-').map(int.parse).toList();
        addDocument(title: '${doc['title']} (split ${i + 1})', pageCount: bounds.last - bounds.first + 1);
      }
      if (params['delete_originals'] == true) documents.remove(ids.single);
      return {'result': 'OK'};
    }
    for (final id in ids) {
      final d = documents[id];
      if (d == null) continue;
      final tags = (d['tags']! as List).cast<int>();
      switch (body['method']) {
        case 'set_correspondent':
          d['correspondent'] = params['correspondent'];
        case 'set_document_type':
          d['document_type'] = params['document_type'];
        case 'set_storage_path':
          d['storage_path'] = params['storage_path'];
        case 'add_tag':
          if (!tags.contains(params['tag'])) tags.add(params['tag']! as int);
        case 'remove_tag':
          tags.remove(params['tag']);
        case 'modify_tags':
          for (final t in (params['add_tags']! as List).cast<int>()) {
            if (!tags.contains(t)) tags.add(t);
          }
          tags.removeWhere((params['remove_tags']! as List).contains);
        case 'modify_custom_fields':
          final values = (d['custom_fields']! as List).cast<Map<String, Object?>>();
          final add = (params['add_custom_fields'] as Map?)?.cast<String, Object?>() ?? const {};
          for (final e in add.entries) {
            values
              ..removeWhere((v) => '${v['field']}' == e.key)
              ..add({'field': int.parse(e.key), 'value': e.value});
          }
          values.removeWhere((v) => ((params['remove_custom_fields'] as List?) ?? const []).contains(v['field']));
        case 'rotate' || 'delete_pages':
          void apply() {
            if (method == 'rotate') {
              d['rotation'] = (((d['rotation'] as int?) ?? 0) + (params['degrees']! as int)) % 360;
            } else {
              d['page_count'] = (d['page_count']! as int) - (params['pages']! as List).length;
            }
            d['modified'] = _now();
          }
          if (pageVersionDelayReads > 0) {
            _pendingVersions[id] = (pageVersionDelayReads, apply);
            continue;
          }
          apply();
        case 'delete':
          documents.remove(id);
          continue;
      }
      d['modified'] = _now();
    }
    return {'result': 'OK'};
  }

  static const _tinyWebp = [
    0x52, 0x49, 0x46, 0x46, 0x1a, 0x00, 0x00, 0x00, 0x57, 0x45, 0x42, 0x50, 0x56, 0x50, 0x38, 0x4c, //
    0x0d, 0x00, 0x00, 0x00, 0x2f, 0x00, 0x00, 0x00, 0x10, 0x07, 0x10, 0x11, 0x11, 0x88, 0x88, 0xfe, 0x07, 0x00,
  ];

  static const _minimalPdf =
      '%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n'
      '2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n'
      '3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 200 200]>>endobj\n'
      'trailer<</Root 1 0 R>>\n%%EOF';
}

class MockRequest {
  MockRequest({
    required this.method,
    required this.path,
    this.query = const {},
    this.headers = const {},
    this.body = const [],
    this.contentType,
  });

  final String method;
  final String path;
  final Map<String, String> query;
  final Map<String, String> headers;
  final List<int> body;
  final String? contentType;

  Map<String, Object?> get jsonBody {
    if (body.isEmpty) return const {};
    final decoded = jsonDecode(utf8.decode(body));
    return decoded is Map ? decoded.cast<String, Object?>() : const {};
  }

  /// Multipart form fields (first value).
  Map<String, String> get formFields => formFieldList.map((k, v) => MapEntry(k, v.first));

  Map<String, List<String>> get formFieldList {
    final result = <String, List<String>>{};
    final text = latin1.decode(body);
    final pattern = RegExp(r'name="([^"]+)"\r\n\r\n([^\r]*)\r\n');
    for (final m in pattern.allMatches(text)) {
      result.putIfAbsent(m.group(1)!, () => []).add(m.group(2)!);
    }
    return result;
  }

  String? get uploadFileName =>
      RegExp(r'name="document"; filename="([^"]+)"').firstMatch(latin1.decode(body))?.group(1);

  @override
  String toString() => '$method $path $query';
}

class MockResponse {
  MockResponse(this.status, this.body, this.headers);

  factory MockResponse.json(Object? data, {int status = 200, Map<String, String> headers = const {}}) => MockResponse(
    status,
    Uint8List.fromList(utf8.encode(jsonEncode(data))),
    {...headers, 'content-type': 'application/json'},
  );

  final int status;
  final Uint8List body;
  final Map<String, String> headers;
}

/// Real HTTP server on localhost.
class MockPaperlessServer {
  MockPaperlessServer(this.api);

  final MockPaperless api;
  HttpServer? _server;

  String get baseUrl => 'http://${_server!.address.host}:${_server!.port}';

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server!.listen((req) async {
      if (api.offline) {
        await req.response.detachSocket().then((s) => s.destroy());
        return;
      }
      final body = await req.fold<List<int>>([], (a, b) => a..addAll(b));
      final headers = <String, String>{};
      req.headers.forEach((name, values) => headers[name.toLowerCase()] = values.join(','));
      final res = api.handle(
        MockRequest(
          method: req.method,
          path: req.uri.path,
          query: req.uri.queryParameters,
          headers: headers,
          body: body,
          contentType: req.headers.contentType?.mimeType,
        ),
      );
      req.response.statusCode = res.status;
      res.headers.forEach(req.response.headers.set);
      req.response.add(res.body);
      await req.response.close();
    });
  }

  Future<void> stop() async => _server?.close(force: true);
}

/// Dio adapter that calls [MockPaperless] in-process (no sockets), for
/// widget tests where real network IO is unavailable.
class MockPaperlessAdapter implements HttpClientAdapter {
  MockPaperlessAdapter(this.api);

  final MockPaperless api;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (api.offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
        error: const SocketException('offline'),
      );
    }
    final body = requestStream == null ? <int>[] : await requestStream.fold<List<int>>([], (a, b) => a..addAll(b));
    final headers = <String, String>{for (final e in options.headers.entries) e.key.toLowerCase(): '${e.value}'};
    final res = api.handle(
      MockRequest(
        method: options.method,
        path: options.uri.path,
        query: options.uri.queryParameters,
        headers: headers,
        body: body,
        contentType: options.contentType,
      ),
    );
    return ResponseBody.fromBytes(res.body, res.status, headers: res.headers.map((k, v) => MapEntry(k, [v])));
  }

  @override
  void close({bool force = false}) {}
}
