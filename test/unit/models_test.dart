import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/data/api/paperless_api.dart';
import 'package:ngx_mobile/domain/models/app_settings.dart';
import 'package:ngx_mobile/domain/models/document.dart';
import 'package:ngx_mobile/domain/models/document_filter.dart';
import 'package:ngx_mobile/domain/models/label.dart';
import 'package:ngx_mobile/domain/models/server.dart';
import 'package:ngx_mobile/domain/models/sync_models.dart';

void main() {
  group('PaperlessDocument.fromJson', () {
    test('parses an API v10 document', () {
      final doc = PaperlessDocument.fromJson({
        'id': 12,
        'title': 'Tax notice',
        'content': 'text',
        'created': '2026-11-25',
        'created_date': '2026-11-25',
        'added': '2026-11-29T10:49:00.188991Z',
        'modified': '2026-11-29T10:49:00.261752Z',
        'correspondent': 3,
        'document_type': null,
        'storage_path': 1,
        'tags': [1, 3],
        'archive_serial_number': 7,
        'original_file_name': 'scan.pdf',
        'archived_file_name': 'scan.pdf',
        'mime_type': 'application/pdf',
        'page_count': 2,
        'notes': [{}, {}],
        'user_can_change': true,
      });
      expect(doc.id, 12);
      expect(doc.created, DateTime(2026, 11, 25));
      expect(doc.modified, DateTime.utc(2026, 11, 29, 10, 49, 0, 261, 752));
      expect(doc.tagIds, [1, 3]);
      expect(doc.notesCount, 2);
      expect(doc.isPdf, isTrue);
      expect(doc.downloadFileName, 'Tax notice.pdf');
    });

    test('parses an older (v8) document with a datetime "created" field', () {
      final doc = PaperlessDocument.fromJson({
        'id': 1,
        'title': 'Old',
        'created': '2023-05-04T00:00:00+02:00',
        'tags': ['2'],
      });
      expect(doc.created, DateTime(2023, 5, 4));
      expect(doc.tagIds, [2]);
    });

    test('reads full-text search hits', () {
      final doc = PaperlessDocument.fromJson({
        'id': 1,
        'title': 'x',
        '__search_hit__': {'score': 3.5, 'highlights': 'a <b>b</b>', 'rank': 0},
      });
      expect(doc.searchHit?.score, 3.5);
      expect(doc.searchHit?.highlights, 'a <b>b</b>');
    });

    test('editableValues / applyFields round-trip', () {
      const doc = PaperlessDocument(id: 1, title: 'A', tagIds: [3, 1]);
      expect(doc.editableValues()['tags'], [1, 3]);
      final changed = doc.applyFields({
        'title': 'B',
        'tags': [5],
        'created': '2026-02-03',
        'correspondent': 9,
      });
      expect(changed.title, 'B');
      expect(changed.tagIds, [5]);
      expect(changed.created, DateTime(2026, 2, 3));
      expect(changed.correspondentId, 9);
      expect(changed.documentTypeId, isNull);
    });

    test('sanitises file names', () {
      const doc = PaperlessDocument(id: 1, title: 'a/b:c?', mimeType: 'image/png', originalFileName: 'x.png');
      expect(doc.downloadFileName, 'a_b_c_.png');
    });
  });

  group('DocumentFilter', () {
    test('builds Paperless query parameters', () {
      final f = DocumentFilter(
        text: ' invoice ',
        searchMode: SearchMode.titleContent,
        tagIds: {3, 1},
        excludedTagIds: {9},
        correspondentIds: {2},
        documentTypeIds: {4},
        storagePathIds: {5},
        createdFrom: DateTime(2026, 1, 1),
        createdTo: DateTime(2026, 12, 31),
        inboxOnly: true,
        sortField: SortField.title,
        sortDescending: false,
      );
      expect(f.toQueryParameters(), {
        'title_content': 'invoice',
        'tags__id__all': '1,3',
        'tags__id__none': '9',
        'correspondent__id__in': '2',
        'document_type__id__in': '4',
        'storage_path__id__in': '5',
        'created__date__gte': '2026-01-01',
        'created__date__lte': '2026-12-31',
        'is_in_inbox': 'true',
        'ordering': 'title',
      });
      expect(f.activeFilterCount, 7);
    });

    test('uses the full-text index and relevance ordering', () {
      const f = DocumentFilter(text: 'tax', searchMode: SearchMode.fullText, sortField: SortField.score);
      expect(f.toQueryParameters(), {'query': 'tax'});
    });

    test('falls back from relevance to created without a full-text query', () {
      const f = DocumentFilter(sortField: SortField.score);
      expect(f.toQueryParameters(), {'ordering': '-created'});
    });

    test('JSON round-trip and equality', () {
      final f = DocumentFilter(text: 'a', tagIds: {1, 2}, createdFrom: DateTime(2026, 3, 4), inboxOnly: true);
      final decoded = DocumentFilter.decode(f.encode());
      expect(decoded, f);
      expect(decoded.hashCode, f.hashCode);
      expect(const DocumentFilter(tagIds: {2, 1}), const DocumentFilter(tagIds: {1, 2}));
    });

    test('copyWith can clear nullable dates', () {
      final f = DocumentFilter(createdFrom: DateTime(2026));
      expect(f.copyWith(createdFrom: null).createdFrom, isNull);
      expect(f.copyWith(text: 'x').createdFrom, DateTime(2026));
    });

    test('cleared keeps sort settings', () {
      const f = DocumentFilter(text: 'x', inboxOnly: true, sortField: SortField.added, sortDescending: false);
      final c = f.cleared();
      expect(c.isEmpty, isTrue);
      expect(c.sortField, SortField.added);
      expect(c.sortDescending, isFalse);
    });
  });

  group('Labels', () {
    test('parses colours and inbox flag', () {
      final tag = Label.fromJson(LabelKind.tag, {'id': 1, 'name': 'Inbox', 'color': '#1e88e5', 'is_inbox_tag': true});
      expect(tag.color, const Color(0xFF1E88E5));
      expect(tag.isInboxTag, isTrue);
      expect(toHexColor(tag.color!), '#1e88e5');
      expect(parseHexColor('#abc'), const Color(0xFFAABBCC));
      expect(parseHexColor('nope'), isNull);
    });

    test('LabelStore indexes and sorts', () {
      final store = LabelStore.fromLabels(const [
        Label(kind: LabelKind.tag, id: 1, name: 'b', isInboxTag: true),
        Label(kind: LabelKind.tag, id: 2, name: 'A'),
        Label(kind: LabelKind.correspondent, id: 1, name: 'C'),
      ]);
      expect(store.sorted(LabelKind.tag).map((e) => e.name), ['A', 'b']);
      expect(store.inboxTagIds, {1});
      expect(store.find(LabelKind.correspondent, 1)?.name, 'C');
      expect(store.find(LabelKind.correspondent, null), isNull);
    });
  });

  group('PaperlessTask', () {
    test('parses API v10 tasks', () {
      final task = PaperlessTask.fromJson({
        'task_id': 'abc',
        'status': 'success',
        'result_data': {'document_id': 12},
        'input_data': {'filename': 'x.pdf'},
      });
      expect(task.state, TaskState.success);
      expect(task.documentId, 12);
      expect(task.fileName, 'x.pdf');
      expect(task.isFinished, isTrue);
    });

    test('parses API v9 tasks', () {
      final task = PaperlessTask.fromJson({
        'task_id': 'abc',
        'status': 'FAILURE',
        'result': 'Not consuming x.pdf: It is a duplicate.',
        'related_document': null,
      });
      expect(task.state, TaskState.failure);
      expect(task.message, contains('duplicate'));
    });

    test('pending task is not finished', () {
      expect(PaperlessTask.fromJson({'task_id': 'a', 'status': 'PENDING'}).isFinished, isFalse);
    });
  });

  test('normalizeServerUrl', () {
    expect(normalizeServerUrl('paperless.local:8000/'), 'https://paperless.local:8000');
    expect(normalizeServerUrl(' http://10.0.0.2/api/ '), 'http://10.0.0.2');
    expect(normalizeServerUrl('https://docs.example.com/paperless'), 'https://docs.example.com/paperless');
  });

  group('AppSettings', () {
    test('JSON round-trip keeps every value', () {
      final s = const AppSettings().copyWith(
        themeMode: AppThemeMode.dark,
        localeCode: 'de',
        listLayout: DocumentListLayout.grid,
        dashboardSections: [DashboardSection.inbox],
        lockEnabled: true,
        lockTimeoutSeconds: 60,
        syncIntervalMinutes: 30,
        defaultSort: SortField.title,
      );
      final r = AppSettings.fromJson(s.toJson());
      expect(r.toJson(), s.toJson());
    });

    test('tolerates unknown and missing values', () {
      final r = AppSettings.fromJson({
        'themeMode': 'neon',
        'lockEnabled': 'yes',
        'dashboardSections': ['x', 'inbox'],
      });
      expect(r.themeMode, AppThemeMode.system);
      expect(r.lockEnabled, isFalse);
      expect(r.dashboardSections, [DashboardSection.inbox]);
    });

    test('copyWith can reset the locale to system', () {
      expect(const AppSettings(localeCode: 'en').copyWith(localeCode: null).localeCode, isNull);
    });
  });

  test('UploadMetadata JSON round-trip', () {
    final m = UploadMetadata(title: 'T', created: DateTime(2026, 5, 6), tagIds: const [1, 2], correspondentId: 3);
    final r = UploadMetadata.fromJson(m.toJson());
    expect(r.title, 'T');
    expect(r.created, DateTime(2026, 5, 6));
    expect(r.tagIds, [1, 2]);
    expect(r.correspondentId, 3);
    expect(r.withTitle(null).title, isNull);
  });

  test('DocumentHistoryEntry parses value and m2m changes', () {
    final e = DocumentHistoryEntry.fromJson({
      'timestamp': '2026-11-29T10:48:40Z',
      'action': 'update',
      'actor': {'username': 'admin'},
      'changes': {
        'title': ['Old', 'New'],
        'tags': {
          'type': 'm2m',
          'operation': 'add',
          'objects': ['Inbox', 'Tax'],
        },
      },
    });
    expect(e.actor, 'admin');
    expect(e.changes['title'], ('Old', 'New'));
    expect(e.changes['tags'], ('add', 'Inbox, Tax'));
  });
}
