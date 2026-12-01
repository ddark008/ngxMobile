import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/app/providers.dart';
import 'package:ngx_mobile/app/router.dart';
import 'package:ngx_mobile/features/documents/documents_page.dart';
import 'package:ngx_mobile/services/inbox_widget.dart';

import '../helpers/app_harness.dart';

void main() {
  const channel = MethodChannel('home_widget');
  late Map<String, Object?> saved;
  late List<Map<Object?, Object?>> redraws;

  setUp(() {
    saved = {};
    redraws = [];
    InboxWidget.supportedOverride = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments as Map<Object?, Object?>?;
      switch (call.method) {
        case 'saveWidgetData':
          saved[args!['id']! as String] = args['data'];
        case 'updateWidget':
          redraws.add(args!);
      }
      return true;
    });
  });

  tearDown(() {
    InboxWidget.supportedOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  testWidgets('the app writes the inbox count for the home screen widget', (tester) async {
    final app = AppHarness(tester);
    await app.start();
    final inbox = app.container.read(statisticsProvider).value!.documentsInbox;
    expect(inbox, greaterThan(0), reason: 'fixtures contain inbox documents');
    expect(saved[InboxWidget.keyCount], inbox);
    expect(saved[InboxWidget.keyProfile], app.session!.profile.name);
    expect(saved[InboxWidget.keyHidden], isFalse);
    expect(redraws.last['qualifiedAndroidName'], InboxWidget.providerName);

    // With the app lock the widget hides the count.
    await tester.runAsync(
      () => app.container.read(settingsProvider.notifier).update((s) => s.copyWith(lockEnabled: true)),
    );
    await app.settle();
    expect(saved[InboxWidget.keyHidden], isTrue);
  });

  testWidgets('ngxmobile://app/documents?inbox=1 opens the inbox', (tester) async {
    final app = AppHarness(tester);
    await app.start();
    app.container.read(routerProvider).go('${Routes.documents}?inbox=1');
    await app.settle();
    final page = tester.widget<DocumentsPage>(find.byType(DocumentsPage));
    expect(page.initialFilter?.inboxOnly, isTrue);
  });
}
