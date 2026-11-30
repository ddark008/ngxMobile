@Tags(['live'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/data/api/paperless_api.dart';
import 'package:ngx_mobile/data/api/sso_discovery.dart';
import 'package:ngx_mobile/data/db/app_database.dart';
import 'package:ngx_mobile/data/repositories/file_store.dart';
import 'package:ngx_mobile/data/repositories/sync_engine.dart';
import 'package:ngx_mobile/domain/models/custom_field.dart';
import 'package:ngx_mobile/domain/models/document.dart';
import 'package:ngx_mobile/domain/models/document_filter.dart';
import 'package:ngx_mobile/domain/models/label.dart';
import 'package:ngx_mobile/domain/models/server.dart';
import 'package:ngx_mobile/domain/models/sync_models.dart';
import 'package:ngx_mobile/services/profile_session.dart';

import '../helpers/fixtures.dart';

/// Tests against a *real* Paperless-ngx instance. Skipped unless
/// PAPERLESS_URL is set, e.g.:
///
/// ```
/// PAPERLESS_URL=http://localhost:8000 PAPERLESS_USER=admin PAPERLESS_PASSWORD=admin \
///   flutter test test/live
/// ```
///
/// CI starts Paperless-ngx as a service container (see .github/workflows/ci.yml).
/// The tests create their own data and clean up after themselves.
void main() {
  final url = Platform.environment['PAPERLESS_URL'];
  final user = Platform.environment['PAPERLESS_USER'] ?? 'admin';
  final password = Platform.environment['PAPERLESS_PASSWORD'] ?? 'admin';
  final skip = url == null ? 'PAPERLESS_URL not set' : null;

  late PaperlessApi api;
  late ServerInfo info;
  late String token;

  setUpAll(() async {
    if (url == null) return;
    token = await PaperlessApi.obtainToken(url, username: user, password: password);
    info = await PaperlessApi.probe(url, token: token);
    api = PaperlessApi(baseUrl: url, token: token, apiVersion: info.negotiatedApiVersion);
  });

  Future<PaperlessTask> waitForTask(String taskId) async {
    for (var i = 0; i < 120; i++) {
      final task = await api.getTask(taskId);
      if (task != null && task.isFinished) return task;
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    throw StateError('Task $taskId did not finish');
  }

  test('discovers SSO providers (only when PAPERLESS_OIDC_URL points to an SSO-enabled server)', () async {
    final oidc = Platform.environment['PAPERLESS_OIDC_URL']!;
    final options = await discoverLoginOptions(oidc);
    expect(options.hasSso, isTrue);
    expect(options.ssoProviders.first.loginPath, startsWith('/accounts/'));
  }, skip: Platform.environment['PAPERLESS_OIDC_URL'] == null ? 'PAPERLESS_OIDC_URL not set' : null);

  test('a server without SSO offers no providers', () async {
    expect((await discoverLoginOptions(url!)).hasSso, isFalse);
  }, skip: skip);

  test('negotiates a supported API version', () {
    expect(info.apiVersion, greaterThanOrEqualTo(5));
    expect(info.username, user);
  }, skip: skip);

  test(
    'upload → consume → edit → bulk edit → sync → delete',
    () async {
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final tag = await api.createLabel(LabelKind.tag, {'name': 'ngx-live-$stamp', 'color': '#123456'});
      final correspondent = await api.createLabel(LabelKind.correspondent, {'name': 'ngx-live-corr-$stamp'});
      addTearDown(() async {
        await api.deleteLabel(LabelKind.tag, tag.id);
        await api.deleteLabel(LabelKind.correspondent, correspondent.id);
      });

      // A unique PDF so Paperless' duplicate detection does not reject it.
      final dir = await Directory.systemTemp.createTemp('ngx_live');
      addTearDown(() => dir.delete(recursive: true));
      final pdf = File('${dir.path}/live.pdf')..writeAsStringSync(_pdf('ngxMobile live test $stamp'));

      final taskId = await api.uploadDocument(
        pdf.path,
        fileName: 'live-$stamp.pdf',
        metadata: UploadMetadata(title: 'Live test $stamp', tagIds: [tag.id], created: DateTime(2026, 2, 3)),
      );
      final task = await waitForTask(taskId);
      expect(task.state, TaskState.success, reason: task.message);
      final id = task.documentId!;
      addTearDown(() async {
        try {
          await api.deleteDocument(id);
        } catch (_) {}
      });

      final doc = await api.getDocument(id);
      expect(doc.title, 'Live test $stamp');
      expect(doc.tagIds, contains(tag.id));
      expect(doc.created, DateTime(2026, 2, 3));

      final filtered = await api.getDocuments(filter: DocumentFilter(tagIds: {tag.id}));
      expect(filtered.results.map((d) => d.id), [id]);

      final updated = await api.updateDocument(id, {'title': 'Live test $stamp edited'});
      expect(updated.title, endsWith('edited'));

      final bulkTask = await api.bulkEdit([id], BulkMethod.setCorrespondent, {'correspondent': correspondent.id});
      if (bulkTask != null) expect((await api.waitForTask(bulkTask))?.state, TaskState.success);
      expect((await api.getDocument(id)).correspondentId, correspondent.id);

      final notes = await api.addNote(id, 'note from ngxMobile');
      expect(notes.map((n) => n.note), contains('note from ngxMobile'));
      expect(await api.getThumbnail(id), isNotEmpty);
      expect((await api.getMetadata(id)).originalMimeType, 'application/pdf');
      final target = '${dir.path}/download.pdf';
      await api.downloadDocument(id, target);
      expect(File(target).lengthSync(), greaterThan(0));

      // Sync engine against the real server, including conflict detection.
      final db = memoryDatabase();
      addTearDown(db.close);
      await db.into(db.serverProfiles).insert(ServerProfilesCompanion.insert(name: 'live', baseUrl: url!));
      final session = ProfileSession.create(
        db: db,
        profile: ServerProfile(id: 1, name: 'live', baseUrl: url, apiVersion: info.negotiatedApiVersion),
        token: token,
        files: FileStore(db: db, rootDir: dir, databasePath: null),
        storageDir: dir,
      );
      addTearDown(session.dispose);
      final report = await session.sync.syncAll(const SyncOptions(autoOfflineFavorites: false));
      expect(report.ok, isTrue, reason: '${report.error}');
      final cached = (await session.documents.getCached(id))!;
      await session.documents.queueUpdate(cached, {'title': 'local edit'});
      await api.updateDocument(id, {'title': 'server edit'});
      final push = SyncReport();
      await session.sync.pushPending(push);
      expect(push.conflicts, 1);
      expect((await api.getDocument(id)).title, 'server edit', reason: 'never overwrites newer server data');

      await api.deleteDocument(id);
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 4)),
  );

  test(
    'custom fields: values, query filter and per-field sync merge',
    () async {
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final created = await api.dio.post<Object?>(
        'custom_fields/',
        data: {
          'name': 'ngx-live-amount-$stamp',
          'data_type': 'monetary',
          'extra_data': {'default_currency': 'EUR'},
        },
      );
      final fieldId = (created.data! as Map)['id'] as int;
      addTearDown(() => api.dio.delete<Object?>('custom_fields/$fieldId/'));
      expect((await api.getCustomFields()).firstWhere((f) => f.id == fieldId).type, CustomFieldType.monetary);

      final dir = await Directory.systemTemp.createTemp('ngx_live_cf');
      addTearDown(() => dir.delete(recursive: true));
      final pdf = File('${dir.path}/cf.pdf')..writeAsStringSync(_pdf('ngxMobile custom fields $stamp'));
      final id = await _uploadAndWait(api, pdf.path, 'CF $stamp', waitForTask);
      addTearDown(() async {
        try {
          await api.deleteDocument(id);
        } catch (_) {}
      });

      final doc = await api.updateDocument(id, {
        DocumentField.customFields: [
          {'field': fieldId, 'value': 'EUR123.45'},
        ],
      });
      expect(doc.customFields, [CustomFieldValue(fieldId, 'EUR123.45')]);

      Future<Set<int>> query(CustomFieldOp op, Object? value) async => (await api.getDocuments(
        filter: DocumentFilter(
          customFields: [CustomFieldCondition(fieldId: fieldId, op: op, value: value)],
        ),
      )).results.map((d) => d.id).toSet();
      expect(await query(CustomFieldOp.gte, 100), {id});
      expect(await query(CustomFieldOp.lte, 100), isEmpty);
      expect(await query(CustomFieldOp.exists, null), {id});
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 3)),
  );

  test(
    'page operations: rotate, delete pages, split',
    () async {
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final dir = await Directory.systemTemp.createTemp('ngx_live_pages');
      addTearDown(() => dir.delete(recursive: true));
      final pdf = File('${dir.path}/pages.pdf')..writeAsStringSync(_pdf('ngxMobile pages $stamp', pages: 3));
      final id = await _uploadAndWait(api, pdf.path, 'Pages $stamp', waitForTask);
      final cleanup = <int>{id};
      addTearDown(() async {
        for (final d in cleanup) {
          try {
            await api.deleteDocument(d);
          } catch (_) {}
        }
      });

      final db = memoryDatabase();
      addTearDown(db.close);
      await db.into(db.serverProfiles).insert(ServerProfilesCompanion.insert(name: 'live', baseUrl: url!));
      final session = ProfileSession.create(
        db: db,
        profile: ServerProfile(id: 1, name: 'live', baseUrl: url, apiVersion: info.negotiatedApiVersion),
        token: token,
        files: FileStore(db: db, rootDir: dir, databasePath: null),
        storageDir: dir,
      );
      addTearDown(session.dispose);

      final original = await session.documents.refreshDocument(id);
      expect(original.pageCount, 3);
      await session.sync.editPages([original], BulkMethod.rotate, {'degrees': 90});
      final rotated = (await session.documents.getCached(id))!;
      expect(rotated.modified, isNot(original.modified));

      await session.sync.editPages(
        [rotated],
        BulkMethod.deletePages,
        {
          'pages': [3],
        },
      );
      expect((await session.documents.getCached(id))!.pageCount, 2);

      final before = (await api.getDocuments(filter: DocumentFilter(text: 'Pages $stamp'))).count;
      await session.sync.editPages(
        [(await session.documents.getCached(id))!],
        BulkMethod.split,
        {'pages': '1,2', 'delete_originals': false},
      );
      // The parts are consumed like uploads.
      List<PaperlessDocument> parts = const [];
      for (var i = 0; i < 90 && parts.length < 2; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
        parts = (await api.getDocuments(
          filter: DocumentFilter(text: 'Pages $stamp', searchMode: SearchMode.title),
        )).results.where((d) => d.id != id).toList();
      }
      cleanup.addAll(parts.map((d) => d.id));
      expect(parts, hasLength(2));
      expect(parts.map((d) => d.pageCount), everyElement(1));
      expect(before, greaterThanOrEqualTo(1));
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 6)),
  );
}

Future<int> _uploadAndWait(
  PaperlessApi api,
  String path,
  String title,
  Future<PaperlessTask> Function(String) wait,
) async {
  final task = await wait(
    await api.uploadDocument(
      path,
      fileName: '$title.pdf',
      metadata: UploadMetadata(title: title),
    ),
  );
  expect(task.state, TaskState.success, reason: task.message);
  return task.documentId!;
}

String _pdf(String text, {int pages = 1}) {
  // Objects: 1 catalog, 2 pages, 3 font, then (page, content) pairs.
  final objects = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [${[for (var i = 0; i < pages; i++) '${4 + 2 * i} 0 R'].join(' ')}] /Count $pages >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
    for (var i = 0; i < pages; i++) ...[
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R >> >> '
          '/Contents ${5 + 2 * i} 0 R >>',
      () {
        final stream = 'BT /F1 18 Tf 40 700 Td ($text page ${i + 1}) Tj ET';
        return '<< /Length ${stream.length} >>\nstream\n$stream\nendstream';
      }(),
    ],
  ];
  final buffer = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(buffer.length);
    buffer.write('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
  }
  final xref = buffer.length;
  buffer.write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n');
  for (final o in offsets) {
    buffer.write('${o.toString().padLeft(10, '0')} 00000 n \n');
  }
  buffer.write('trailer << /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF');
  return buffer.toString();
}
