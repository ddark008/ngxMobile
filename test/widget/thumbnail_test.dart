import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ngx_mobile/app/providers.dart';
import 'package:ngx_mobile/domain/models/document.dart';
import 'package:ngx_mobile/shared/widgets/document_thumbnail.dart';

import '../helpers/fixtures.dart';
import '../helpers/mock_paperless.dart';

void main() {
  testWidgets('DocumentThumbnail shows the server thumbnail', (tester) async {
    final mock = MockPaperless();
    final data = SampleData(mock);
    final db = memoryDatabase();
    addTearDown(db.close);
    final dir = Directory.systemTemp.createTempSync('ngx_thumb');
    final session = await tester.runAsync(() => mockSession(mock, db, dir: dir));
    // Provider futures must run in a real async zone (file IO).
    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            storageDirProvider.overrideWithValue(dir),
            sessionProvider.overrideWithBuild((ref, notifier) => session),
          ],
          child: MaterialApp(
            home: DocumentThumbnail(
              document: PaperlessDocument(id: data.policy, title: 'x'),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
  });
}
