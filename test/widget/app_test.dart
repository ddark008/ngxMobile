import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ngx_mobile/app/providers.dart';
import 'package:ngx_mobile/core/l10n.dart';
import 'package:ngx_mobile/domain/models/app_settings.dart';
import 'package:ngx_mobile/domain/models/sso.dart';
import 'package:ngx_mobile/features/documents/document_detail_page.dart';
import 'package:ngx_mobile/features/documents/documents_page.dart';
import 'package:ngx_mobile/features/lock/app_lock_controller.dart';
import 'package:ngx_mobile/features/lock/lock_screen.dart';
import 'package:ngx_mobile/features/settings/profile_switcher.dart';
import 'package:ngx_mobile/features/settings/security_settings_page.dart';
import 'package:ngx_mobile/features/upload/upload_page.dart';
import 'package:ngx_mobile/shared/widgets/states.dart';

import '../helpers/app_harness.dart';

void main() {
  group('Onboarding', () {
    testWidgets('shows setup and client certificate options in Russian', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('ru', 'RU')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final app = AppHarness(tester);
      await app.start(loggedIn: false);
      expect(find.text('Подключение к Paperless-ngx'), findsOneWidget);

      await tester.ensureVisible(find.text('Сертификаты'));
      await app.tap(find.text('Сертификаты'));
      final certificate = find.text('Клиентский сертификат (mTLS)');
      await tester.ensureVisible(certificate);
      await app.tap(certificate);
      expect(find.text('Импортировать файл'), findsOneWidget);
      expect(find.text('Из хранилища сертификатов Android'), findsOneWidget);
    });

    testWidgets('validates input and warns about HTTP', (tester) async {
      final app = AppHarness(tester);
      await app.start(loggedIn: false);
      expect(find.text('Connect to Paperless-ngx'), findsOneWidget);

      await tester.ensureVisible(find.text('Connect'));
      await app.tap(find.text('Connect'));
      expect(find.text('This field is required'), findsWidgets);

      await tester.enterText(find.byType(TextFormField).first, 'http://192.168.1.5:8000');
      await app.settle();
      expect(find.textContaining('Unencrypted connection'), findsOneWidget);

      await app.tap(find.text('API token'));
      expect(find.textContaining('API Auth Token'), findsOneWidget);
    });
  });

  group('Introduction', () {
    testWidgets('is shown on the first start and leads to the server setup', (tester) async {
      final app = AppHarness(tester);
      await app.start(loggedIn: false, onboardingDone: false);
      expect(find.text('Your documents, always at hand'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await app.tap(find.text('Next'));
      }
      expect(find.text('Private and secure'), findsOneWidget);
      await app.tap(find.text('Get started'));
      expect(find.text('Connect to Paperless-ngx'), findsOneWidget);
      expect(app.container.read(settingsProvider).onboardingDone, isTrue);
    });

    testWidgets('can be skipped', (tester) async {
      final app = AppHarness(tester);
      await app.start(loggedIn: false, onboardingDone: false);
      await app.tap(find.text('Skip'));
      expect(find.text('Connect to Paperless-ngx'), findsOneWidget);
    });

    testWidgets('is not shown when a server is already connected', (tester) async {
      final app = AppHarness(tester);
      await app.start(onboardingDone: false);
      expect(find.text('Your documents, always at hand'), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });

  group('Dashboard', () {
    testWidgets('the + button offers scanner, receipt, file upload and letter', (tester) async {
      final app = AppHarness(tester);
      await app.start();
      await app.tap(find.byTooltip('Add document'));
      expect(find.text('Add document'), findsWidgets);
      for (final option in ['Scanner', 'Scan receipt', 'Upload file', 'Write letter']) {
        expect(find.text(option), findsOneWidget, reason: option);
      }
      await app.tap(find.text('Upload file'));
      expect(find.text('Add document'), findsNothing, reason: 'sheet closed');
      expect(find.byType(UploadPage), findsOneWidget);
    });

    testWidgets('inbox card shows the inbox count and opens the inbox', (tester) async {
      final app = AppHarness(tester);
      await app.start();
      final inbox = app.container.read(statisticsProvider).value!.documentsInbox!;
      expect(find.text('$inbox'), findsWidgets);
      await app.tap(find.textContaining('waiting for you'));
      final page = tester.widget<DocumentsPage>(find.byType(DocumentsPage));
      expect(page.initialFilter?.inboxOnly, isTrue);
    });
  });

  group('Single sign-on', () {
    testWidgets('shows the provider buttons when the server offers SSO', (tester) async {
      final app = AppHarness(tester);
      await app.start(
        loggedIn: false,
        overrides: [
          ssoDiscoveryProvider.overrideWithValue(
            (_, _) async => const LoginOptions(
              ssoProviders: [SsoProvider(type: 'oidc', id: 'dex', name: 'Dex SSO')],
            ),
          ),
        ],
      );
      expect(find.textContaining('Sign in with'), findsNothing);
      await tester.enterText(find.byType(TextFormField).first, 'https://paperless.example.com');
      await tester.pump(const Duration(seconds: 1));
      await app.settle();
      expect(find.text('Single sign-on available'), findsOneWidget);
      expect(find.text('Sign in with Dex SSO'), findsOneWidget);
      expect(find.text('Password'), findsWidgets, reason: 'password login stays available');
    });

    testWidgets('SSO-only servers hide the password option', (tester) async {
      final app = AppHarness(tester);
      await app.start(
        loggedIn: false,
        overrides: [
          ssoDiscoveryProvider.overrideWithValue(
            (_, _) async => const LoginOptions(
              ssoProviders: [SsoProvider(type: 'oidc', id: 'sso', name: 'Company SSO')],
              passwordLoginEnabled: false,
            ),
          ),
        ],
      );
      await tester.enterText(find.byType(TextFormField).first, 'https://paperless.example.com');
      await tester.pump(const Duration(seconds: 1));
      await app.settle();
      expect(find.text('Sign in with Company SSO'), findsOneWidget);
      expect(find.textContaining('only allows single sign-on'), findsOneWidget);
      expect(find.widgetWithText(ButtonSegment<Object?>, 'Password'), findsNothing);
      expect(find.text('API token'), findsWidgets);
    });

    testWidgets('no SSO card for a regular server', (tester) async {
      final app = AppHarness(tester);
      await app.start(
        loggedIn: false,
        overrides: [ssoDiscoveryProvider.overrideWithValue((_, _) async => const LoginOptions())],
      );
      await tester.enterText(find.byType(TextFormField).first, 'https://paperless.example.com');
      await tester.pump(const Duration(seconds: 1));
      await app.settle();
      expect(find.text('Single sign-on available'), findsNothing);
    });
  });

  group('Navigation', () {
    testWidgets('bottom navigation on phones', (tester) async {
      final app = AppHarness(tester);
      await app.start();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.textContaining('waiting for you'), findsOneWidget);

      await app.tap(find.text('Documents').last);
      expect(find.text('Electricity bill October'), findsOneWidget);
      await app.tap(find.text('Favorites').last);
      expect(find.text('No favorites yet'), findsOneWidget);
      await app.tap(find.text('More').last);
      expect(find.text('Correspondents'), findsOneWidget);
    });

    testWidgets('labels stay on one line with a large system font on narrow phones', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = AppHarness(tester);
      await app.start(size: const Size(560, 720));
      await tester.runAsync(
        () => app.container.read(settingsProvider.notifier).update((s) => s.copyWith(localeCode: 'de')),
      );
      await app.settle();
      double labelHeight(String label) =>
          tester.getSize(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)).first).height;
      final single = labelHeight('Start');
      for (final label in ['Dokumente', 'Suche', 'Favoriten', 'Mehr']) {
        expect(labelHeight(label), single, reason: '"$label" wraps');
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('bottom navigation bar does not include the status bar inset', (tester) async {
      // AppHarness uses a device pixel ratio of 2.625: 40 dp top, 24 dp bottom.
      tester.view.padding = const FakeViewPadding(top: 105, bottom: 63);
      addTearDown(tester.view.resetPadding);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = AppHarness(tester);
      await app.start();
      // Theme height 72 plus the bottom inset, nothing on top.
      expect(tester.getSize(find.byType(NavigationBar)).height, 72 + 24);
    });

    testWidgets('floating navigation bar (Appearance setting)', (tester) async {
      final app = AppHarness(tester);
      await app.start(settings: const AppSettings(dynamicColor: false, autoSync: false, floatingNavBar: true));
      final bar = find.byKey(const ValueKey('floating-navigation-bar'));
      expect(bar, findsOneWidget);
      final rect = tester.getRect(bar);
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(rect.left, greaterThan(0), reason: 'inset from the screen edges');
      expect(rect.bottom, lessThan(screen.height), reason: 'floats above the bottom edge');
      expect(rect.height, 68);
      // Floating action buttons stay above the floating bar.
      await app.tap(find.text('Documents').last);
      final fab = tester.getRect(find.byType(FloatingActionButton).last);
      expect(fab.bottom, lessThanOrEqualTo(tester.getRect(bar).top));
      await app.tap(find.text('More').last);
      expect(find.text('Correspondents'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Off again: the regular, full-width bar.
      await tester.runAsync(
        () => app.container.read(settingsProvider.notifier).update((s) => s.copyWith(floatingNavBar: false)),
      );
      await app.settle();
      expect(bar, findsNothing);
      expect(tester.getRect(find.byType(NavigationBar)).width, screen.width);
    });

    testWidgets('dashboard shows the server name in one row with settings and profile', (tester) async {
      final app = AppHarness(tester);
      await app.start();
      final title = tester.getCenter(find.text(app.session!.profile.name).first);
      final settings = tester.getCenter(find.byTooltip('Settings').first);
      expect((title.dy - settings.dy).abs(), lessThan(4));
    });

    testWidgets('navigation rail on tablets', (tester) async {
      final app = AppHarness(tester);
      await app.start(size: const Size(1280, 800));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byTooltip('Upload'), findsOneWidget);
    });
  });

  group('Documents', () {
    testWidgets('list shows documents with labels; selection mode and bulk actions', (tester) async {
      final app = AppHarness(tester);
      await app.start(
        settings: const AppSettings(dynamicColor: false, autoSync: false, startPage: StartPage.documents),
      );
      expect(find.text('3 documents'), findsOneWidget);
      expect(find.text('Car insurance 2027'), findsOneWidget);
      expect(find.text('Invoice'), findsWidgets, reason: 'tag pill');

      await tester.longPress(find.text('Car insurance 2027'));
      await app.settle();
      expect(find.text('1 selected'), findsOneWidget);
      await app.tap(find.text('Electricity bill October'));
      expect(find.text('2 selected'), findsOneWidget);
      await app.tap(find.byTooltip('Clear selection'));
      expect(find.textContaining('selected'), findsNothing);
    });

    testWidgets('inbox filter chip filters on the server', (tester) async {
      final app = AppHarness(tester);
      await app.start(
        settings: const AppSettings(dynamicColor: false, autoSync: false, startPage: StartPage.documents),
      );
      await app.tap(find.widgetWithText(FilterChip, 'Inbox'));
      expect(find.text('2 documents'), findsOneWidget);
      expect(find.text('Tax assessment 2025'), findsNothing);
      expect(app.mock.requests.last.query['is_in_inbox'], 'true');
    });

    testWidgets('detail page shows metadata, tabs and favorite toggle', (tester) async {
      final app = AppHarness(tester);
      await app.start(
        settings: const AppSettings(dynamicColor: false, autoSync: false, startPage: StartPage.documents),
      );
      await app.tap(find.text('Electricity bill October'));
      expect(find.byType(DocumentDetailPage), findsOneWidget);
      expect(find.text('City Utilities'), findsWidgets);
      expect(find.text('Details'), findsOneWidget);

      await app.tap(find.byTooltip('Add to favorites'));
      expect(app.container.read(favoriteIdsProvider).value, contains(app.data.electricity));

      await app.tap(find.text('Content'));
      expect(find.textContaining('248 kWh'), findsOneWidget);
    });

    testWidgets('editing a document saves through the outbox', (tester) async {
      final app = AppHarness(tester);
      await app.start(
        settings: const AppSettings(dynamicColor: false, autoSync: false, startPage: StartPage.documents),
      );
      await app.tap(find.text('Tax assessment 2025'));
      await app.tap(find.widgetWithText(FilledButton, 'Edit'));
      expect(find.text('Edit document'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'Tax assessment 2025 (checked)');
      await app.tap(find.text('Save'));
      await app.settle(20);
      expect(app.mock.documents[app.data.taxNotice]!['title'], 'Tax assessment 2025 (checked)');
      expect(find.text('Tax assessment 2025 (checked)'), findsWidgets);
    });

    testWidgets('offline: cached list stays usable and shows the offline banner', (tester) async {
      final app = AppHarness(tester);
      await app.start(
        settings: const AppSettings(dynamicColor: false, autoSync: false, startPage: StartPage.documents),
      );
      expect(find.text('3 documents'), findsOneWidget);
      app.mock.offline = true;
      await tester.fling(find.byType(CustomScrollView).first, const Offset(0, 400), 1000);
      await app.settle(20);
      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.text('Car insurance 2027'), findsOneWidget);
    });
  });

  group('Search', () {
    testWidgets('full-text search shows highlighted results and history', (tester) async {
      final app = AppHarness(tester);
      await app.start(settings: const AppSettings(dynamicColor: false, autoSync: false, startPage: StartPage.search));
      expect(find.text('Search tips'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'refund');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await app.settle(20);
      expect(find.text('Tax assessment 2025'), findsOneWidget);
      expect(app.mock.requests.any((r) => r.query['query'] == 'refund'), isTrue);
      await app.tap(find.byTooltip('Clear'));
      expect(find.text('Recent searches'), findsOneWidget);
      expect(find.text('refund'), findsOneWidget);
    });
  });

  group('Settings', () {
    testWidgets('switches to Russian and back to the system language', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final app = AppHarness(tester);
      await app.start();
      await app.tap(find.byTooltip('Settings').first);
      await app.tap(find.text('General'));
      await app.tap(find.text('Language'));
      await app.tap(find.text('Русский'));
      expect(app.container.read(settingsProvider).localeCode, 'ru');
      expect(find.text('Основные'), findsWidgets);

      await app.tap(find.text('Язык'));
      await app.tap(find.text('Как в системе'));
      expect(app.container.read(settingsProvider).localeCode, isNull);
      expect(find.text('General'), findsWidgets);
    });

    testWidgets('shows document, search, scan and upload actions in Russian', (tester) async {
      final app = AppHarness(tester);
      await app.start(settings: const AppSettings(dynamicColor: false, autoSync: false, localeCode: 'ru'));

      await app.tap(find.text('Документы').last);
      expect(find.text('Electricity bill October'), findsOneWidget);
      await app.tap(find.text('Поиск').last);
      expect(find.text('Подсказки по поиску'), findsOneWidget);
      await app.tap(find.text('Главная').last);

      await app.tap(find.byTooltip('Добавить документ'));
      expect(find.text('Сканер'), findsOneWidget);
      await app.tap(find.text('Загрузить файл'));
      expect(find.byType(UploadPage), findsOneWidget);
      expect(find.text('Файлы'), findsWidgets);
    });

    testWidgets('theme, language and dialogs', (tester) async {
      final app = AppHarness(tester);
      await app.start();
      await tester.runAsync(
        () => app.container.read(settingsProvider.notifier).update((s) => s.copyWith(themeMode: AppThemeMode.dark)),
      );
      await app.settle();
      expect(Theme.of(tester.element(find.byType(Scaffold).first)).brightness, Brightness.dark);

      await tester.runAsync(
        () => app.container.read(settingsProvider.notifier).update((s) => s.copyWith(localeCode: 'de')),
      );
      await app.settle();
      expect(find.text('Dokumente'), findsWidgets);
      expect(find.text('Suche'), findsWidgets);
      expect(find.text('Favoriten'), findsWidgets);
    });

    testWidgets('settings pages render', (tester) async {
      final app = AppHarness(tester);
      await app.start();
      await app.tap(find.byTooltip('Settings').first);
      for (final page in ['Security', 'Appearance', 'Sync & offline', 'Notifications', 'General', 'About ngxMobile']) {
        await app.tap(find.text(page));
        expect(find.byType(AppBar), findsWidgets, reason: page);
        await tester.pageBack();
        await app.settle();
      }
    });

    testWidgets('file picker switch, changelog and recommendation', (tester) async {
      final app = AppHarness(tester);
      await app.start();
      await app.tap(find.byTooltip('Settings').first);
      await app.tap(find.text('General'));
      expect(find.text('Show in file picker'), findsOneWidget);
      expect(app.container.read(settingsProvider).showInFilePicker, isTrue, reason: 'enabled by default');
      await app.tap(find.text('Show in file picker'));
      expect(app.container.read(settingsProvider).showInFilePicker, isFalse);
      await tester.pageBack();
      await app.settle();

      await tester.scrollUntilVisible(find.text('Recommend ngxMobile'), 300, scrollable: find.byType(Scrollable).last);
      await app.settle();
      expect(find.text('Recommend ngxMobile'), findsOneWidget);
      await app.tap(find.text("What's new"));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await app.settle();
      // The first card is the newest version (or "Upcoming" between releases).
      expect(find.byType(Card), findsWidgets);
      await tester.scrollUntilVisible(find.text('Version 1.0.0'), 400, scrollable: find.byType(Scrollable).last);
      await app.settle();
      expect(find.text('Version 1.0.0'), findsOneWidget);
      expect(find.text('Installed'), findsOneWidget, reason: 'the harness runs as version 1.0.0');
    });

    testWidgets('letters, receipts and ASN are reachable from More', (tester) async {
      final app = AppHarness(tester);
      await app.start();
      await app.tap(find.text('More').last);
      expect(find.text('Tools'), findsOneWidget);
      expect(find.text('Scan receipt'), findsOneWidget);
      expect(find.text('Scan ASN sticker'), findsOneWidget);
      await app.tap(find.text('Letters').first);
      expect(find.text('No letters yet'), findsOneWidget);
      await app.tap(find.text('New letter'));
      expect(find.text('Sender'), findsWidgets);
      expect(find.text('Recipient'), findsWidgets);
      expect(find.text('File in Paperless'), findsOneWidget);
    });

    testWidgets('server profile certificates page', (tester) async {
      final app = AppHarness(tester);
      await app.start();
      await app.tap(find.byTooltip('Settings').first);
      await app.tap(find.byType(ProfileAvatar).first);
      await app.tap(find.text('Certificates'));
      expect(find.text('Client certificate (mTLS)'), findsWidgets);
      expect(find.text('Own CA certificate'), findsWidgets);
      expect(find.text('Trusted server certificates'), findsWidgets);
    });

    testWidgets('PIN dialog validates input', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: PinSetupDialog()),
        ),
      );
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '1111');
      await tester.enterText(fields.at(1), '1111');
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('This PIN is too easy to guess.'), findsOneWidget);
      await tester.enterText(fields.at(0), '4729');
      await tester.enterText(fields.at(1), '4728');
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('The PINs do not match.'), findsOneWidget);
    });
  });

  test('Russian counts use one, few and many, including teens and larger numbers', () {
    final l = lookupAppLocalizations(const Locale('ru'));
    expect(l.documentCount(0), 'Нет документов');
    expect(l.documentCount(1), '1 документ');
    expect(l.documentCount(2), '2 документа');
    expect(l.documentCount(5), '5 документов');
    expect(l.documentCount(11), '11 документов');
    expect(l.documentCount(21), '21 документ');
    expect(l.deleteDocumentsMessage(21), 'В корзину на сервере будет перемещён 21 документ.');
    expect(l.uploadFiles(22), 'Загрузить 22 файла');
    expect(l.pageCount(25), '25 страниц');
  });

  group('App lock', () {
    testWidgets('wrong PIN is rejected, correct PIN unlocks', (tester) async {
      final app = AppHarness(tester);
      await app.start(settings: const AppSettings(dynamicColor: false, autoSync: false, lockEnabled: true));
      await tester.runAsync(() => app.container.read(appLockServiceProvider).setPin('4729'));
      app.container.read(appLockProvider.notifier).lock();
      await app.settle();
      expect(find.byType(LockScreen), findsOneWidget);

      Future<void> enter(String pin) async {
        for (final d in pin.split('')) {
          await tester.tap(find.descendant(of: find.byType(LockScreen), matching: find.text(d)));
          await tester.pump();
        }
        await tester.tap(find.bySemanticsLabel('Unlock'));
        await app.settle(30);
      }

      await enter('1111');
      expect(find.text('Wrong PIN'), findsOneWidget);
      await enter('4729');
      expect(find.byType(LockScreen), findsNothing);
    });
  });
}
