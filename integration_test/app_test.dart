import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ngx_mobile/app/app.dart';
import 'package:ngx_mobile/app/providers.dart';
import 'package:ngx_mobile/data/repositories/sync_engine.dart';
import 'package:ngx_mobile/domain/models/app_settings.dart';
import 'package:ngx_mobile/main.dart' as app;

/// End-to-end test of the real app against a real Paperless-ngx server.
///
/// ```
/// flutter drive --driver=test_driver/integration_test.dart \
///   --target=integration_test/app_test.dart \
///   --dart-define=PAPERLESS_URL=http://10.0.2.2:8000 \
///   --dart-define=PAPERLESS_USER=admin --dart-define=PAPERLESS_PASSWORD=admin
/// ```
///
/// The server must contain at least one document. With SCREENSHOTS=true the
/// test also captures the README screenshots.
const _url = String.fromEnvironment('PAPERLESS_URL', defaultValue: 'http://10.0.2.2:8000');
const _user = String.fromEnvironment('PAPERLESS_USER', defaultValue: '');
const _password = String.fromEnvironment('PAPERLESS_PASSWORD', defaultValue: '');
const _screenshots = bool.fromEnvironment('SCREENSHOTS');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester tester, [int seconds = 2]) async {
    for (var i = 0; i < seconds * 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> waitFor(WidgetTester tester, Finder finder, {int seconds = 120}) async {
    for (var i = 0; i < seconds * 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
      if (finder.evaluate().isNotEmpty) return;
    }
    throw TestFailure('Timed out waiting for $finder');
  }

  /// Screenshots are taken by the host (tool/screenshots.sh watches logcat
  /// for this marker and runs `adb screencap`), which captures the real
  /// device screen including system bars.
  Future<void> shot(WidgetTester tester, String name) async {
    if (!_screenshots) return;
    await settle(tester, 2);
    debugPrint('NGX_SCREENSHOT:$name');
    await settle(tester, 3);
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(NgxMobileApp)));

  testWidgets('connect, browse, search, edit, offline, settings', (tester) async {
    await tester.pumpWidget(await app.bootstrap());
    await settle(tester, 3);

    // ---- Onboarding --------------------------------------------------------
    if (find.text('Connect to Paperless-ngx').evaluate().isNotEmpty) {
      await container(tester).read(settingsProvider.notifier).update((s) => s.copyWith(dynamicColor: false));
      await settle(tester);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), _url);
      await tester.enterText(fields.at(1), _user);
      await tester.enterText(fields.at(2), _password);
      await tester.enterText(fields.at(3), 'Home archive');
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
      await shot(tester, '01_login');
      await tester.tap(find.text('Connect'));
      await waitFor(tester, find.text('Search documents'));
    }
    final c = container(tester);
    expect(c.read(sessionProvider), isNotNull);

    // ---- Dashboard ---------------------------------------------------------
    await settle(tester, 6);
    expect(find.text('Inbox'), findsWidgets);
    await shot(tester, '02_dashboard_light');

    // ---- Document list -----------------------------------------------------
    await tester.tap(find.text('Documents').last);
    await waitFor(tester, find.textContaining('documents'));
    await settle(tester, 4);
    await shot(tester, '03_documents');

    // Multi-select
    final firstTile = find.textContaining('Stromrechnung');
    if (firstTile.evaluate().isNotEmpty) {
      await tester.longPress(firstTile.first);
      await settle(tester);
      expect(find.text('1 selected'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear selection'));
      await settle(tester);
    }

    // ---- Detail ------------------------------------------------------------
    final title = find.textContaining('Kfz-Versicherung');
    await tester.tap(find.textContaining('Kfz-Versicherung').first);
    await waitFor(tester, find.text('Details'));
    await settle(tester, 4);
    expect(title, findsWidgets);
    await tester.tap(find.byTooltip('Add to favorites'));
    await settle(tester, 2);
    await shot(tester, '04_document_detail');

    // ---- Viewer ------------------------------------------------------------
    await tester.tap(find.text('Open').first);
    await waitFor(tester, find.textContaining('Page 1 of'));
    await settle(tester, 4);
    await shot(tester, '05_pdf_viewer');
    await tester.pageBack();
    await settle(tester, 2);

    // ---- Edit --------------------------------------------------------------
    await tester.tap(find.text('Edit').first);
    await waitFor(tester, find.text('Edit document'));
    final titleField = find.byType(TextFormField).first;
    await tester.enterText(titleField, 'Kfz-Versicherung Beitragsrechnung 2027 (geprüft)');
    await tester.tap(find.text('Save'));
    await settle(tester, 4);
    expect(find.textContaining('(geprüft)'), findsWidgets);
    await tester.pageBack();
    await settle(tester, 2);

    // ---- Search ------------------------------------------------------------
    await tester.tap(find.text('Search').last);
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Rechnung');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await waitFor(tester, find.textContaining('documents'));
    await settle(tester, 3);
    await shot(tester, '06_search');

    // ---- Settings & dark mode ----------------------------------------------
    await tester.tap(find.text('More').last);
    await settle(tester);
    await tester.tap(find.text('Settings'));
    await settle(tester, 2);
    await shot(tester, '07_settings');
    await tester.pageBack();
    await settle(tester, 2);

    await c.read(settingsProvider.notifier).update((s) => s.copyWith(themeMode: AppThemeMode.dark));
    await tester.tap(find.text('Home').last);
    await settle(tester, 3);
    await shot(tester, '08_dashboard_dark');
    await tester.tap(find.text('Documents').last);
    await settle(tester, 3);
    await shot(tester, '09_documents_dark');

    // ---- Sync --------------------------------------------------------------
    final report = await c.read(sessionProvider)!.sync.syncAll(const SyncOptions());
    expect(report.ok, isTrue, reason: '${report.error}');
    expect(await c.read(sessionProvider)!.documents.cachedCount(), greaterThan(0));

    await c.read(settingsProvider.notifier).update((s) => s.copyWith(themeMode: AppThemeMode.system));
    await settle(tester);
  });
}
