import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/errors/app_exception.dart';
import '../core/logging/app_logger.dart';
import '../data/api/sso_discovery.dart';
import '../data/db/app_database.dart';
import '../data/repositories/file_store.dart';
import '../data/repositories/letter_repository.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/search_store.dart';
import '../data/repositories/secure_store.dart';
import '../data/repositories/settings_store.dart';
import '../domain/models/app_settings.dart';
import '../domain/models/custom_field.dart';
import '../domain/models/document.dart';
import '../domain/models/label.dart';
import '../domain/models/letter.dart';
import '../domain/models/profile_options.dart';
import '../domain/models/server.dart';
import '../domain/models/sso.dart';
import '../domain/models/sync_models.dart';
import '../domain/models/tls_config.dart';
import '../services/app_lock_service.dart';
import '../services/notification_service.dart';
import '../services/notification_texts.dart';
import '../services/profile_session.dart';
import '../services/update_service.dart';

// -----------------------------------------------------------------------------
// Infrastructure (overridden in main.dart / tests)
// -----------------------------------------------------------------------------

final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('databaseProvider'));

final storageDirProvider = Provider<Directory>((ref) => throw UnimplementedError('storageDirProvider'));

final databasePathProvider = Provider<String?>((ref) => null);

final prefsProvider = Provider<SharedPreferencesAsync>((ref) => SharedPreferencesAsync());

final secureStoreProvider = Provider<SecureStore>((ref) => SecureStore());

final settingsStoreProvider = Provider<SettingsStore>((ref) => SettingsStore(ref.watch(prefsProvider)));

final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());

final appLockServiceProvider = Provider<AppLockService>(
  (ref) => AppLockService(secure: ref.watch(secureStoreProvider)),
);

final updateServiceProvider = Provider<UpdateService>((ref) => UpdateService());

final fileStoreProvider = Provider<FileStore>(
  (ref) => FileStore(
    db: ref.watch(databaseProvider),
    rootDir: ref.watch(storageDirProvider),
    databasePath: ref.watch(databasePathProvider),
  ),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(db: ref.watch(databaseProvider), secure: ref.watch(secureStoreProvider)),
);

/// Whether files shared from other apps are received (disabled in widget tests,
/// where the platform channel does not exist).
final shareIntakeEnabledProvider = Provider<bool>((ref) => true);

/// Looks up the login options (SSO providers) of a server. Overridable in tests.
final ssoDiscoveryProvider = Provider<Future<LoginOptions> Function(String baseUrl, TlsConfig tls)>(
  (ref) =>
      (url, tls) => discoverLoginOptions(url, tls: tls),
);

/// The app version from the platform (overridden in main).
final appVersionProvider = Provider<String>((ref) => '0.0.0');

// -----------------------------------------------------------------------------
// Settings
// -----------------------------------------------------------------------------

final initialSettingsProvider = Provider<AppSettings>((ref) => const AppSettings());

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  Future<void> update(AppSettings Function(AppSettings current) change) async {
    final next = change(state);
    state = next;
    await ref.read(settingsStoreProvider).save(next);
  }
}

// -----------------------------------------------------------------------------
// Profiles & session
// -----------------------------------------------------------------------------

final profilesProvider = StreamProvider<List<ServerProfile>>((ref) => ref.watch(profileRepositoryProvider).watchAll());

/// Profile and token restored at startup (overridden in main).
final initialCredentialsProvider = Provider<(ServerProfile, String)?>((ref) => null);

/// TLS settings of the profile restored at startup (overridden in main).
final initialTlsProvider = Provider<TlsConfig>((ref) => TlsConfig.none);

final sessionProvider = NotifierProvider<SessionController, ProfileSession?>(SessionController.new);

class SessionController extends Notifier<ProfileSession?> {
  @override
  ProfileSession? build() {
    // `state` must not be read in onDispose (Riverpod 3), so keep a handle.
    ref.onDispose(() => _current?.dispose());
    final initial = ref.watch(initialCredentialsProvider);
    return _current = initial == null
        ? null
        : createSession(initial.$1, initial.$2, tls: ref.watch(initialTlsProvider));
  }

  ProfileSession? _current;

  @override
  set state(ProfileSession? value) {
    _current = value;
    super.state = value;
  }

  ProfileSession createSession(ServerProfile profile, String token, {TlsConfig tls = TlsConfig.none}) =>
      ProfileSession.create(
        db: ref.read(databaseProvider),
        profile: profile,
        token: token,
        tls: tls,
        files: ref.read(fileStoreProvider),
        storageDir: ref.read(storageDirProvider),
        onUploadFinished: ref.read(uploadNotifierProvider),
      );

  /// Switches to [profile]. Loads its token from secure storage.
  Future<void> activate(ServerProfile profile) async {
    final token = await ref.read(profileRepositoryProvider).token(profile.id);
    if (token == null) {
      throw const AppException(AppErrorKind.unauthorized, message: 'No token stored for profile');
    }
    final tls = await ref.read(profileRepositoryProvider).tls(profile.id);
    final previous = state;
    state = createSession(profile, token, tls: tls);
    previous?.dispose();
    await ref.read(settingsStoreProvider).setActiveProfileId(profile.id);
    await ref.read(profileRepositoryProvider).touch(profile.id);
    AppLogger.info('Session', 'Active profile ${profile.id} (API v${profile.apiVersion})');
  }

  /// Removes a profile with all local data. Switches to another profile if
  /// the active one was removed.
  Future<void> removeProfile(ServerProfile profile) async {
    final repo = ref.read(profileRepositoryProvider);
    final wasActive = state?.profileId == profile.id;
    if (wasActive) {
      state?.dispose();
      state = null;
    }
    await ref.read(fileStoreProvider).deleteProfile(profile.id);
    await repo.delete(profile.id);
    await ref.read(settingsStoreProvider).remove(profileOptionsKey(profile.id));
    if (wasActive) {
      final remaining = await repo.all();
      if (remaining.isNotEmpty) {
        await activate(remaining.first);
      } else {
        await ref.read(settingsStoreProvider).setActiveProfileId(null);
      }
    }
  }

  /// Rebuilds the session after the active profile was edited.
  Future<void> reload() async {
    final current = state;
    if (current == null) return;
    final profile = await ref.read(profileRepositoryProvider).byId(current.profileId);
    if (profile != null) await activate(profile);
  }
}

/// Convenience accessor for screens that are only reachable with a session.
ProfileSession requireSession(Ref ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) throw StateError('No active session');
  return session;
}

/// Called by the upload service when a job finished or failed.
final uploadNotifierProvider = Provider<Future<void> Function(UploadJob job)?>((ref) {
  final notifications = ref.watch(notificationServiceProvider);
  return (job) async {
    final settings = ref.read(settingsProvider);
    if (!settings.notifyUploads) return;
    final texts = notificationTextsFor(settings.localeCode);
    final success = job.state == UploadState.done;
    await notifications.showUploadResult(
      profileId: job.profileId,
      jobId: job.id,
      success: success,
      body: success ? job.fileName : '${job.fileName}: ${job.error ?? ''}',
      documentId: job.documentId,
      texts: texts.texts,
    );
  };
});

// -----------------------------------------------------------------------------
// Connectivity
// -----------------------------------------------------------------------------

class ConnectivityStatus {
  const ConnectivityStatus({required this.hasNetwork, required this.isMetered});

  final bool hasNetwork;

  /// Mobile data (no Wi-Fi/Ethernet).
  final bool isMetered;

  static ConnectivityStatus fromResults(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    final unmetered = results.any(
      (r) => r == ConnectivityResult.wifi || r == ConnectivityResult.ethernet || r == ConnectivityResult.vpn,
    );
    return ConnectivityStatus(hasNetwork: online, isMetered: online && !unmetered);
  }
}

final connectivityProvider = StreamProvider<ConnectivityStatus>((ref) async* {
  final connectivity = Connectivity();
  try {
    yield ConnectivityStatus.fromResults(await connectivity.checkConnectivity());
  } catch (_) {
    yield const ConnectivityStatus(hasNetwork: true, isMetered: false);
  }
  yield* connectivity.onConnectivityChanged.map(ConnectivityStatus.fromResults);
});

/// True while the device has network but the Paperless server did not answer
/// the last request (VPN down, server offline …).
final serverUnreachableProvider = NotifierProvider<ServerUnreachableController, bool>(ServerUnreachableController.new);

class ServerUnreachableController extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(sessionProvider);
    return false;
  }

  void report(bool unreachable) {
    if (state != unreachable) state = unreachable;
  }
}

/// Combined offline indicator for the UI.
final isOfflineProvider = Provider<bool>((ref) {
  final network = ref.watch(connectivityProvider).value?.hasNetwork ?? true;
  return !network || ref.watch(serverUnreachableProvider);
});

// -----------------------------------------------------------------------------
// Labels & documents
// -----------------------------------------------------------------------------

final labelsProvider = StreamProvider<LabelStore>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) return Stream.value(const LabelStore());
  // Refresh from the server in the background; the local copy is shown
  // immediately.
  unawaited(
    session.labels.refresh().catchError((Object e) {
      AppLogger.info('Labels', 'Refresh failed', e);
    }),
  );
  return session.labels.watch();
});

/// Synchronous access with an empty fallback while loading.
final labelStoreProvider = Provider<LabelStore>((ref) => ref.watch(labelsProvider).value ?? const LabelStore());

/// Custom field definitions of the active profile, by id.
final customFieldsProvider = StreamProvider<Map<int, CustomField>>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) return Stream.value(const {});
  return session.labels.watchCustomFields();
});

final documentProvider = StreamProvider.autoDispose.family<PaperlessDocument?, int>((ref, id) {
  final session = ref.watch(sessionProvider);
  if (session == null) return Stream.value(null);
  return session.documents.watchDocument(id);
});

final favoritesProvider = StreamProvider<List<PaperlessDocument>>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) return Stream.value(const []);
  return session.documents.watchFavorites();
});

final favoriteIdsProvider = StreamProvider<Set<int>>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) return Stream.value(const {});
  return session.documents.watchFavoriteIds();
});

final recentDocumentsProvider = StreamProvider<List<PaperlessDocument>>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) return Stream.value(const []);
  return session.documents.watchRecent();
});

/// How many mirrored documents have their file on the device.
final offlineCoverageProvider = StreamProvider<({int total, int offline})>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) return Stream.value((total: 0, offline: 0));
  return ref.watch(fileStoreProvider).watchCoverage(session.profileId);
});

final pinnedIdsProvider = StreamProvider<Set<int>>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) return Stream.value(const {});
  return ref.watch(fileStoreProvider).watchPinnedIds(session.profileId);
});

final statisticsProvider = FutureProvider.autoDispose<ServerStatistics?>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session == null) return null;
  try {
    final stats = await session.api.getStatistics();
    ref.read(serverUnreachableProvider.notifier).report(false);
    return stats;
  } on AppException catch (e) {
    if (e.isConnectivityProblem) {
      ref.read(serverUnreachableProvider.notifier).report(true);
      return null;
    }
    rethrow;
  }
});

final uploadJobsProvider = StreamProvider<List<UploadJob>>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) return Stream.value(const []);
  return session.uploads.watchJobs();
});

final pendingChangesProvider = StreamProvider<List<PendingChange>>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) return Stream.value(const []);
  return session.sync.watchPending();
});

// -----------------------------------------------------------------------------
// Per-server options (letters, receipts)
// -----------------------------------------------------------------------------

String profileOptionsKey(int profileId) => 'profile.$profileId.options';

final profileOptionsProvider = AsyncNotifierProvider<ProfileOptionsController, ProfileOptions>(
  ProfileOptionsController.new,
);

class ProfileOptionsController extends AsyncNotifier<ProfileOptions> {
  @override
  Future<ProfileOptions> build() async {
    final session = ref.watch(sessionProvider);
    if (session == null) return const ProfileOptions();
    return ProfileOptions.decode(await ref.read(settingsStoreProvider).getString(profileOptionsKey(session.profileId)));
  }

  Future<void> change(ProfileOptions Function(ProfileOptions current) update) async {
    final session = ref.read(sessionProvider);
    if (session == null) return;
    final next = update(state.value ?? await future);
    state = AsyncData(next);
    await ref.read(settingsStoreProvider).setString(profileOptionsKey(session.profileId), next.encode());
  }
}

// -----------------------------------------------------------------------------
// Letters & address book
// -----------------------------------------------------------------------------

final letterRepositoryProvider = Provider<LetterRepository>((ref) => LetterRepository(ref.watch(databaseProvider)));

final contactsProvider = StreamProvider<List<Contact>>((ref) => ref.watch(letterRepositoryProvider).watchContacts());

final lettersProvider = StreamProvider<List<Letter>>((ref) => ref.watch(letterRepositoryProvider).watchLetters());

final customTemplatesProvider = StreamProvider<List<LetterTemplate>>(
  (ref) => ref.watch(letterRepositoryProvider).watchCustomTemplates(),
);

// -----------------------------------------------------------------------------
// Search
// -----------------------------------------------------------------------------

final searchStoreProvider = Provider<SearchStore?>((ref) {
  final session = ref.watch(sessionProvider);
  return session == null ? null : SearchStore(ref.watch(databaseProvider), session.profileId);
});

final searchHistoryProvider = StreamProvider<List<String>>((ref) {
  final store = ref.watch(searchStoreProvider);
  return store == null ? Stream.value(const []) : store.watchHistory();
});

final savedSearchesProvider = StreamProvider<List<SavedSearch>>((ref) {
  final store = ref.watch(searchStoreProvider);
  return store == null ? Stream.value(const []) : store.watchSaved();
});
