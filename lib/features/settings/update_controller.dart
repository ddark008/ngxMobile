import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';
import '../../services/notification_texts.dart';
import '../../services/update_service.dart';

class UpdateState {
  const UpdateState({this.checking = false, this.result, this.error});

  final bool checking;
  final UpdateCheckResult? result;
  final AppException? error;
}

/// Non-blocking update check against GitHub Releases.
final updateControllerProvider = NotifierProvider<UpdateController, UpdateState>(UpdateController.new);

class UpdateController extends Notifier<UpdateState> {
  static const _lastCheckKey = 'update.lastCheck';
  static const _notifiedKey = 'update.notifiedVersion';

  @override
  UpdateState build() => const UpdateState();

  Future<UpdateCheckResult?> check() async {
    if (state.checking) return state.result;
    state = UpdateState(checking: true, result: state.result);
    try {
      final result = await ref
          .read(updateServiceProvider)
          .check(
            installedVersion: ref.read(appVersionProvider),
            includePrereleases: ref.read(settingsProvider).includePrereleases,
          );
      state = UpdateState(result: result);
      await ref.read(settingsStoreProvider).setString(_lastCheckKey, DateTime.now().toIso8601String());
      return result;
    } on AppException catch (e) {
      AppLogger.info('Update', 'Check failed', e);
      state = UpdateState(result: state.result, error: e);
      return null;
    }
  }

  /// Called at startup: checks at most once per day and notifies once per
  /// new version.
  Future<void> autoCheck() async {
    final settings = ref.read(settingsProvider);
    if (!settings.autoUpdateCheck) return;
    final store = ref.read(settingsStoreProvider);
    final last = DateTime.tryParse(await store.getString(_lastCheckKey) ?? '');
    if (last != null && DateTime.now().difference(last) < const Duration(hours: 24)) return;
    final result = await check();
    final latest = result?.latest;
    if (result == null || latest == null || !result.updateAvailable) return;
    final notified = await store.getString(_notifiedKey);
    if (notified == latest.version.toString()) return;
    await store.setString(_notifiedKey, latest.version.toString());
    final texts = notificationTextsFor(settings.localeCode);
    unawaited(
      ref
          .read(notificationServiceProvider)
          .showUpdate(
            version: latest.version.toString(),
            body: latest.isSecurityRelease ? texts.l.securityUpdateHint : latest.name,
            texts: texts.texts,
          ),
    );
  }
}
