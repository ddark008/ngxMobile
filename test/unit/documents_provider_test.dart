import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/data/db/app_database.dart';
import 'package:ngx_mobile/data/repositories/profile_repository.dart';
import 'package:ngx_mobile/data/repositories/secure_store.dart';
import 'package:ngx_mobile/domain/models/app_settings.dart';
import 'package:ngx_mobile/domain/models/label.dart';
import 'package:ngx_mobile/services/documents_provider_host.dart';
import 'package:ngx_mobile/services/profile_session.dart';

import '../helpers/fixtures.dart';
import '../helpers/mock_paperless.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProviderId', () {
    test('parses and prints every kind', () {
      for (final id in [
        const ProviderId.root(3),
        const ProviderId.folder(3, ProviderFolder.favorites),
        const ProviderId.label(3, LabelKind.correspondent, 7),
        const ProviderId.document(3, 42),
      ]) {
        final parsed = ProviderId.tryParse(id.toString())!;
        expect(parsed.toString(), id.toString());
      }
      expect(ProviderId.tryParse('p3/d/42')!.documentId, 42);
      expect(ProviderId.tryParse('x1'), isNull);
      expect(ProviderId.tryParse('p1/unknown'), isNull);
      expect(ProviderId.tryParse('p1/d/abc'), isNull);
    });
  });

  group('DocumentsProviderHost', () {
    late MockPaperless mock;
    late SampleData data;
    late AppDatabase db;
    late Directory dir;
    late ProfileSession session;
    late DocumentsProviderHost host;
    var settings = const AppSettings();

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      mock = MockPaperless();
      data = SampleData(mock);
      db = memoryDatabase();
      dir = await Directory.systemTemp.createTemp('ngx_provider');
      session = await mockSession(mock, db, dir: dir);
      final profiles = ProfileRepository(db: db, secure: SecureStore());
      await SecureStore().writeToken(testProfile.id, mock.token);
      await session.labels.refresh();
      settings = const AppSettings(offlineMirror: false, localeCode: 'en');
      host = DocumentsProviderHost(
        db: db,
        profiles: profiles,
        files: session.files,
        storageDir: dir,
        loadSettings: () async => settings,
        sessionFactory: (_, _, _) => session,
      );
    });

    tearDown(() async {
      await db.close();
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    test('roots reflect the setting and the lock', () async {
      final roots = (await host.handle('roots', {}))! as Map<String, Object?>;
      expect(roots['enabled'], isTrue);
      expect(roots['lockEnabled'], isFalse);
      expect((roots['roots']! as List).single, containsPair('id', 'p1'));

      settings = settings.copyWith(showInFilePicker: false, lockEnabled: true);
      final off = (await host.handle('roots', {}))! as Map<String, Object?>;
      expect(off['enabled'], isFalse);
      expect(off['lockEnabled'], isTrue);
      expect(off['lockedMessage'], contains('locked'));
    });

    test('root lists the folders, folders list documents', () async {
      final folders = (await host.handle('children', {'documentId': 'p1'}))! as List<Map<String, Object?>>;
      expect(folders.map((f) => f['name']), containsAll(['Inbox', 'Favorites', 'All documents', 'Tags']));
      expect(folders.every((f) => f['dir'] == true), isTrue);

      final inbox = (await host.handle('children', {'documentId': 'p1/inbox'}))! as List<Map<String, Object?>>;
      expect(inbox.map((d) => d['id']), contains('p1/d/${data.electricity}'));
      expect(inbox.map((d) => d['id']), isNot(contains('p1/d/${data.taxNotice}')));
      final bill = inbox.firstWhere((d) => d['id'] == 'p1/d/${data.electricity}');
      expect(bill['name'], 'Electricity bill October.pdf');
      expect(bill['mime'], 'application/pdf');
      expect(bill['summary'], 'City Utilities');

      final tags = (await host.handle('children', {'documentId': 'p1/tags'}))! as List<Map<String, Object?>>;
      final taxFolder = tags.firstWhere((t) => t['name'] == 'Tax 2026');
      final taxDocs = (await host.handle('children', {'documentId': taxFolder['id']}))! as List<Map<String, Object?>>;
      expect(taxDocs.single['id'], 'p1/d/${data.taxNotice}');

      final folder = (await host.handle('document', {'documentId': 'p1/favorites'}))! as Map<String, Object?>;
      expect(folder['name'], 'Favorites');
    });

    test('open downloads the file, which then shows up offline', () async {
      final result = (await host.handle('open', {'documentId': 'p1/d/${data.policy}'}))! as Map<String, Object?>;
      final file = File(result['path']! as String);
      expect(file.existsSync(), isTrue);
      expect(file.lengthSync(), greaterThan(0));

      final offline = (await host.handle('children', {'documentId': 'p1/offline'}))! as List<Map<String, Object?>>;
      expect(offline.single['id'], 'p1/d/${data.policy}');
      expect(offline.single['size'], file.lengthSync());

      final doc = (await host.handle('document', {'documentId': 'p1/d/${data.policy}'}))! as Map<String, Object?>;
      expect(doc['name'], 'Car insurance 2027.pdf');
    });

    test('search and thumbnails', () async {
      final hits =
          (await host.handle('search', {'profileId': 'p1', 'query': 'insurance'}))! as List<Map<String, Object?>>;
      expect(hits.map((h) => h['id']), contains('p1/d/${data.policy}'));
      expect(await host.handle('search', {'profileId': 'p1', 'query': '  '}), isEmpty);

      final thumb = (await host.handle('thumbnail', {'documentId': 'p1/d/${data.policy}'})) as Map<String, Object?>?;
      expect(thumb, isNotNull);
      expect(File(thumb!['path']! as String).existsSync(), isTrue);
    });

    test('unknown ids and methods are reported as platform errors', () async {
      expect(host.handle('children', {'documentId': 'nope'}), throwsA(isA<PlatformException>()));
      expect(host.handle('frobnicate', {}), throwsA(isA<MissingPluginException>()));
    });
  });
}
