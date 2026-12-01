import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../core/constants.dart';
import '../core/logging/app_logger.dart';
import '../data/api/tls.dart';
import '../data/db/app_database.dart';
import '../data/repositories/file_store.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/secure_store.dart';
import '../data/repositories/settings_store.dart';
import '../data/repositories/sync_engine.dart';
import '../domain/models/app_settings.dart';
import '../domain/models/sync_models.dart';
import 'inbox_widget.dart';
import 'notification_service.dart';
import 'notification_texts.dart';
import 'profile_session.dart';

/// Identifier of the periodic task. On iOS it must be listed in
/// `BGTaskSchedulerPermittedIdentifiers` (Info.plist) and registered in
/// `AppDelegate.swift`.
const backgroundTaskId = 'io.github.ngxmobile.refresh';

/// Entry point for background execution (separate isolate).
@pragma('vm:entry-point')
void backgroundCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await BackgroundRunner.run();
      return true;
    } catch (e, st) {
      AppLogger.error('Background', 'Task failed', e, st);
      // Returning false asks the OS to retry with backoff.
      return false;
    }
  });
}

/// Registers or cancels the periodic background task according to the
/// settings.
///
/// The OS decides when the task actually runs: Android WorkManager
/// guarantees at most a 15-minute granularity and defers work in Doze /
/// battery saver; iOS schedules `BGAppRefreshTask`s at its own discretion
/// (typically a few times per day, depending on usage). Notifications are
/// therefore *not* real-time.
abstract final class BackgroundScheduler {
  static bool get supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> initialize() async {
    if (!supported) return;
    await Workmanager().initialize(backgroundCallbackDispatcher);
  }

  static Duration intervalFor(AppSettings s) {
    final minutes = [
      if (s.autoSync) s.syncIntervalMinutes,
      if (s.notifyNewDocuments) s.checkIntervalMinutes,
    ].fold<int>(24 * 60, (a, b) => b < a ? b : a);
    final interval = Duration(minutes: minutes);
    return interval < AppConstants.minBackgroundInterval ? AppConstants.minBackgroundInterval : interval;
  }

  static Future<void> configure(AppSettings settings) async {
    if (!supported) return;
    try {
      if (!settings.anyBackgroundWork) {
        await Workmanager().cancelByUniqueName(backgroundTaskId);
        AppLogger.info('Background', 'Periodic task cancelled');
        return;
      }
      final interval = intervalFor(settings);
      await Workmanager().registerPeriodicTask(
        backgroundTaskId,
        backgroundTaskId,
        frequency: interval,
        constraints: Constraints(
          networkType: settings.wifiOnly ? NetworkType.unmetered : NetworkType.connected,
          requiresBatteryNotLow: true,
        ),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      );
      AppLogger.info('Background', 'Periodic task every ${interval.inMinutes} min');
    } catch (e) {
      AppLogger.warning('Background', 'Scheduling failed', e);
    }
  }
}

/// The work performed by a background run, for every configured profile:
/// push edits, sync (if enabled), process uploads and check for new
/// documents (if enabled).
abstract final class BackgroundRunner {
  static Future<void> run({AppDatabase? database}) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    final settings = await SettingsStore(SharedPreferencesAsync()).load();
    if (!settings.anyBackgroundWork) return;

    final supportDir = await getApplicationSupportDirectory();
    TlsTunnelInfo.supportDir = supportDir;
    final db = database ?? AppDatabase();
    final notifications = NotificationService();
    await notifications.initialize();
    final texts = notificationTextsFor(settings.localeCode ?? PlatformDispatcher.instance.locale.languageCode);
    final activeProfileId = await SettingsStore(SharedPreferencesAsync()).activeProfileId();
    final secure = SecureStore();
    final profiles = ProfileRepository(db: db, secure: secure);
    final files = FileStore(
      db: db,
      rootDir: supportDir,
      databasePath: p.join(supportDir.path, '${AppDatabase.databaseName}.sqlite'),
    );

    try {
      for (final profile in await profiles.all()) {
        final token = await profiles.token(profile.id);
        if (token == null) continue;
        final session = ProfileSession.create(
          db: db,
          profile: profile,
          token: token,
          tls: await profiles.tls(profile.id),
          files: files,
          storageDir: supportDir,
          onUploadFinished: settings.notifyUploads
              ? (job) => notifications.showUploadResult(
                  profileId: profile.id,
                  jobId: job.id,
                  success: job.state == UploadState.done,
                  body: job.state == UploadState.done ? job.fileName : (job.error ?? job.fileName),
                  documentId: job.documentId,
                  texts: texts.texts,
                )
              : null,
        );
        try {
          if (settings.autoSync) {
            final report = await session.sync.syncAll(
              SyncOptions(
                mirror: settings.offlineMirror,
                withContent: settings.offlineContent,
                autoOfflineFavorites: settings.autoOfflineFavorites,
                offlineAll: settings.offlineAllDocuments,
                cacheLimitBytes: settings.cacheLimitMb * 1024 * 1024,
              ),
            );
            final error = report.error;
            if (error != null && !error.isConnectivityProblem && settings.notifySyncErrors) {
              await notifications.showSyncError(body: texts.syncErrorBody(error.kind.name), texts: texts.texts);
            }
          } else {
            await session.sync.pushPending();
          }
          await session.uploads.process();
          if (settings.notifyNewDocuments) {
            final fresh = await session.newDocuments.check();
            await notifications.showNewDocuments(
              profileId: profile.id,
              documents: [for (final d in fresh) (d.id, d.title)],
              texts: texts.texts,
              preview: settings.notificationPreview,
              sound: settings.notificationSound,
            );
          }
          if (profile.id == activeProfileId) {
            final stats = await session.api.getStatistics();
            await InboxWidget.update(
              inbox: stats.documentsInbox ?? 0,
              profile: profile.name,
              hidden: settings.lockEnabled,
            );
          }
        } catch (e) {
          AppLogger.warning('Background', 'Profile ${profile.id} failed', e);
        } finally {
          session.dispose();
        }
      }
    } finally {
      if (database == null) await db.close();
      // Temporary files from the previous foreground session.
      final tmp = Directory(p.join(supportDir.path, 'share'));
      if (tmp.existsSync()) {
        try {
          await tmp.delete(recursive: true);
        } on FileSystemException catch (_) {}
      }
    }
  }
}
