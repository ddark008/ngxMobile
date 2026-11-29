import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';
import '../../domain/models/document.dart';
import '../api/paperless_api.dart';
import '../db/app_database.dart';

class StorageUsage {
  const StorageUsage({
    required this.offlineBytes,
    required this.cacheBytes,
    required this.thumbnailBytes,
    required this.databaseBytes,
    required this.offlineCount,
  });

  final int offlineBytes;
  final int cacheBytes;
  final int thumbnailBytes;
  final int databaseBytes;
  final int offlineCount;

  int get total => offlineBytes + cacheBytes + thumbnailBytes + databaseBytes;
}

class OfflineFileInfo {
  const OfflineFileInfo({
    required this.documentId,
    required this.path,
    required this.sizeBytes,
    required this.pinned,
    required this.downloadedAt,
    this.title,
  });

  final int documentId;
  final String path;
  final int sizeBytes;
  final bool pinned;
  final DateTime downloadedAt;
  final String? title;
}

/// Manages downloaded document files and thumbnails on disk.
///
/// Files live in the app's private sandbox (not readable by other apps; on
/// Android excluded from cloud backups via `data_extraction_rules.xml`).
/// Layout below the root directory:
///
/// ```
/// documents/<profileId>/<documentId>.<ext>
/// thumbs/<profileId>/<documentId>.webp
/// ```
class FileStore {
  FileStore({required this.db, required this.rootDir, required this.databasePath});

  final AppDatabase db;
  final Directory rootDir;
  final String? databasePath;

  static const _tag = 'Files';

  Directory _docsDir(int profileId) => Directory(p.join(rootDir.path, 'documents', '$profileId'));
  Directory _thumbDir(int profileId) => Directory(p.join(rootDir.path, 'thumbs', '$profileId'));

  // ---------------------------------------------------------------------------
  // Document files
  // ---------------------------------------------------------------------------

  Future<OfflineFileRow?> _row(int profileId, int documentId) => (db.select(
    db.offlineFiles,
  )..where((t) => t.profileId.equals(profileId) & t.documentId.equals(documentId))).getSingleOrNull();

  /// Returns a local copy, downloading it if necessary.
  ///
  /// A cached copy is reused if it matches the document's `modified`
  /// timestamp, or unconditionally when [allowStale] is set (offline use).
  Future<File> obtain(
    PaperlessApi api,
    int profileId,
    PaperlessDocument doc, {
    bool original = false,
    bool allowStale = false,
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final existing = await _row(profileId, doc.id);
    if (existing != null && !original) {
      final file = File(existing.filePath);
      final fresh =
          doc.modified == null || existing.sourceModified == null || !doc.modified!.isAfter(existing.sourceModified!);
      if (file.existsSync() && (fresh || allowStale)) {
        await (db.update(db.offlineFiles)..where((t) => t.profileId.equals(profileId) & t.documentId.equals(doc.id)))
            .write(OfflineFilesCompanion(lastAccessedAt: Value(DateTime.now())));
        return file;
      }
    }
    if (original) {
      // Originals are not cached; they are downloaded to a temp location.
      final dir = Directory(p.join(rootDir.path, 'tmp'))..createSync(recursive: true);
      final name = doc.originalFileName ?? doc.downloadFileName;
      final target = p.join(dir.path, '${doc.id}_${_safe(name)}');
      await api.downloadDocument(doc.id, target, original: true, onProgress: onProgress, cancelToken: cancelToken);
      return File(target);
    }
    return _download(
      api,
      profileId,
      doc,
      pinned: existing?.pinned ?? false,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
  }

  Future<File> _download(
    PaperlessApi api,
    int profileId,
    PaperlessDocument doc, {
    required bool pinned,
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final dir = _docsDir(profileId)..createSync(recursive: true);
    final ext = p.extension(doc.downloadFileName);
    final target = p.join(dir.path, '${doc.id}${ext.isEmpty ? '' : ext}');
    await api.downloadDocument(doc.id, target, onProgress: onProgress, cancelToken: cancelToken);
    final file = File(target);
    final now = DateTime.now();
    await db
        .into(db.offlineFiles)
        .insertOnConflictUpdate(
          OfflineFilesCompanion.insert(
            profileId: profileId,
            documentId: doc.id,
            filePath: target,
            sizeBytes: await file.length(),
            downloadedAt: now,
            lastAccessedAt: now,
            pinned: Value(pinned),
            sourceModified: Value(doc.modified),
          ),
        );
    return file;
  }

  /// Makes a document permanently available offline.
  Future<void> pin(
    PaperlessApi api,
    int profileId,
    PaperlessDocument doc, {
    void Function(int, int)? onProgress,
  }) async {
    final existing = await _row(profileId, doc.id);
    if (existing != null && File(existing.filePath).existsSync()) {
      await (db.update(db.offlineFiles)..where((t) => t.profileId.equals(profileId) & t.documentId.equals(doc.id)))
          .write(const OfflineFilesCompanion(pinned: Value(true)));
      final stale =
          doc.modified != null && existing.sourceModified != null && doc.modified!.isAfter(existing.sourceModified!);
      if (!stale) return;
    }
    await _download(api, profileId, doc, pinned: true, onProgress: onProgress);
  }

  Future<void> unpin(int profileId, int documentId) async {
    await (db.update(db.offlineFiles)..where((t) => t.profileId.equals(profileId) & t.documentId.equals(documentId)))
        .write(const OfflineFilesCompanion(pinned: Value(false)));
  }

  Future<void> remove(int profileId, int documentId) async {
    final row = await _row(profileId, documentId);
    if (row == null) return;
    await _deleteQuietly(File(row.filePath));
    await (db.delete(
      db.offlineFiles,
    )..where((t) => t.profileId.equals(profileId) & t.documentId.equals(documentId))).go();
  }

  Stream<Set<int>> watchPinnedIds(int profileId) =>
      (db.select(db.offlineFiles)..where((t) => t.profileId.equals(profileId) & t.pinned.equals(true))).watch().map(
        (rows) => rows.map((r) => r.documentId).toSet(),
      );

  Stream<bool> watchAvailable(int profileId, int documentId) =>
      (db.select(db.offlineFiles)..where((t) => t.profileId.equals(profileId) & t.documentId.equals(documentId)))
          .watchSingleOrNull()
          .map((row) => row != null && File(row.filePath).existsSync());

  /// Mirrored documents whose file is missing or older than the document,
  /// newest first.
  Future<List<int>> idsWithoutCurrentFile(int profileId) async {
    final rows = await db
        .customSelect(
          'SELECT d.id AS id FROM cached_documents d '
          'LEFT JOIN offline_files f ON f.profile_id = d.profile_id AND f.document_id = d.id '
          'WHERE d.profile_id = ? AND (f.document_id IS NULL OR '
          '(d.modified IS NOT NULL AND f.source_modified IS NOT NULL AND d.modified > f.source_modified)) '
          'ORDER BY d.added DESC, d.id DESC',
          variables: [Variable.withInt(profileId)],
          readsFrom: {db.cachedDocuments, db.offlineFiles},
        )
        .get();
    return [for (final r in rows) r.read<int>('id')];
  }

  /// How many mirrored documents have a file on the device.
  Stream<({int total, int offline})> watchCoverage(int profileId) => db
      .customSelect(
        'SELECT COUNT(*) AS total, COUNT(f.document_id) AS offline FROM cached_documents d '
        'LEFT JOIN offline_files f ON f.profile_id = d.profile_id AND f.document_id = d.id '
        'WHERE d.profile_id = ?',
        variables: [Variable.withInt(profileId)],
        readsFrom: {db.cachedDocuments, db.offlineFiles},
      )
      .watchSingle()
      .map((r) => (total: r.read<int>('total'), offline: r.read<int>('offline')));

  Future<List<OfflineFileRow>> pinnedFiles(int profileId) =>
      (db.select(db.offlineFiles)..where((t) => t.profileId.equals(profileId) & t.pinned.equals(true))).get();

  Stream<List<OfflineFileInfo>> watchFiles(int profileId) {
    final f = db.offlineFiles;
    final d = db.cachedDocuments;
    final query =
        db.select(f).join([leftOuterJoin(d, d.profileId.equalsExp(f.profileId) & d.id.equalsExp(f.documentId))])
          ..where(f.profileId.equals(profileId))
          ..orderBy([OrderingTerm.desc(f.pinned), OrderingTerm.desc(f.lastAccessedAt)]);
    return query.watch().map(
      (rows) => rows.map((r) {
        final file = r.readTable(f);
        return OfflineFileInfo(
          documentId: file.documentId,
          path: file.filePath,
          sizeBytes: file.sizeBytes,
          pinned: file.pinned,
          downloadedAt: file.downloadedAt,
          title: r.readTableOrNull(d)?.title,
        );
      }).toList(),
    );
  }

  /// Evicts least recently used, non-pinned files until the cache is below
  /// [limitBytes].
  Future<void> enforceCacheLimit(int limitBytes) async {
    final rows =
        await (db.select(db.offlineFiles)
              ..where((t) => t.pinned.equals(false))
              ..orderBy([(t) => OrderingTerm.asc(t.lastAccessedAt)]))
            .get();
    var total = rows.fold<int>(0, (sum, r) => sum + r.sizeBytes);
    for (final row in rows) {
      if (total <= limitBytes) break;
      await remove(row.profileId, row.documentId);
      total -= row.sizeBytes;
    }
  }

  // ---------------------------------------------------------------------------
  // Thumbnails
  // ---------------------------------------------------------------------------

  final Map<String, Future<Uint8List?>> _inflight = {};

  /// Loads a thumbnail from disk or the server. Returns `null` if neither is
  /// available (e.g. offline and never loaded).
  Future<Uint8List?> thumbnail(PaperlessApi api, int profileId, int documentId, {DateTime? modified}) {
    final key = '$profileId/$documentId';
    return _inflight[key] ??= _loadThumbnail(api, profileId, documentId, modified).whenComplete(() {
      // Block body on purpose: returning the removed Future from this
      // callback would make whenComplete wait for itself (deadlock).
      _inflight.remove(key);
    });
  }

  /// Where the thumbnail of a document is cached on disk.
  String thumbnailPath(int profileId, int documentId) => p.join(_thumbDir(profileId).path, '$documentId.webp');

  Future<Uint8List?> _loadThumbnail(PaperlessApi api, int profileId, int documentId, DateTime? modified) async {
    final file = File(thumbnailPath(profileId, documentId));
    final exists = file.existsSync();
    if (exists) {
      final stale = modified != null && file.lastModifiedSync().isBefore(modified);
      if (!stale) return file.readAsBytes();
    }
    try {
      final bytes = await api.getThumbnail(documentId);
      if (bytes.isEmpty) return exists ? await file.readAsBytes() : null;
      file.parent.createSync(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
      return bytes;
    } on AppException catch (e) {
      if (exists) return file.readAsBytes();
      if (!e.isConnectivityProblem) AppLogger.debug(_tag, 'Thumbnail $documentId: ${e.kind.name}');
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Usage & cleanup
  // ---------------------------------------------------------------------------

  Future<StorageUsage> usage() async {
    final rows = await db.select(db.offlineFiles).get();
    var offline = 0;
    var cache = 0;
    var count = 0;
    for (final r in rows) {
      if (r.pinned) {
        offline += r.sizeBytes;
        count++;
      } else {
        cache += r.sizeBytes;
      }
    }
    final thumbs = await _dirSize(Directory(p.join(rootDir.path, 'thumbs')));
    final tmp = await _dirSize(Directory(p.join(rootDir.path, 'tmp')));
    final dbFile = databasePath == null ? null : File(databasePath!);
    final dbSize = dbFile != null && dbFile.existsSync() ? await dbFile.length() : 0;
    return StorageUsage(
      offlineBytes: offline,
      cacheBytes: cache + tmp,
      thumbnailBytes: thumbs,
      databaseBytes: dbSize,
      offlineCount: count,
    );
  }

  /// Deletes cached (non-pinned) files, thumbnails and temporary files.
  Future<void> clearCache() async {
    final rows = await (db.select(db.offlineFiles)..where((t) => t.pinned.equals(false))).get();
    for (final r in rows) {
      await remove(r.profileId, r.documentId);
    }
    for (final name in ['thumbs', 'tmp', 'share']) {
      final dir = Directory(p.join(rootDir.path, name));
      if (dir.existsSync()) await dir.delete(recursive: true);
    }
    AppLogger.info(_tag, 'Cache cleared');
  }

  /// Removes every file of a profile (used when a profile is deleted).
  Future<void> deleteProfile(int profileId) async {
    for (final dir in [_docsDir(profileId), _thumbDir(profileId)]) {
      if (dir.existsSync()) await dir.delete(recursive: true);
    }
  }

  /// Copies a file to a share-friendly name in a temporary directory.
  Future<File> exportCopy(File source, String fileName) async {
    final dir = Directory(p.join(rootDir.path, 'share'))..createSync(recursive: true);
    final target = File(p.join(dir.path, _safe(fileName)));
    if (target.existsSync()) await target.delete();
    return source.copy(target.path);
  }

  static String _safe(String name) => name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

  static Future<int> _dirSize(Directory dir) async {
    if (!dir.existsSync()) return 0;
    var size = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) size += await entity.length();
    }
    return size;
  }

  static Future<void> _deleteQuietly(File file) async {
    try {
      if (file.existsSync()) await file.delete();
    } on FileSystemException catch (e) {
      AppLogger.warning(_tag, 'Could not delete file', e.message);
    }
  }
}
