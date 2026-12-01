import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ngx_mobile/app/app.dart';
import 'package:ngx_mobile/app/providers.dart';
import 'package:ngx_mobile/data/db/app_database.dart';
import 'package:ngx_mobile/domain/models/app_settings.dart';
import 'package:ngx_mobile/services/profile_session.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fixtures.dart';
import 'mock_paperless.dart';

/// Runs the complete app (router, theme, providers) against the in-process
/// Paperless mock. Database and file IO need real async execution, so all
/// pumping goes through [settle].
class AppHarness {
  AppHarness(this.tester);

  final WidgetTester tester;
  final mock = MockPaperless();
  late final SampleData data = SampleData(mock);
  late final AppDatabase db;
  late final Directory dir;
  ProfileSession? session;

  Future<void> start({
    bool loggedIn = true,
    AppSettings settings = const AppSettings(dynamicColor: false, autoSync: false),
    Size size = const Size(412, 915),
    List<Override> overrides = const [],
    bool onboardingDone = true,
  }) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    FlutterSecureStorage.setMockInitialValues({});
    tester.view.physicalSize = size * 2.625;
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    data; // populate the mock
    await tester.runAsync(() async {
      db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
      dir = await Directory.systemTemp.createTemp('ngx_app');
      if (loggedIn) session = await mockSession(mock, db, dir: dir);
    });
    addTearDown(() async {
      await tester.runAsync(() async {
        await db.close();
        if (dir.existsSync()) await dir.delete(recursive: true);
      });
    });
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          databaseProvider.overrideWithValue(db),
          storageDirProvider.overrideWithValue(dir),
          initialSettingsProvider.overrideWithValue(
            settings.copyWith(autoUpdateCheck: false, onboardingDone: onboardingDone),
          ),
          appVersionProvider.overrideWithValue('1.0.0'),
          shareIntakeEnabledProvider.overrideWithValue(false),
          connectivityProvider.overrideWith(
            (ref) => Stream.value(const ConnectivityStatus(hasNetwork: true, isMetered: false)),
          ),
          if (session != null) sessionProvider.overrideWithBuild((ref, notifier) => session),
          ...overrides,
        ],
        child: const NgxMobileApp(),
      ),
    );
    await settle();
  }

  /// Pumps frames while letting real IO (database, files) complete.
  Future<void> settle([int rounds = 12]) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> tap(Finder finder) async {
    await tester.tap(finder);
    await settle();
  }

  ProviderContainer get container => ProviderScope.containerOf(tester.element(find.byType(NgxMobileApp)));
}
