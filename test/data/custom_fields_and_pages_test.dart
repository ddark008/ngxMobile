import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/data/api/paperless_api.dart';
import 'package:ngx_mobile/data/db/app_database.dart';
import 'package:ngx_mobile/data/repositories/sync_engine.dart';
import 'package:ngx_mobile/domain/models/custom_field.dart';
import 'package:ngx_mobile/domain/models/document.dart';
import 'package:ngx_mobile/domain/models/document_filter.dart';
import 'package:ngx_mobile/services/profile_session.dart';

import '../helpers/fixtures.dart';
import '../helpers/mock_paperless.dart';

void main() {
  late MockPaperless mock;
  late SampleData data;
  late CustomFieldSample cf;
  late AppDatabase db;
  late ProfileSession session;
  late Directory dir;

  setUp(() async {
    mock = MockPaperless();
    data = SampleData(mock);
    cf = CustomFieldSample(mock, data);
    db = memoryDatabase();
    dir = await Directory.systemTemp.createTemp('ngx_cf');
    session = await mockSession(mock, db, dir: dir);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  group('custom fields', () {
    test('definitions are stored with the labels', () async {
      await session.labels.refresh();
      final fields = await session.labels.watchCustomFields().first;
      expect(fields[cf.amount]?.type, CustomFieldType.monetary);
      expect(fields[cf.amount]?.defaultCurrency, 'EUR');
      expect(fields[cf.status]?.option('opt-paid')?.label, 'Paid');
    });

    test('the mirror stores values and offline filtering matches the server', () async {
      await session.sync.syncAll(const SyncOptions(autoOfflineFavorites: false));
      expect((await session.documents.getCached(data.policy))!.customFields, hasLength(4));

      final cases = <List<CustomFieldCondition>, Set<int>>{
        [CustomFieldCondition(fieldId: cf.amount, op: CustomFieldOp.gte, value: 100)]: {data.policy},
        [
          CustomFieldCondition(fieldId: cf.amount, op: CustomFieldOp.gte, value: 50),
          CustomFieldCondition(fieldId: cf.amount, op: CustomFieldOp.lte, value: 100),
        ]: {
          data.electricity,
        },
        [CustomFieldCondition(fieldId: cf.contract, op: CustomFieldOp.contains, value: 'ni-2027')]: {data.policy},
        [
          CustomFieldCondition(fieldId: cf.status, op: CustomFieldOp.anyOf, value: ['opt-open']),
        ]: {
          data.electricity,
        },
        [CustomFieldCondition(fieldId: cf.paid, op: CustomFieldOp.exact, value: false)]: {data.electricity},
        [CustomFieldCondition(fieldId: cf.due, op: CustomFieldOp.lte, value: '2026-12-31')]: {data.electricity},
        [CustomFieldCondition(fieldId: cf.related, op: CustomFieldOp.exists)]: {data.policy},
        [CustomFieldCondition(fieldId: cf.amount, op: CustomFieldOp.exists)]: {data.electricity, data.policy},
        // Quotes and LIKE wildcards are matched literally.
        [CustomFieldCondition(fieldId: cf.contract, op: CustomFieldOp.contains, value: "%' OR 1=1 --")]: {},
      };
      for (final MapEntry(key: conditions, value: expected) in cases.entries) {
        final filter = DocumentFilter(customFields: conditions);
        mock.offline = false;
        final online = await session.documents.fetchPage(filter, page: 1);
        expect(online.items.map((d) => d.id).toSet(), expected, reason: 'server: $conditions');
        mock.offline = true;
        final offline = await session.documents.fetchPage(filter, page: 1);
        expect(offline.fromCache, isTrue);
        expect(offline.items.map((d) => d.id).toSet(), expected, reason: 'offline: $conditions');
      }
    });

    test('offline edits of custom fields are pushed and merged per field', () async {
      final doc = await session.documents.refreshDocument(data.electricity);
      final values = customFieldMap(doc.editableValues()[DocumentField.customFields])
        ..[cf.amount] = 'EUR95.00'
        ..remove(cf.paid);
      await session.documents.queueUpdate(doc, {
        DocumentField.customFields: customFieldsToJson(values.entries.map((e) => CustomFieldValue(e.key, e.value))),
      });
      expect((await session.documents.getCached(doc.id))!.customFields.length, 3, reason: 'optimistic');

      // Meanwhile someone else changes another field on the server.
      final server = (mock.documents[doc.id]!['custom_fields']! as List).cast<Map<String, Object?>>();
      mock.serverEdit(doc.id, {
        'custom_fields': [
          for (final f in server) f['field'] == cf.status ? {'field': cf.status, 'value': 'opt-paid'} : f,
        ],
      });

      final report = SyncReport();
      await session.sync.pushPending(report);
      expect(report.pushed, 1);
      expect(customFieldMap(mock.documents[doc.id]!['custom_fields']), {
        cf.amount: 'EUR95.00',
        cf.status: 'opt-paid',
        cf.due: '2026-12-01',
      });
    });

    test('a value changed on both sides becomes a conflict', () async {
      final doc = await session.documents.refreshDocument(data.electricity);
      final values = customFieldMap(doc.editableValues()[DocumentField.customFields])..[cf.amount] = 'EUR1.00';
      await session.documents.queueUpdate(doc, {
        DocumentField.customFields: customFieldsToJson(values.entries.map((e) => CustomFieldValue(e.key, e.value))),
      });
      mock.serverEdit(doc.id, {
        'custom_fields': [
          {'field': cf.amount, 'value': 'EUR2.00'},
        ],
      });
      final report = SyncReport();
      await session.sync.pushPending(report);
      expect(report.conflicts, 1);
      expect(customFieldMap(mock.documents[doc.id]!['custom_fields']), {cf.amount: 'EUR2.00'});
    });

    test('offline bulk edit of custom fields falls back to queued changes', () async {
      final docs = [(await session.documents.refreshDocument(data.taxNotice))];
      mock.offline = true;
      final online = await session.sync.bulkEdit(docs, BulkMethod.modifyCustomFields, {
        'add_custom_fields': {'${cf.contract}': 'T-1'},
        'remove_custom_fields': <int>[],
      });
      expect(online, isFalse);
      mock.offline = false;
      await session.sync.pushPending();
      expect(customFieldMap(mock.documents[data.taxNotice]!['custom_fields']), {cf.contract: 'T-1'});
    });
  });

  group('page operations', () {
    test('rotate and delete pages wait for the new version and update the cache', () async {
      mock.serverEdit(data.policy, {'page_count': 4});
      final doc = await session.documents.refreshDocument(data.policy);
      await session.sync.editPages([doc], BulkMethod.rotate, {'degrees': 90});
      expect(mock.pageOperations.last.$1, 'rotate');
      expect(mock.documents[data.policy]!['rotation'], 90);
      final rotated = (await session.documents.getCached(data.policy))!;
      expect(rotated.modified, isNot(doc.modified), reason: 'new thumbnail/file version');

      await session.sync.editPages(
        [rotated],
        BulkMethod.deletePages,
        {
          'pages': [2, 3],
        },
      );
      expect((await session.documents.getCached(data.policy))!.pageCount, 2);
    });

    test('waits for the new version even when the local copy is outdated', () async {
      final stale = await session.documents.refreshDocument(data.policy);
      mock.serverEdit(data.policy, {'title': 'Changed elsewhere'});
      mock.pageVersionDelayReads = 3;
      await session.sync.editPages([stale], BulkMethod.rotate, {'degrees': 90}, pollInterval: Duration.zero);
      final cached = (await session.documents.getCached(data.policy))!;
      expect(mock.documents[data.policy]!['rotation'], 90);
      final serverModified = DateTime.parse(mock.documents[data.policy]!['modified']! as String);
      expect(cached.modified!.isAtSameMomentAs(serverModified), isTrue, reason: 'cached the final version');
      expect(cached.title, 'Changed elsewhere');
    });

    test('merge and split send the parameters Paperless expects', () async {
      final a = await session.documents.refreshDocument(data.electricity);
      final b = await session.documents.refreshDocument(data.policy);
      await session.sync.editPages([b, a], BulkMethod.merge, {'metadata_document_id': b.id, 'delete_originals': true});
      final (method, ids, params) = mock.pageOperations.last;
      expect(method, 'merge');
      expect(ids, [b.id, a.id], reason: 'order chosen by the user');
      expect(params['metadata_document_id'], b.id);
      expect(mock.documents.values.map((d) => d['title']), contains('Car insurance 2027 (merged)'));
      expect(mock.documents.containsKey(a.id), isFalse, reason: 'originals deleted');

      final tax = await session.documents.refreshDocument(data.taxNotice);
      await session.sync.editPages([tax], BulkMethod.split, {'pages': '1,2-3', 'delete_originals': false});
      expect(mock.documents.values.where((d) => '${d['title']}'.contains('(split')), hasLength(2));
    });

    test('a failed server task is reported', () async {
      final doc = await session.documents.refreshDocument(data.policy);
      mock.failBulkTasks = true;
      await expectLater(session.sync.editPages([doc], BulkMethod.rotate, {'degrees': 180}), throwsA(anything));
    });
  });

  test('upgrading a 1.2 database adds custom fields and re-runs the mirror', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final file = File('${dir.path}/upgrade.sqlite');
    // Build the 1.2 (schema 2) layout from the current schema.
    final current = AppDatabase(NativeDatabase(file));
    await current.writeState(1, 'mirror.lastModified', '2026-01-01T00:00:00Z');
    await current.writeState(1, 'sync.lastSuccess', '2026-01-01T00:00:00Z');
    await current.customStatement('ALTER TABLE cached_documents DROP COLUMN custom_fields');
    await current.customStatement('DROP TABLE cached_custom_fields');
    await current.customStatement('PRAGMA user_version = 2');
    await current.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    expect(await upgraded.readState(1, 'mirror.lastModified'), isNull);
    expect(await upgraded.readState(1, 'sync.lastSuccess'), isNotNull);
    await upgraded
        .into(upgraded.cachedCustomFields)
        .insert(CachedCustomFieldsCompanion.insert(profileId: 1, id: 1, definition: '{}'));
    final columns = await upgraded.customSelect('PRAGMA table_info(cached_documents)').get();
    expect(columns.map((c) => c.read<String>('name')), contains('custom_fields'));
  });
}
