import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../core/logging/app_logger.dart';
import '../data/repositories/sync_engine.dart';
import '../domain/models/sync_models.dart';
import '../services/notification_texts.dart';
import 'providers.dart';

/// Foreground synchronisation: manual sync, periodic auto sync while the app
/// is open, pushing edits right away, and resuming when the network returns.
/// Background runs are handled by `BackgroundRunner`.
final syncControllerProvider = NotifierProvider<SyncController, SyncStatus>(SyncController.new);

class SyncController extends Notifier<SyncStatus> {
  Timer? _timer;
  Timer? _debounce;
  bool _running = false;

  @override
  SyncStatus build() {
    final session = ref.watch(sessionProvider);
    final settings = ref.watch(settingsProvider.select((s) => (s.autoSync, s.syncIntervalMinutes)));
    ref.onDispose(() {
      _timer?.cancel();
      _debounce?.cancel();
    });

    ref.listen(pendingChangesProvider, (_, next) {
      final changes = next.value ?? const <PendingChange>[];
      state = state.copyWith(
        pendingCount: changes.where((c) => c.state == PendingChangeState.pending).length,
        conflictCount: changes.where((c) => c.state == PendingChangeState.conflict).length,
        failedCount: changes.where((c) => c.state == PendingChangeState.failed).length,
      );
    });

    ref.listen(connectivityProvider, (previous, next) {
      final was = previous?.value?.hasNetwork ?? true;
      final now = next.value?.hasNetwork ?? true;
      if (!was && now) {
        AppLogger.info('Sync', 'Network restored');
        schedulePush(delay: const Duration(seconds: 2));
      }
    });

    if (session != null) {
      unawaited(_loadLastSuccess());
      if (settings.$1) {
        _timer = Timer.periodic(Duration(minutes: settings.$2), (_) => unawaited(sync()));
        // Initial sync shortly after start, without blocking the UI.
        Timer(const Duration(seconds: 3), () => unawaited(sync()));
      }
    }
    return const SyncStatus();
  }

  Future<void> _loadLastSuccess() async {
    final session = ref.read(sessionProvider);
    final last = await session?.sync.lastSuccess();
    if (ref.mounted && last != null) state = state.copyWith(lastSuccess: last);
  }

  bool get _allowedOnCurrentNetwork {
    final settings = ref.read(settingsProvider);
    final connectivity = ref.read(connectivityProvider).value;
    if (connectivity == null) return true;
    if (!connectivity.hasNetwork) return false;
    return !(settings.wifiOnly && connectivity.isMetered);
  }

  /// Pushes local changes soon (debounced) – called after every edit.
  void schedulePush({Duration delay = const Duration(milliseconds: 600)}) {
    _debounce?.cancel();
    _debounce = Timer(delay, () => unawaited(pushNow()));
  }

  /// Sends pending edits and processes the upload queue.
  Future<void> pushNow() async {
    final session = ref.read(sessionProvider);
    if (session == null) return;
    try {
      await session.sync.pushPending();
      unawaited(session.uploads.process());
      ref.read(serverUnreachableProvider.notifier).report(false);
    } on AppException catch (e) {
      if (e.isConnectivityProblem) {
        ref.read(serverUnreachableProvider.notifier).report(true);
      } else {
        AppLogger.warning('Sync', 'Push failed', e);
      }
    }
  }

  /// Full synchronisation. [manual] syncs also on mobile data when
  /// "Wi-Fi only" is enabled (the user explicitly asked for it).
  Future<SyncReport?> sync({bool manual = false, bool fullReconcile = false}) async {
    final session = ref.read(sessionProvider);
    if (session == null || _running) return null;
    if (!manual && !_allowedOnCurrentNetwork) return null;
    _running = true;
    state = state.copyWith(isSyncing: true, clearError: true);
    final settings = ref.read(settingsProvider);
    try {
      final report = await session.sync.syncAll(
        SyncOptions(
          mirror: settings.offlineMirror,
          withContent: settings.offlineContent,
          autoOfflineFavorites: settings.autoOfflineFavorites,
          offlineAll: settings.offlineAllDocuments,
          allowBulkDownload: _allowedOnCurrentNetwork,
          cacheLimitBytes: settings.cacheLimitMb * 1024 * 1024,
          forceFullReconcile: fullReconcile,
        ),
        onStep: (step) {
          if (ref.mounted) state = state.copyWith(progressLabel: step);
        },
      );
      unawaited(session.uploads.process());
      if (!ref.mounted) return report;
      final error = report.error;
      ref.read(serverUnreachableProvider.notifier).report(error?.isConnectivityProblem ?? false);
      if (error == null) {
        state = state.copyWith(isSyncing: false, lastSuccess: DateTime.now(), clearProgress: true);
      } else {
        state = state.copyWith(isSyncing: false, lastError: error.kind.name, clearProgress: true);
        if (!error.isConnectivityProblem && settings.notifySyncErrors) {
          final texts = notificationTextsFor(settings.localeCode);
          await ref
              .read(notificationServiceProvider)
              .showSyncError(body: texts.syncErrorBody(error.kind.name), texts: texts.texts);
        }
      }
      return report;
    } finally {
      _running = false;
      if (ref.mounted && state.isSyncing) state = state.copyWith(isSyncing: false, clearProgress: true);
    }
  }
}
