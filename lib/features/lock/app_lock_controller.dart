import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

/// Whether the app is currently locked.
///
/// The app locks on cold start and when it returns from the background after
/// the configured timeout (0 = immediately, i.e. "lock when leaving").
final appLockProvider = NotifierProvider<AppLockController, bool>(AppLockController.new);

class AppLockController extends Notifier<bool> {
  DateTime? _backgroundedAt;
  bool _suspended = false;

  @override
  bool build() => ref.read(initialSettingsProvider).lockEnabled;

  void onBackgrounded() {
    if (_suspended) return;
    _backgroundedAt ??= DateTime.now();
  }

  void onResumed() {
    final settings = ref.read(settingsProvider);
    final since = _backgroundedAt;
    _backgroundedAt = null;
    if (!settings.lockEnabled || since == null) return;
    final elapsed = DateTime.now().difference(since);
    if (elapsed.inSeconds >= settings.lockTimeoutSeconds) state = true;
  }

  void lock() {
    if (ref.read(settingsProvider).lockEnabled) state = true;
  }

  void unlock() => state = false;

  /// Runs [action] (file picker, camera, scanner, share sheet …) without
  /// locking when the system UI temporarily sends the app to the background.
  Future<T> withoutLocking<T>(Future<T> Function() action) async {
    _suspended = true;
    _backgroundedAt = null;
    try {
      return await action();
    } finally {
      _suspended = false;
      _backgroundedAt = null;
    }
  }
}
