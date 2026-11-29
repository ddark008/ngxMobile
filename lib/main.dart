import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/logging/app_logger.dart';
import 'data/db/app_database.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/secure_store.dart';
import 'data/repositories/settings_store.dart';
import 'services/background_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    AppLogger.error('Flutter', details.exceptionAsString(), null, details.stack);
    if (kDebugMode) FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Uncaught', 'Unhandled error', error, stack);
    return true;
  };

  runApp(await bootstrap());
}

/// Initialises storage and services and returns the root widget. Separate
/// from [main] so integration tests can start the real app without
/// replacing the test framework's error handlers.
Future<Widget> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final supportDir = await getApplicationSupportDirectory();
  final prefs = SharedPreferencesAsync();
  final settingsStore = SettingsStore(prefs);
  final settings = await settingsStore.load();
  final db = AppDatabase();
  final secure = SecureStore();
  final notifications = NotificationService();
  await notifications.initialize();
  final packageInfo = await PackageInfo.fromPlatform();
  await BackgroundScheduler.initialize();

  // Restore the last active profile.
  final profiles = ProfileRepository(db: db, secure: secure);
  final all = await profiles.all();
  final activeId = await settingsStore.activeProfileId();
  final active = all.where((pr) => pr.id == activeId).firstOrNull ?? all.firstOrNull;
  final token = active == null ? null : await profiles.token(active.id);

  return ProviderScope(
    // Failed providers surface their error in the UI instead of retrying
    // silently in a loop (Riverpod 3 default).
    retry: (retryCount, error) => null,
    overrides: [
      databaseProvider.overrideWithValue(db),
      storageDirProvider.overrideWithValue(supportDir),
      databasePathProvider.overrideWithValue(p.join(supportDir.path, '${AppDatabase.databaseName}.sqlite')),
      prefsProvider.overrideWithValue(prefs),
      secureStoreProvider.overrideWithValue(secure),
      notificationServiceProvider.overrideWithValue(notifications),
      initialSettingsProvider.overrideWithValue(settings),
      appVersionProvider.overrideWithValue(packageInfo.version),
      if (active != null && token != null) initialCredentialsProvider.overrideWithValue((active, token)),
    ],
    child: NgxMobileApp(launchPayload: await notifications.launchPayload()),
  );
}
