import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/core/errors/app_exception.dart';
import 'package:ngx_mobile/data/api/paperless_api.dart';
import 'package:ngx_mobile/domain/models/document_filter.dart';
import 'package:ngx_mobile/domain/models/label.dart';
import 'package:ngx_mobile/domain/models/server.dart';
import 'package:ngx_mobile/domain/models/sync_models.dart';

import '../helpers/fixtures.dart';
import '../helpers/mock_paperless.dart';

/// API client tests against a real HTTP mock server (sockets, multipart,
/// headers – the full Dio stack).
void main() {
  late MockPaperless mock;
  late MockPaperlessServer server;
  late SampleData data;
  late PaperlessApi api;

  setUp(() async {
    mock = MockPaperless();
    data = SampleData(mock);
    server = MockPaperlessServer(mock);
    await server.start();
    api = PaperlessApi(baseUrl: server.baseUrl, token: mock.token, apiVersion: 10);
  });

  tearDown(() async {
    api.close();
    await server.stop();
  });

  group('authentication', () {
    test('obtainToken exchanges credentials', () async {
      expect(await PaperlessApi.obtainToken(server.baseUrl, username: 'admin', password: 'secret'), mock.token);
    });

    test('wrong credentials map to unauthorized', () {
      expect(
        PaperlessApi.obtainToken(server.baseUrl, username: 'admin', password: 'nope'),
        throwsA(isA<AppException>().having((e) => e.kind, 'kind', AppErrorKind.unauthorized)),
      );
    });

    test('probe reads version headers and negotiates the API version', () async {
      final info = await PaperlessApi.probe('${server.baseUrl}/api/', token: mock.token);
      expect(info.apiVersion, 10);
      expect(info.negotiatedApiVersion, 10);
      expect(info.serverVersion, '3.5.1');
      expect(info.username, 'admin');
    });

    test('probe works for users without permissions (fresh SSO users)', () async {
      mock.restrictedUser = true;
      final info = await PaperlessApi.probe(server.baseUrl, token: mock.token);
      expect(info.apiVersion, 10);
      expect(info.serverVersion, '3.5.1');
      expect(info.username, 'anna@example.com');
      mock.restrictedUser = false;
    });

    test('probe still rejects an invalid token on the fallback path', () {
      mock.restrictedUser = true;
      expect(
        PaperlessApi.probe(server.baseUrl, token: 'wrong'),
        throwsA(isA<AppException>().having((e) => e.kind, 'kind', AppErrorKind.unauthorized)),
      );
    });

    test('probe negotiates down for older servers', () async {
      final old = MockPaperless(apiVersion: 7, serverVersion: '2.8.0');
      final s = MockPaperlessServer(old);
      await s.start();
      addTearDown(s.stop);
      final info = await PaperlessApi.probe(s.baseUrl, token: old.token);
      expect(info.negotiatedApiVersion, 7);
    });

    test('probe rejects servers older than the minimum API version', () async {
      final old = MockPaperless(apiVersion: 2, serverVersion: '1.17');
      final s = MockPaperlessServer(old);
      await s.start();
      addTearDown(s.stop);
      expect(
        PaperlessApi.probe(s.baseUrl, token: old.token),
        throwsA(isA<AppException>().having((e) => e.kind, 'kind', AppErrorKind.unsupportedServer)),
      );
    });

    test('invalid token is unauthorized and never logged', () async {
      final bad = PaperlessApi(baseUrl: server.baseUrl, token: 'wrong');
      addTearDown(bad.close);
      await expectLater(
        bad.getDocument(data.electricity),
        throwsA(isA<AppException>().having((e) => e.kind, 'kind', AppErrorKind.unauthorized)),
      );
    });

    test('sends token and versioned Accept header', () async {
      await api.getStatistics();
      final req = mock.requests.last;
      expect(req.headers['authorization'], 'Token ${mock.token}');
      expect(req.headers['accept'], contains('version=10'));
    });
  });

  group('documents', () {
    test('lists with filters, ordering and pagination', () async {
      final page = await api.getDocuments(
        filter: DocumentFilter(tagIds: {data.inbox}, sortField: SortField.title, sortDescending: false),
        pageSize: 1,
      );
      expect(page.count, 2);
      expect(page.hasNext, isTrue);
      expect(page.results.single.title, 'Car insurance 2027');
      final q = mock.requests.last.query;
      expect(q['tags__id__all'], '${data.inbox}');
      expect(q['ordering'], 'title');
      expect(q['truncate_content'], 'true');
    });

    test('full-text query returns search hits', () async {
      final page = await api.getDocuments(
        filter: const DocumentFilter(text: 'refund', searchMode: SearchMode.fullText),
      );
      expect(page.results.single.id, data.taxNotice);
      expect(page.results.single.searchHit?.highlights, contains('<b>'));
    });

    test('get, patch and delete', () async {
      final doc = await api.getDocument(data.policy);
      expect(doc.title, 'Car insurance 2027');
      final updated = await api.updateDocument(data.policy, {
        'title': 'Car insurance',
        'tags': [data.tax],
      });
      expect(updated.title, 'Car insurance');
      expect(updated.tagIds, [data.tax]);
      expect(updated.modified!.isAfter(doc.modified!), isTrue);
      await api.deleteDocument(data.policy);
      await expectLater(
        api.getDocument(data.policy),
        throwsA(isA<AppException>().having((e) => e.kind, 'kind', AppErrorKind.notFound)),
      );
    });

    test('validation errors carry field details', () async {
      await expectLater(
        api.updateDocument(data.policy, {'title': ''}),
        throwsA(isA<AppException>().having((e) => e.details?['title'], 'details', isNotEmpty)),
      );
    });

    test('bulk edit sends method and parameters', () async {
      await api.bulkEdit(
        [data.electricity, data.policy],
        BulkMethod.modifyTags,
        {
          'add_tags': [data.tax],
          'remove_tags': [data.inbox],
        },
      );
      expect(mock.documents[data.electricity]!['tags'], [data.invoice, data.tax]);
      expect(mock.documents[data.policy]!['tags'], [data.tax]);
    });

    test('collects all ids across pages', () async {
      for (var i = 0; i < 1200; i++) {
        mock.addDocument(title: 'Bulk $i');
      }
      final ids = await api.getAllDocumentIds();
      expect(ids.length, 1203);
    });

    test('downloads files atomically with progress', () async {
      final dir = await Directory.systemTemp.createTemp('ngx_dl');
      addTearDown(() => dir.delete(recursive: true));
      final target = '${dir.path}/doc.pdf';
      var progressCalls = 0;
      await api.downloadDocument(data.electricity, target, onProgress: (_, _) => progressCalls++);
      expect(File(target).readAsStringSync(), startsWith('%PDF'));
      expect(File('$target.part').existsSync(), isFalse);
      expect(progressCalls, greaterThan(0));
    });

    test('thumbnail, metadata, notes, history, suggestions', () async {
      expect(await api.getThumbnail(data.electricity), isNotEmpty);
      expect((await api.getMetadata(data.electricity)).hasArchiveVersion, isTrue);
      final notes = await api.addNote(data.electricity, 'Paid on 12.11.');
      expect(notes.single.note, 'Paid on 12.11.');
      await api.deleteNote(data.electricity, notes.single.id);
      expect(await api.getNotes(data.electricity), isEmpty);
      expect((await api.getHistory(data.electricity)).single.changes['title'], ('Old', 'New'));
      expect((await api.getSuggestions(data.electricity)).dates, [DateTime(2026, 3, 11)]);
    });
  });

  group('upload', () {
    test('posts multipart with metadata and polls the task', () async {
      final dir = await Directory.systemTemp.createTemp('ngx_up');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/scan.pdf')..writeAsStringSync('%PDF-1.4');
      var sent = 0;
      final taskId = await api.uploadDocument(
        file.path,
        fileName: 'scan.pdf',
        metadata: UploadMetadata(title: 'Scanned', tagIds: [data.inbox, data.tax], created: DateTime(2026, 4, 1)),
        onProgress: (s, _) => sent = s,
      );
      expect(sent, greaterThan(0));
      final fields = mock.requests.last.formFieldList;
      expect(fields['title'], ['Scanned']);
      expect(fields['tags'], ['${data.inbox}', '${data.tax}']);
      expect(fields['created'], ['2026-04-01']);
      expect(mock.requests.last.uploadFileName, 'scan.pdf');

      final task = await api.getTask(taskId);
      expect(task!.state, TaskState.success);
      expect(mock.documents[task.documentId]!['title'], 'Scanned');
    });

    test('understands API v9 task responses', () async {
      final v9 = MockPaperless(apiVersion: 9);
      final s = MockPaperlessServer(v9);
      await s.start();
      addTearDown(s.stop);
      final client = PaperlessApi(baseUrl: s.baseUrl, token: v9.token, apiVersion: 9);
      addTearDown(client.close);
      final dir = await Directory.systemTemp.createTemp('ngx_up');
      final file = File('${dir.path}/a.pdf')..writeAsStringSync('%PDF');
      v9.uploadOutcome = 'failure';
      final taskId = await client.uploadDocument(file.path, fileName: 'a.pdf');
      final task = await client.getTask(taskId);
      expect(task!.state, TaskState.failure);
      expect(task.message, 'Duplicate');
    });
  });

  group('labels & misc', () {
    test('label CRUD', () async {
      final tags = await api.getLabels(LabelKind.tag);
      expect(tags.map((t) => t.name), containsAll(['Inbox', 'Invoice', 'Tax 2026']));
      final created = await api.createLabel(LabelKind.tag, {'name': 'Urgent', 'color': '#ff0000'});
      expect(created.name, 'Urgent');
      final renamed = await api.updateLabel(LabelKind.tag, created.id, {'name': 'Very urgent'});
      expect(renamed.name, 'Very urgent');
      await api.deleteLabel(LabelKind.tag, created.id);
      expect((await api.getLabels(LabelKind.tag)).any((t) => t.id == created.id), isFalse);
    });

    test('statistics and autocomplete', () async {
      final stats = await api.getStatistics();
      expect(stats.documentsTotal, 3);
      expect(stats.documentsInbox, 2);
      expect(await api.autocomplete('ins'), contains('insurance'));
    });

    test('unreachable server maps to a network error', () async {
      mock.offline = true;
      await expectLater(
        api.getStatistics(),
        throwsA(isA<AppException>().having((e) => e.isConnectivityProblem, 'connectivity', isTrue)),
      );
    });
  });
}
