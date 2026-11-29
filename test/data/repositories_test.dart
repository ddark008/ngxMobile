import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/data/api/paperless_api.dart';
import 'package:ngx_mobile/data/db/app_database.dart';
import 'package:ngx_mobile/data/repositories/search_store.dart';
import 'package:ngx_mobile/data/repositories/sync_engine.dart';
import 'package:ngx_mobile/domain/models/document_filter.dart';
import 'package:ngx_mobile/domain/models/label.dart';
import 'package:ngx_mobile/domain/models/sync_models.dart';
import 'package:ngx_mobile/domain/sync/conflict_resolver.dart';
import 'package:ngx_mobile/services/profile_session.dart';

import '../helpers/fixtures.dart';
import '../helpers/mock_paperless.dart';

void main() {
  late MockPaperless mock;
  late SampleData data;
  late AppDatabase db;
  late ProfileSession session;
  late Directory dir;

  setUp(() async {
    mock = MockPaperless();
    data = SampleData(mock);
    db = memoryDatabase();
    dir = await Directory.systemTemp.createTemp('ngx_repo');
    session = await mockSession(mock, db, dir: dir);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<List<PendingChange>> pending() => session.sync.watchPending().first;

  group('DocumentRepository', () {
    test('online pages are cached and offline falls back to local filtering', () async {
      final online = await session.documents.fetchPage(const DocumentFilter(), page: 1);
      expect(online.fromCache, isFalse);
      expect(online.total, 3);

      mock.offline = true;
      final offline = await session.documents.fetchPage(
        DocumentFilter(tagIds: {data.inbox}, sortField: SortField.title, sortDescending: false),
        page: 1,
      );
      expect(offline.fromCache, isTrue);
      expect(offline.items.map((d) => d.title), ['Car insurance 2027', 'Electricity bill October']);

      final byText = await session.documents.fetchPage(const DocumentFilter(text: 'electricity'), page: 1);
      expect(byText.items.single.id, data.electricity);

      final inbox = await session.documents.fetchPage(
        const DocumentFilter(inboxOnly: true),
        page: 1,
        inboxTagIds: {data.inbox},
      );
      expect(inbox.total, 2);

      final excluded = await session.documents.fetchPage(DocumentFilter(excludedTagIds: {data.inbox}), page: 1);
      expect(excluded.items.single.id, data.taxNotice);

      final dated = await session.documents.fetchPage(
        DocumentFilter(createdFrom: DateTime(2026, 11, 1), createdTo: DateTime(2026, 11, 3)),
        page: 1,
      );
      expect(dated.items.single.id, data.electricity);
    });

    test('offline search uses content stored by refreshDocument', () async {
      await session.documents.refreshDocument(data.taxNotice);
      mock.offline = true;
      final result = await session.documents.fetchPage(const DocumentFilter(text: 'refund'), page: 1);
      expect(result.items.single.id, data.taxNotice);
    });

    test('list fetches do not wipe stored full content', () async {
      await session.documents.refreshDocument(data.taxNotice);
      await session.documents.fetchPage(const DocumentFilter(), page: 1);
      expect((await session.documents.getCached(data.taxNotice))!.content, 'Refund 642.17 EUR');
    });

    test('queueUpdate stores only changed fields, combines edits and updates optimistically', () async {
      final doc = await session.documents.refreshDocument(data.policy);
      await session.documents.queueUpdate(doc, {...doc.editableValues(), 'title': 'Car insurance'});
      final cached = (await session.documents.getCached(data.policy))!;
      await session.documents.queueUpdate(cached, {...cached.editableValues(), 'correspondent': data.utility});

      final changes = await pending();
      expect(changes, hasLength(1));
      expect(changes.single.changes, {'title': 'Car insurance', 'correspondent': data.utility});
      expect(changes.single.base, {'title': 'Car insurance 2027', 'correspondent': data.insurer});
      expect((await session.documents.getCached(data.policy))!.title, 'Car insurance');
    });

    test('unchanged values do not create pending changes', () async {
      final doc = await session.documents.refreshDocument(data.policy);
      await session.documents.queueUpdate(doc, doc.editableValues());
      expect(await pending(), isEmpty);
    });

    test('server lists keep showing unsynced local edits', () async {
      final doc = await session.documents.refreshDocument(data.policy);
      await session.documents.queueUpdate(doc, {'title': 'Local title'});
      final page = await session.documents.fetchPage(const DocumentFilter(), page: 1);
      expect(page.items.firstWhere((d) => d.id == data.policy).title, 'Local title');
    });

    test('favorites and recently opened', () async {
      await session.documents.refreshDocument(data.policy);
      await session.documents.refreshDocument(data.taxNotice);
      await session.documents.setFavorite(data.policy, true);
      expect((await session.documents.watchFavorites().first).single.id, data.policy);
      await session.documents.recordOpened(data.taxNotice);
      await session.documents.recordOpened(data.policy);
      expect((await session.documents.watchRecent().first).map((d) => d.id), [data.policy, data.taxNotice]);
      await session.documents.setFavorite(data.policy, false);
      expect(await session.documents.watchFavorites().first, isEmpty);
    });
  });

  group('SyncEngine', () {
    test('pushes a pending edit', () async {
      final doc = await session.documents.refreshDocument(data.policy);
      await session.documents.queueUpdate(doc, {'title': 'Renamed'});
      final report = SyncReport();
      await session.sync.pushPending(report);
      expect(report.pushed, 1);
      expect(mock.documents[data.policy]!['title'], 'Renamed');
      expect(await pending(), isEmpty);
    });

    test('offline edits stay queued and are pushed when online again', () async {
      final doc = await session.documents.refreshDocument(data.policy);
      mock.offline = true;
      await session.documents.queueUpdate(doc, {'title': 'Offline edit'});
      await expectLater(session.sync.pushPending(), throwsA(anything));
      expect(await pending(), hasLength(1));
      mock.offline = false;
      await session.sync.pushPending();
      expect(mock.documents[data.policy]!['title'], 'Offline edit');
    });

    test('merges non-overlapping changes made on the server meanwhile', () async {
      final doc = await session.documents.refreshDocument(data.policy);
      await session.documents.queueUpdate(doc, {
        'title': 'Mine',
        'tags': [data.inbox, data.tax],
      });
      mock.serverEdit(data.policy, {
        'correspondent': data.utility,
        'tags': [data.inbox, data.invoice],
      });
      await session.sync.pushPending();
      final server = mock.documents[data.policy]!;
      expect(server['title'], 'Mine');
      expect(server['correspondent'], data.utility, reason: 'server change kept');
      expect((server['tags']! as List).toSet(), {data.inbox, data.invoice, data.tax}, reason: 'tags merged');
    });

    test('detects conflicts instead of overwriting newer server data', () async {
      final doc = await session.documents.refreshDocument(data.policy);
      await session.documents.queueUpdate(doc, {'title': 'Mine'});
      mock.serverEdit(data.policy, {'title': 'Theirs'});
      final report = SyncReport();
      await session.sync.pushPending(report);
      expect(report.conflicts, 1);
      expect(mock.documents[data.policy]!['title'], 'Theirs');
      final change = (await pending()).single;
      expect(change.state, PendingChangeState.conflict);
      expect(change.serverValues, {'title': 'Theirs'});
    });

    for (final (choice, expected) in [
      (ConflictChoice.keepLocal, 'Mine'),
      (ConflictChoice.keepServer, 'Theirs'),
      (ConflictChoice.merge, 'Theirs'),
    ]) {
      test('resolveConflict(${choice.name})', () async {
        final doc = await session.documents.refreshDocument(data.policy);
        await session.documents.queueUpdate(doc, {'title': 'Mine', 'correspondent': data.utility});
        mock.serverEdit(data.policy, {'title': 'Theirs'});
        await session.sync.pushPending();
        await session.sync.resolveConflict((await pending()).single, choice);
        expect(mock.documents[data.policy]!['title'], expected);
        expect(
          mock.documents[data.policy]!['correspondent'],
          choice == ConflictChoice.keepServer ? data.insurer : data.utility,
        );
        expect(await pending(), isEmpty);
        expect((await session.documents.getCached(data.policy))!.title, expected);
      });
    }

    test('delete is conflict-checked against server modifications', () async {
      final doc = await session.documents.refreshDocument(data.policy);
      await session.documents.queueDelete([doc]);
      mock.serverEdit(data.policy, {'title': 'Changed elsewhere'});
      await session.sync.pushPending();
      expect(mock.documents.containsKey(data.policy), isTrue);
      final change = (await pending()).single;
      expect(change.type, PendingChangeType.delete);
      expect(change.state, PendingChangeState.conflict);
      await session.sync.resolveConflict(change, ConflictChoice.keepLocal);
      expect(mock.documents.containsKey(data.policy), isFalse);
    });

    test('safe delete is executed', () async {
      final doc = await session.documents.refreshDocument(data.taxNotice);
      await session.documents.queueDelete([doc]);
      expect(await session.documents.getCached(data.taxNotice), isNull);
      await session.sync.pushPending();
      expect(mock.documents.containsKey(data.taxNotice), isFalse);
      expect(mock.trash, contains(data.taxNotice));
    });

    test('validation errors mark the change as failed; retry and discard work', () async {
      final doc = await session.documents.refreshDocument(data.policy);
      await session.documents.queueUpdate(doc, {'title': ''});
      await session.sync.pushPending();
      final failed = (await pending()).single;
      expect(failed.state, PendingChangeState.failed);
      await session.sync.retry(failed);
      expect((await pending()).single.state, PendingChangeState.pending);
      await session.sync.discard((await pending()).single);
      expect(await pending(), isEmpty);
      expect((await session.documents.getCached(data.policy))!.title, 'Car insurance 2027');
    });

    test('changes for documents deleted on the server are dropped', () async {
      final doc = await session.documents.refreshDocument(data.policy);
      await session.documents.queueUpdate(doc, {'title': 'x'});
      mock.documents.remove(data.policy);
      await session.sync.pushPending();
      expect(await pending(), isEmpty);
      expect(await session.documents.getCached(data.policy), isNull);
    });

    test('full sync mirrors metadata, labels and removes deleted documents', () async {
      var report = await session.sync.syncAll(const SyncOptions(autoOfflineFavorites: false));
      expect(report.ok, isTrue);
      expect(report.mirrored, 3);
      expect(await session.documents.cachedCount(), 3);
      expect((await session.labels.load()).of(LabelKind.tag).length, 3);
      expect(await session.sync.lastSuccess(), isNotNull);

      // Incremental: only modified documents are fetched.
      mock.serverEdit(data.policy, {'title': 'Updated on server'});
      mock.documents.remove(data.taxNotice);
      report = await session.sync.syncAll(const SyncOptions(autoOfflineFavorites: false, forceFullReconcile: true));
      expect(report.mirrored, 1);
      expect(report.removed, 1);
      expect((await session.documents.getCached(data.policy))!.title, 'Updated on server');
      expect(await session.documents.getCached(data.taxNotice), isNull);
    });

    test('favorites are downloaded for offline use during sync', () async {
      await session.documents.refreshDocument(data.policy);
      await session.documents.setFavorite(data.policy, true);
      await session.sync.syncAll(const SyncOptions());
      final pinned = await session.files.pinnedFiles(session.profileId);
      expect(pinned.single.documentId, data.policy);
      expect(File(pinned.single.filePath).existsSync(), isTrue);
    });

    test('"all documents offline" downloads every file and never evicts them', () async {
      final steps = <String>[];
      final report = await session.sync.syncAll(
        const SyncOptions(autoOfflineFavorites: false, offlineAll: true, cacheLimitBytes: 1),
        onStep: steps.add,
      );
      expect(report.error, isNull);
      expect(report.filesDownloaded, mock.documents.length);
      expect(await session.files.idsWithoutCurrentFile(session.profileId), isEmpty);
      final coverage = await session.files.watchCoverage(session.profileId).first;
      expect(coverage.offline, coverage.total);
      expect(
        steps.where((s) => s.startsWith('download:')).last,
        'download:${mock.documents.length}/${mock.documents.length}',
      );

      // A second run downloads nothing again; the 1-byte cache limit is ignored.
      final again = await session.sync.syncAll(
        const SyncOptions(autoOfflineFavorites: false, offlineAll: true, cacheLimitBytes: 1),
      );
      expect(again.filesDownloaded, 0);
      expect((await session.files.watchCoverage(session.profileId).first).offline, coverage.total);

      // Switched off again: the normal cache limit applies.
      await session.sync.syncAll(const SyncOptions(autoOfflineFavorites: false, cacheLimitBytes: 1));
      expect((await session.files.watchCoverage(session.profileId).first).offline, 0);
    });

    test('changed documents are downloaded again; no bulk download when not allowed', () async {
      final blocked = await session.sync.syncAll(
        const SyncOptions(autoOfflineFavorites: false, offlineAll: true, allowBulkDownload: false),
      );
      expect(blocked.filesDownloaded, 0);
      await session.sync.syncAll(const SyncOptions(autoOfflineFavorites: false, offlineAll: true));
      mock.documents[data.policy]!['title'] = 'Changed on server';
      mock.documents[data.policy]!['modified'] = DateTime.now().add(const Duration(days: 1)).toUtc().toIso8601String();
      final report = await session.sync.syncAll(
        const SyncOptions(autoOfflineFavorites: false, offlineAll: true, forceFullReconcile: true),
      );
      expect(await session.files.idsWithoutCurrentFile(session.profileId), isEmpty);
      expect(report.filesDownloaded, 1);
    });

    test('offline bulk edits fall back to queued per-document changes', () async {
      final docs = [
        await session.documents.refreshDocument(data.policy),
        await session.documents.refreshDocument(data.electricity),
      ];
      mock.offline = true;
      final online = await session.sync.bulkEdit(docs, BulkMethod.modifyTags, {
        'add_tags': [data.tax],
        'remove_tags': [data.inbox],
      });
      expect(online, isFalse);
      expect(await pending(), hasLength(2));
      mock.offline = false;
      await session.sync.pushPending();
      expect(mock.documents[data.policy]!['tags'], [data.tax]);
      expect((mock.documents[data.electricity]!['tags']! as List).toSet(), {data.invoice, data.tax});
    });
  });

  group('UploadService', () {
    Future<File> sampleFile(String name) async => File('${dir.path}/$name')..writeAsStringSync('%PDF-1.4 sample');

    test('uploads, polls the task and records the document', () async {
      final uploads = session.uploads;
      await uploads.enqueue(
        await sampleFile('a.pdf'),
        fileName: 'a.pdf',
        metadata: const UploadMetadata(title: 'Contract'),
      );
      await uploads.process();
      final job = (await uploads.watchJobs().first).single;
      expect(job.state, UploadState.done);
      expect(job.documentId, isNotNull);
      expect(mock.documents[job.documentId]!['title'], 'Contract');
      expect(File(job.filePath).existsSync(), isFalse, reason: 'staged copy removed after success');
    });

    test('server-side failures are reported and can be retried', () async {
      mock.uploadOutcome = 'failure';
      await session.uploads.enqueue(await sampleFile('dup.pdf'), fileName: 'dup.pdf');
      await session.uploads.process();
      var job = (await session.uploads.watchJobs().first).single;
      expect(job.state, UploadState.failed);
      expect(job.error, 'Duplicate');
      mock.uploadOutcome = 'success';
      await session.uploads.retry(job);
      await session.uploads.process();
      job = (await session.uploads.watchJobs().first).single;
      expect(job.state, UploadState.done);
    });

    test('offline uploads stay queued and source copies are independent', () async {
      final source = await sampleFile('scan.pdf');
      mock.offline = true;
      await session.uploads.enqueue(source, fileName: 'scan.pdf', deleteSource: true);
      expect(source.existsSync(), isFalse);
      await session.uploads.process();
      final job = (await session.uploads.watchJobs().first).single;
      expect(job.state, UploadState.queued);
      expect(job.attempts, 1);
      expect(File(job.filePath).existsSync(), isTrue);
      mock.offline = false;
      await session.uploads.process();
      expect((await session.uploads.watchJobs().first).single.state, UploadState.done);
    });
  });

  group('NewDocumentChecker', () {
    test('first run only records a baseline, later runs report each document once', () async {
      expect(await session.newDocuments.check(), isEmpty);
      final newId = mock.addDocument(title: 'Fresh letter');
      final first = await session.newDocuments.check();
      expect(first.map((d) => d.id), [newId]);
      expect(await session.newDocuments.check(), isEmpty);
    });
  });

  group('SearchStore', () {
    test('history is de-duplicated and saved searches round-trip', () async {
      final store = SearchStore(db, session.profileId);
      await store.addToHistory('invoice');
      await store.addToHistory('tax');
      await store.addToHistory('invoice');
      expect(await store.watchHistory().first, ['invoice', 'tax']);
      final filter = DocumentFilter(text: 'x', tagIds: {data.tax});
      await store.save('Taxes', filter);
      final saved = (await store.watchSaved().first).single;
      expect(saved.name, 'Taxes');
      expect(saved.filter, filter);
    });
  });

  test('deleting a profile removes all its local data', () async {
    await session.sync.syncAll(const SyncOptions());
    await session.documents.setFavorite(data.policy, true);
    await db.deleteProfileData(session.profileId);
    expect(await session.documents.cachedCount(), 0);
    expect(await session.documents.favoriteIds(), isEmpty);
  });
}
