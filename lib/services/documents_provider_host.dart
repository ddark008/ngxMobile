import 'dart:io';
import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/errors/app_exception.dart';
import '../core/logging/app_logger.dart';
import '../data/api/tls.dart';
import '../data/db/app_database.dart';
import '../data/repositories/file_store.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/secure_store.dart';
import '../data/repositories/settings_store.dart';
import '../domain/models/app_settings.dart';
import '../domain/models/document.dart';
import '../domain/models/document_filter.dart';
import '../domain/models/label.dart';
import '../domain/models/server.dart';
import '../domain/models/tls_config.dart';
import '../l10n/generated/app_localizations.dart';
import 'profile_session.dart';

/// Channel between the Android `DocumentsProvider` (Kotlin) and the headless
/// Flutter engine that serves it.
const documentsProviderEngineChannel = 'io.github.ngxmobile/documents_provider_engine';

/// Runs the headless engine started by the Android documents provider
/// ("Show in file picker", entry point `documentsProvider` in main.dart).
/// Other apps' file pickers list the documents through it; the same
/// repositories as the app are used, so offline copies, client certificates
/// and the cache behave identically.
Future<void> documentsProviderMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final supportDir = await getApplicationSupportDirectory();
  TlsTunnelInfo.supportDir = supportDir;
  final db = AppDatabase();
  final settings = SettingsStore(SharedPreferencesAsync());
  final host = DocumentsProviderHost(
    db: db,
    profiles: ProfileRepository(db: db, secure: SecureStore()),
    files: FileStore(
      db: db,
      rootDir: supportDir,
      databasePath: p.join(supportDir.path, '${AppDatabase.databaseName}.sqlite'),
    ),
    storageDir: supportDir,
    loadSettings: settings.load,
  );
  const channel = MethodChannel(documentsProviderEngineChannel);
  channel.setMethodCallHandler((call) => host.handle(call.method, _args(call.arguments)));
  await channel.invokeMethod<void>('ready');
}

/// Strings for the documents provider in the configured app language.
AppLocalizations filePickerLocalizations(AppSettings settings) {
  final code = settings.localeCode ?? PlatformDispatcher.instance.locale.languageCode;
  try {
    return lookupAppLocalizations(Locale(code));
  } on FlutterError {
    return lookupAppLocalizations(const Locale('en'));
  }
}

/// Root list and lock settings of the documents provider. The app hands this
/// to the native side whenever profiles or settings change, so the system
/// file picker can list the roots instantly without starting an engine.
Map<String, Object?> filePickerConfig(AppSettings settings, List<ServerProfile> profiles) => {
  'enabled': settings.showInFilePicker,
  'lockEnabled': settings.lockEnabled,
  'lockTimeoutSeconds': settings.lockTimeoutSeconds,
  'lockedMessage': filePickerLocalizations(settings).filePickerLocked,
  'roots': [
    for (final profile in profiles)
      {
        'id': ProviderId.root(profile.id).toString(),
        'title': 'ngxMobile',
        'summary': profiles.length > 1 ? profile.name : (profile.username ?? profile.name),
      },
  ],
};

Map<String, Object?> _args(Object? raw) =>
    raw is Map ? raw.map((k, v) => MapEntry('$k', v)) : const <String, Object?>{};

/// Folder kinds below a server root.
enum ProviderFolder { inbox, favorites, offline, recent, all, tags, correspondents, documentTypes }

/// Parsed provider document id.
///
/// Scheme: `p<profile>` (root), `p<profile>/<folder>`,
/// `p<profile>/<labelKind>/<labelId>` and `p<profile>/d/<documentId>`.
class ProviderId {
  const ProviderId._(this.profileId, {this.folder, this.labelKind, this.labelId, this.documentId});

  const ProviderId.root(int profileId) : this._(profileId);
  const ProviderId.folder(int profileId, ProviderFolder folder) : this._(profileId, folder: folder);
  const ProviderId.label(int profileId, LabelKind kind, int id) : this._(profileId, labelKind: kind, labelId: id);
  const ProviderId.document(int profileId, int id) : this._(profileId, documentId: id);

  final int profileId;
  final ProviderFolder? folder;
  final LabelKind? labelKind;
  final int? labelId;
  final int? documentId;

  bool get isRoot => folder == null && labelKind == null && documentId == null;
  bool get isDocument => documentId != null;

  static ProviderId? tryParse(String value) {
    final parts = value.split('/');
    if (parts.isEmpty || !parts.first.startsWith('p')) return null;
    final profile = int.tryParse(parts.first.substring(1));
    if (profile == null) return null;
    if (parts.length == 1) return ProviderId.root(profile);
    if (parts.length == 2) {
      final folder = ProviderFolder.values.asNameMap()[parts[1]];
      return folder == null ? null : ProviderId.folder(profile, folder);
    }
    if (parts.length == 3) {
      final id = int.tryParse(parts[2]);
      if (id == null) return null;
      if (parts[1] == 'd') return ProviderId.document(profile, id);
      final kind = LabelKind.values.asNameMap()[parts[1]];
      return kind == null ? null : ProviderId.label(profile, kind, id);
    }
    return null;
  }

  @override
  String toString() {
    final root = 'p$profileId';
    if (documentId != null) return '$root/d/$documentId';
    if (labelKind != null) return '$root/${labelKind!.name}/$labelId';
    if (folder != null) return '$root/${folder!.name}';
    return root;
  }
}

/// Answers the documents provider's calls. Every response is a plain map so
/// it can cross the method channel.
class DocumentsProviderHost {
  DocumentsProviderHost({
    required this.db,
    required this.profiles,
    required this.files,
    required this.storageDir,
    required this.loadSettings,
    this.sessionFactory,
  });

  final AppDatabase db;
  final ProfileRepository profiles;
  final FileStore files;
  final Directory storageDir;
  final Future<AppSettings> Function() loadSettings;

  /// Overridable in tests.
  final ProfileSession Function(ServerProfile profile, String token, TlsConfig tls)? sessionFactory;

  /// Maximum number of documents listed per folder; search finds the rest.
  static const listLimit = 300;

  static const _tag = 'DocumentsProvider';

  final Map<int, (String, ProfileSession)> _sessions = {};

  Future<Object?> handle(String method, Map<String, Object?> args) async {
    try {
      return switch (method) {
        'roots' => await roots(),
        'children' => await children(_id(args)),
        'document' => await document(_id(args)),
        'search' => await search(_int(args, 'profileId'), args['query'] as String? ?? ''),
        'recent' => await recent(_int(args, 'profileId')),
        'open' => await open(_id(args)),
        'thumbnail' => await thumbnail(_id(args)),
        _ => throw MissingPluginException(method),
      };
    } on AppException catch (e) {
      AppLogger.warning(_tag, '$method failed', e);
      throw PlatformException(code: e.kind.name, message: e.message);
    }
  }

  static ProviderId _id(Map<String, Object?> args) {
    final id = ProviderId.tryParse(args['documentId'] as String? ?? '');
    if (id == null) throw const AppException(AppErrorKind.notFound, message: 'Unknown document id');
    return id;
  }

  static int _int(Map<String, Object?> args, String key) {
    final v = args[key];
    if (v is int) return v;
    final parsed = int.tryParse('$v'.replaceFirst('p', ''));
    if (parsed == null) throw AppException(AppErrorKind.notFound, message: 'Missing $key');
    return parsed;
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<AppLocalizations> _l10n() async => filePickerLocalizations(await loadSettings());

  Future<ProfileSession> _session(int profileId) async {
    final profile = await profiles.byId(profileId);
    final token = await profiles.token(profileId);
    if (profile == null || token == null) {
      throw const AppException(AppErrorKind.notFound, message: 'Unknown profile');
    }
    final tls = await profiles.tls(profileId);
    final key = '${profile.baseUrl}|$token|${tls.hashCode}|${profile.apiVersion}';
    final cached = _sessions[profileId];
    if (cached != null && cached.$1 == key) return cached.$2;
    cached?.$2.dispose();
    final session =
        sessionFactory?.call(profile, token, tls) ??
        ProfileSession.create(db: db, profile: profile, token: token, files: files, storageDir: storageDir, tls: tls);
    _sessions[profileId] = (key, session);
    return session;
  }

  static String _mime(PaperlessDocument doc) {
    if (doc.archivedFileName != null) return 'application/pdf';
    return doc.mimeType ?? 'application/octet-stream';
  }

  Future<Map<int, OfflineFileRow>> _offlineRows(int profileId) async {
    final rows = await (db.select(db.offlineFiles)..where((t) => t.profileId.equals(profileId))).get();
    return {for (final r in rows) r.documentId: r};
  }

  Map<String, Object?> _documentRow(int profileId, PaperlessDocument doc, LabelStore labels, OfflineFileRow? file) {
    final correspondent = labels.find(LabelKind.correspondent, doc.correspondentId)?.name;
    return {
      'id': ProviderId.document(profileId, doc.id).toString(),
      'name': doc.downloadFileName,
      'mime': _mime(doc),
      'size': file != null && File(file.filePath).existsSync() ? file.sizeBytes : null,
      'modified': (doc.modified ?? doc.added ?? doc.created)?.millisecondsSinceEpoch,
      'summary': correspondent,
      'dir': false,
      'thumbnail': true,
    };
  }

  Future<List<Map<String, Object?>>> _documentRows(int profileId, List<PaperlessDocument> docs) async {
    final session = await _session(profileId);
    final labels = await session.labels.load();
    final offline = await _offlineRows(profileId);
    return [for (final d in docs) _documentRow(profileId, d, labels, offline[d.id])];
  }

  Map<String, Object?> _folderRow(ProviderId id, String name, {String? summary}) => {
    'id': id.toString(),
    'name': name,
    'dir': true,
    'summary': summary,
  };

  String _folderName(AppLocalizations l, ProviderFolder folder) => switch (folder) {
    ProviderFolder.inbox => l.inbox,
    ProviderFolder.favorites => l.navFavorites,
    ProviderFolder.offline => l.offlineAvailable,
    ProviderFolder.recent => l.recentlyOpened,
    ProviderFolder.all => l.allDocuments,
    ProviderFolder.tags => l.tags,
    ProviderFolder.correspondents => l.correspondents,
    ProviderFolder.documentTypes => l.documentTypes,
  };

  /// Online-first listing with the local mirror as fallback; uses the
  /// mirror directly when it is enabled (fast, works offline).
  Future<List<PaperlessDocument>> _list(int profileId, DocumentFilter filter) async {
    final session = await _session(profileId);
    final settings = await loadSettings();
    final labels = await session.labels.load();
    final inbox = labels.inboxTagIds;
    if (settings.offlineMirror && await session.documents.cachedCount() > 0) {
      return session.documents.queryLocal(filter, limit: listLimit, inboxTagIds: inbox);
    }
    final page = await session.documents.fetchPage(filter, page: 1, pageSize: 100, inboxTagIds: inbox);
    return page.items;
  }

  // ---------------------------------------------------------------------------
  // Calls
  // ---------------------------------------------------------------------------

  Future<Map<String, Object?>> roots() async => filePickerConfig(await loadSettings(), await profiles.all());

  Future<Map<String, Object?>> document(ProviderId id) async {
    final l = await _l10n();
    if (id.isRoot) {
      final profile = await profiles.byId(id.profileId);
      return _folderRow(id, profile?.name ?? 'ngxMobile');
    }
    if (id.folder != null) return _folderRow(id, _folderName(l, id.folder!));
    if (id.labelKind != null) {
      final labels = await (await _session(id.profileId)).labels.load();
      return _folderRow(id, labels.find(id.labelKind!, id.labelId)?.name ?? '#${id.labelId}');
    }
    final session = await _session(id.profileId);
    final doc =
        await session.documents.getCached(id.documentId!) ?? await session.documents.refreshDocument(id.documentId!);
    return (await _documentRows(id.profileId, [doc])).single;
  }

  Future<List<Map<String, Object?>>> children(ProviderId id) async {
    final l = await _l10n();
    final profileId = id.profileId;
    if (id.isRoot) {
      final labels = await (await _session(profileId)).labels.load();
      return [
        if (labels.inboxTagIds.isNotEmpty) _folderRow(ProviderId.folder(profileId, ProviderFolder.inbox), l.inbox),
        for (final f in ProviderFolder.values.where((f) => f != ProviderFolder.inbox))
          _folderRow(ProviderId.folder(profileId, f), _folderName(l, f)),
      ];
    }
    if (id.labelKind != null) {
      final filter = switch (id.labelKind!) {
        LabelKind.tag => DocumentFilter(tagIds: {id.labelId!}),
        LabelKind.correspondent => DocumentFilter(correspondentIds: {id.labelId!}),
        LabelKind.documentType => DocumentFilter(documentTypeIds: {id.labelId!}),
        LabelKind.storagePath => DocumentFilter(storagePathIds: {id.labelId!}),
      };
      return _documentRows(profileId, await _list(profileId, filter));
    }
    final session = await _session(profileId);
    switch (id.folder) {
      case ProviderFolder.inbox:
        return _documentRows(profileId, await _list(profileId, const DocumentFilter(inboxOnly: true)));
      case ProviderFolder.all:
        return _documentRows(profileId, await _list(profileId, const DocumentFilter()));
      case ProviderFolder.favorites:
        return _documentRows(profileId, await session.documents.watchFavorites().first);
      case ProviderFolder.recent:
        return _documentRows(profileId, await session.documents.watchRecent(limit: 50).first);
      case ProviderFolder.offline:
        final rows =
            await (db.select(db.offlineFiles)
                  ..where((t) => t.profileId.equals(profileId))
                  ..orderBy([(t) => OrderingTerm.desc(t.pinned), (t) => OrderingTerm.desc(t.lastAccessedAt)]))
                .get();
        final docs = <PaperlessDocument>[];
        for (final r in rows) {
          if (!File(r.filePath).existsSync()) continue;
          final doc = await session.documents.getCached(r.documentId);
          if (doc != null) docs.add(doc);
        }
        return _documentRows(profileId, docs);
      case ProviderFolder.tags:
      case ProviderFolder.correspondents:
      case ProviderFolder.documentTypes:
        final kind = switch (id.folder!) {
          ProviderFolder.tags => LabelKind.tag,
          ProviderFolder.correspondents => LabelKind.correspondent,
          _ => LabelKind.documentType,
        };
        final labels = await session.labels.load();
        return [
          for (final label in labels.sorted(kind))
            _folderRow(
              ProviderId.label(profileId, kind, label.id),
              label.name,
              summary: label.documentCount == null ? null : l.documentCount(label.documentCount!),
            ),
        ];
      case null:
        return const [];
    }
  }

  Future<List<Map<String, Object?>>> search(int profileId, String query) async {
    if (query.trim().isEmpty) return const [];
    final docs = await _list(profileId, DocumentFilter(text: query.trim()));
    return _documentRows(profileId, docs.take(100).toList());
  }

  Future<List<Map<String, Object?>>> recent(int profileId) async {
    final session = await _session(profileId);
    return _documentRows(profileId, await session.documents.watchRecent(limit: 30).first);
  }

  /// Returns a local file for the document, downloading it if necessary
  /// (it then counts towards the cache like a document opened in the app).
  Future<Map<String, Object?>> open(ProviderId id) async {
    if (!id.isDocument) throw const AppException(AppErrorKind.notFound, message: 'Not a document');
    final session = await _session(id.profileId);
    var doc = await session.documents.getCached(id.documentId!);
    try {
      doc ??= await session.documents.refreshDocument(id.documentId!);
      final file = await files.obtain(session.api, id.profileId, doc);
      return {'path': file.path};
    } on AppException catch (e) {
      if (!e.isConnectivityProblem || doc == null) rethrow;
      final file = await files.obtain(session.api, id.profileId, doc, allowStale: true);
      return {'path': file.path};
    }
  }

  Future<Map<String, Object?>?> thumbnail(ProviderId id) async {
    if (!id.isDocument) return null;
    final session = await _session(id.profileId);
    final doc = await session.documents.getCached(id.documentId!);
    final bytes = await files.thumbnail(session.api, id.profileId, id.documentId!, modified: doc?.modified);
    if (bytes == null) return null;
    final path = files.thumbnailPath(id.profileId, id.documentId!);
    return File(path).existsSync() ? {'path': path} : null;
  }

  void dispose() {
    for (final s in _sessions.values) {
      s.$2.dispose();
    }
    _sessions.clear();
  }
}
