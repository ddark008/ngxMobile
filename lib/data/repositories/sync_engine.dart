import 'dart:async';

import 'package:drift/drift.dart';

import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';
import '../../core/utils/json.dart';
import '../../domain/models/custom_field.dart';
import '../../domain/models/document.dart';
import '../../domain/models/server.dart';
import '../../domain/models/sync_models.dart';
import '../../domain/sync/conflict_resolver.dart';
import '../api/paperless_api.dart';
import '../db/app_database.dart';
import '../db/mappers.dart';
import 'document_repository.dart';
import 'file_store.dart';
import 'label_repository.dart';

class SyncOptions {
  const SyncOptions({
    this.mirror = true,
    this.withContent = true,
    this.autoOfflineFavorites = true,
    this.offlineAll = false,
    this.allowBulkDownload = true,
    this.cacheLimitBytes = 500 * 1024 * 1024,
    this.forceFullReconcile = false,
  });

  final bool mirror;
  final bool withContent;
  final bool autoOfflineFavorites;

  /// Keep the files of all mirrored documents on the device.
  final bool offlineAll;

  /// False on mobile data with "Wi-Fi only": the bulk download waits.
  final bool allowBulkDownload;
  final int cacheLimitBytes;
  final bool forceFullReconcile;
}

class SyncReport {
  SyncReport();

  int pushed = 0;
  int conflicts = 0;
  int failed = 0;
  int mirrored = 0;
  int removed = 0;
  int filesRefreshed = 0;
  int filesDownloaded = 0;
  AppException? error;

  bool get ok => error == null;
}

/// Synchronises one server profile.
///
/// Order of a full run:
/// 1. push the outbox (pending local edits, conflict-checked),
/// 2. refresh labels,
/// 3. incremental metadata mirror (`modified__gt` the last run),
/// 4. deletion reconciliation (at most every 6 h),
/// 5. refresh stale offline files.
class SyncEngine {
  SyncEngine({
    required this.db,
    required this.api,
    required this.profileId,
    required this.documents,
    required this.labels,
    required this.files,
  });

  final AppDatabase db;
  final PaperlessApi api;
  final int profileId;
  final DocumentRepository documents;
  final LabelRepository labels;
  final FileStore files;

  static const _tag = 'Sync';
  static const _maxAttempts = 5;
  static const _kLastSuccess = 'sync.lastSuccess';
  static const _kMirrorModified = 'mirror.lastModified';
  static const _kReconciled = 'mirror.lastReconcile';

  static const _mirrorFields =
      'id,title,created,created_date,added,modified,correspondent,'
      'document_type,storage_path,tags,archive_serial_number,original_file_name,'
      'archived_file_name,mime_type,page_count,owner,user_can_change,notes,custom_fields';

  Future<DateTime?> lastSuccess() async {
    final raw = await db.readState(profileId, _kLastSuccess);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<SyncReport> syncAll(SyncOptions options, {void Function(String step)? onStep}) async {
    final report = SyncReport();
    try {
      onStep?.call('push');
      await pushPending(report);
      onStep?.call('labels');
      await labels.refresh();
      if (options.mirror) {
        onStep?.call('mirror');
        await _mirror(report, withContent: options.withContent);
        await _reconcile(report, force: options.forceFullReconcile);
      }
      onStep?.call('files');
      await _refreshOfflineFiles(report, options, onStep: onStep);
      await db.writeState(profileId, _kLastSuccess, DateTime.now().toIso8601String());
    } on AppException catch (e) {
      report.error = e;
      AppLogger.warning(_tag, 'Sync aborted', e);
    } catch (e, st) {
      report.error = AppException.from(e);
      AppLogger.error(_tag, 'Sync failed', e, st);
    }
    return report;
  }

  // ---------------------------------------------------------------------------
  // Outbox
  // ---------------------------------------------------------------------------

  Stream<List<PendingChange>> watchPending() {
    final p = db.pendingChanges;
    final d = db.cachedDocuments;
    final query =
        db.select(p).join([leftOuterJoin(d, d.profileId.equalsExp(p.profileId) & d.id.equalsExp(p.documentId))])
          ..where(p.profileId.equals(profileId))
          ..orderBy([OrderingTerm.asc(p.createdAt)]);
    return query.watch().map(
      (rows) => rows.map((r) {
        final change = r.readTable(p);
        final base = PendingChange.decodeMap(change.base);
        return change.toDomain(title: r.readTableOrNull(d)?.title ?? asTitle(base['title']));
      }).toList(),
    );
  }

  static String? asTitle(Object? v) => v is String ? v : null;

  /// Sends all pending changes. Stops early when the server is unreachable.
  Future<void> pushPending([SyncReport? report]) async {
    final rows =
        await (db.select(db.pendingChanges)
              ..where((t) => t.profileId.equals(profileId) & t.state.equals(PendingChangeState.pending.name))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();
    for (final row in rows) {
      final change = row.toDomain();
      try {
        final outcome = await _push(change);
        switch (outcome) {
          case _PushOutcome.done:
            report?.pushed++;
          case _PushOutcome.conflict:
            report?.conflicts++;
        }
      } on AppException catch (e) {
        if (e.isConnectivityProblem) rethrow;
        final attempts = change.attempts + 1;
        final permanent =
            e.kind == AppErrorKind.validation ||
            e.kind == AppErrorKind.forbidden ||
            e.kind == AppErrorKind.unauthorized ||
            attempts >= _maxAttempts;
        await (db.update(db.pendingChanges)..where((t) => t.id.equals(change.id))).write(
          PendingChangesCompanion(
            attempts: Value(attempts),
            lastError: Value(e.message ?? e.kind.name),
            state: Value(permanent ? PendingChangeState.failed.name : PendingChangeState.pending.name),
          ),
        );
        if (permanent) report?.failed++;
        AppLogger.warning(_tag, 'Change ${change.id} for document ${change.documentId} failed', e);
      }
    }
  }

  Future<_PushOutcome> _push(PendingChange change) async {
    PaperlessDocument server;
    try {
      server = await api.getDocument(change.documentId);
    } on AppException catch (e) {
      if (e.kind == AppErrorKind.notFound) {
        // Deleted on the server: an update has nothing to apply to, a delete
        // is already done. Either way the change is obsolete.
        AppLogger.info(_tag, 'Document ${change.documentId} no longer exists on server');
        await _complete(change);
        await documents.removeFromCache([change.documentId]);
        return _PushOutcome.done;
      }
      rethrow;
    }

    if (change.type == PendingChangeType.delete) {
      if (!ConflictResolver.isDeleteSafe(baseModified: change.baseModified, serverModified: server.modified)) {
        await _markConflict(change, {'modified': server.modified?.toIso8601String()});
        await documents.cacheDocuments([server], withContent: true);
        return _PushOutcome.conflict;
      }
      await api.deleteDocument(change.documentId);
      await _complete(change);
      return _PushOutcome.done;
    }

    final outcome = ConflictResolver.merge(local: change.changes, base: change.base, server: server.editableValues());
    switch (outcome) {
      case MergeApply(:final patch):
        final updated = patch.isEmpty ? server : await api.updateDocument(change.documentId, patch);
        await _complete(change);
        await documents.cacheDocuments([updated], withContent: true);
        return _PushOutcome.done;
      case MergeConflict(:final conflicts):
        await _markConflict(change, {for (final e in conflicts.entries) e.key: e.value.$2});
        return _PushOutcome.conflict;
    }
  }

  Future<void> _complete(PendingChange change) =>
      (db.delete(db.pendingChanges)..where((t) => t.id.equals(change.id))).go();

  Future<void> _markConflict(PendingChange change, Map<String, Object?> serverValues) =>
      (db.update(db.pendingChanges)..where((t) => t.id.equals(change.id))).write(
        PendingChangesCompanion(
          state: Value(PendingChangeState.conflict.name),
          serverValues: Value(encodeMap(serverValues)),
        ),
      );

  /// Applies the user's decision for a conflicting change.
  Future<void> resolveConflict(PendingChange change, ConflictChoice choice) async {
    if (change.type == PendingChangeType.delete) {
      if (choice == ConflictChoice.keepLocal) {
        await api.deleteDocument(change.documentId);
        await documents.removeFromCache([change.documentId]);
      } else {
        await documents.refreshDocument(change.documentId);
      }
      await _complete(change);
      return;
    }

    final server = await api.getDocument(change.documentId);
    final outcome = ConflictResolver.merge(local: change.changes, base: change.base, server: server.editableValues());
    final Map<String, Object?>? patch = switch (outcome) {
      MergeApply(:final patch) => choice == ConflictChoice.keepServer ? null : patch,
      MergeConflict() => ConflictResolver.resolve(choice, local: change.changes, conflict: outcome),
    };
    final updated = patch == null || patch.isEmpty ? server : await api.updateDocument(change.documentId, patch);
    await _complete(change);
    await documents.cacheDocuments([updated], withContent: true);
  }

  /// Puts a failed change back into the queue.
  Future<void> retry(PendingChange change) =>
      (db.update(db.pendingChanges)..where((t) => t.id.equals(change.id))).write(
        PendingChangesCompanion(
          state: Value(PendingChangeState.pending.name),
          attempts: const Value(0),
          lastError: const Value(null),
        ),
      );

  /// Drops a local change and restores the server version.
  Future<void> discard(PendingChange change) async {
    await _complete(change);
    try {
      await documents.refreshDocument(change.documentId);
    } on AppException catch (e) {
      AppLogger.info(_tag, 'Could not refresh discarded document', e);
    }
  }

  // ---------------------------------------------------------------------------
  // Mirror
  // ---------------------------------------------------------------------------

  Future<void> _mirror(SyncReport report, {required bool withContent}) async {
    final since = await db.readState(profileId, _kMirrorModified);
    DateTime? newest = since == null ? null : DateTime.tryParse(since);
    var page = 1;
    while (true) {
      final result = await api.getDocumentsRaw({
        'ordering': 'modified',
        'page': page,
        'page_size': 100,
        'modified__gt': ?since,
        'fields': withContent ? '$_mirrorFields,content' : _mirrorFields,
      });
      // Don't let server data overwrite documents with unsent local edits.
      final pendingIds = await _pendingDocumentIds();
      final docs = result.results.where((d) => !pendingIds.contains(d.id)).toList();
      await documents.cacheDocuments(docs, withContent: withContent);
      report.mirrored += docs.length;
      for (final d in result.results) {
        if (d.modified != null && (newest == null || d.modified!.isAfter(newest))) newest = d.modified;
      }
      if (!result.hasNext) break;
      page++;
    }
    if (newest != null) {
      await db.writeState(profileId, _kMirrorModified, newest.toUtc().toIso8601String());
    }
  }

  Future<void> _reconcile(SyncReport report, {bool force = false}) async {
    final last = DateTime.tryParse(await db.readState(profileId, _kReconciled) ?? '');
    if (!force && last != null && DateTime.now().difference(last) < const Duration(hours: 6)) return;
    final serverIds = await api.getAllDocumentIds();
    final rows =
        await (db.selectOnly(db.cachedDocuments)
              ..addColumns([db.cachedDocuments.id])
              ..where(db.cachedDocuments.profileId.equals(profileId)))
            .get();
    final localIds = rows.map((r) => r.read(db.cachedDocuments.id)!).toSet();
    final pending = await _pendingDocumentIds();
    final gone = localIds.difference(serverIds).difference(pending);
    if (gone.isNotEmpty) {
      await documents.removeFromCache(gone);
      for (final id in gone) {
        await files.remove(profileId, id);
      }
      await (db.delete(db.favorites)..where((t) => t.profileId.equals(profileId) & t.documentId.isIn(gone))).go();
      report.removed += gone.length;
    }
    await db.writeState(profileId, _kReconciled, DateTime.now().toIso8601String());
  }

  Future<Set<int>> _pendingDocumentIds() async {
    final rows = await (db.select(db.pendingChanges)..where((t) => t.profileId.equals(profileId))).get();
    return rows.map((r) => r.documentId).toSet();
  }

  Future<void> _refreshOfflineFiles(
    SyncReport report,
    SyncOptions options, {
    void Function(String step)? onStep,
  }) async {
    if (options.autoOfflineFavorites) {
      for (final id in await documents.favoriteIds()) {
        final doc = await documents.getCached(id);
        if (doc != null) await files.pin(api, profileId, doc);
      }
    }
    for (final row in await files.pinnedFiles(profileId)) {
      final doc = await documents.getCached(row.documentId);
      if (doc == null) continue;
      final stale = doc.modified != null && row.sourceModified != null && doc.modified!.isAfter(row.sourceModified!);
      if (stale) {
        await files.pin(api, profileId, doc);
        report.filesRefreshed++;
      }
    }
    if (options.offlineAll && options.mirror) {
      if (options.allowBulkDownload) await _downloadAll(report, onStep: onStep);
      // All files are meant to stay: no eviction while "all offline" is on.
      return;
    }
    await files.enforceCacheLimit(options.cacheLimitBytes);
  }

  /// Downloads missing and outdated files of all mirrored documents, newest
  /// first. Each finished file is kept, so an interrupted run (background
  /// time limit, connection lost) continues where it stopped next time.
  Future<void> _downloadAll(SyncReport report, {void Function(String step)? onStep}) async {
    final ids = await files.idsWithoutCurrentFile(profileId);
    for (final (i, id) in ids.indexed) {
      onStep?.call('download:${i + 1}/${ids.length}');
      final doc = await documents.getCached(id);
      if (doc == null) continue;
      try {
        await files.obtain(api, profileId, doc);
        report.filesDownloaded++;
      } on AppException catch (e) {
        // Offline or out of space: stop and continue during the next sync.
        if (e.isConnectivityProblem || e.kind == AppErrorKind.local) rethrow;
        AppLogger.warning(_tag, 'Document $id not downloaded', e.kind.name);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Bulk operations
  // ---------------------------------------------------------------------------

  /// Bulk edit: uses the server's bulk API when online; falls back to
  /// per-document queued edits when offline so the change is not lost.
  Future<bool> bulkEdit(List<PaperlessDocument> docs, BulkMethod method, Map<String, Object?> parameters) async {
    try {
      final taskId = await api.bulkEdit(docs.map((d) => d.id).toList(), method, parameters);
      // Show the result immediately; it is replaced by the server state below.
      await documents.cacheDocuments([
        for (final d in docs) d.applyFields(_bulkToFields(d, method, parameters)),
      ], withContent: false);
      // Paperless-ngx 3.x processes bulk edits in its task queue.
      final task = taskId == null ? null : await api.waitForTask(taskId);
      if (task != null && task.state == TaskState.failure) {
        throw AppException(AppErrorKind.server, message: task.message ?? 'Bulk edit failed');
      }
      if (taskId == null || (task?.isFinished ?? false)) {
        final refreshed = await api.getDocuments(
          extraParams: {'id__in': docs.map((d) => d.id).join(',')},
          pageSize: docs.length,
        );
        await documents.cacheDocuments(refreshed.results, withContent: false);
      }
      return true;
    } on AppException catch (e) {
      if (!e.isConnectivityProblem) rethrow;
    }
    for (final doc in docs) {
      await documents.queueUpdate(doc, _bulkToFields(doc, method, parameters));
    }
    return false;
  }

  /// Page operations (rotate, delete pages, merge, split) need the server:
  /// Paperless-ngx edits the PDF in its task queue. Waits until the server
  /// finished; for rotate and delete pages also until the changed document is
  /// available, which then replaces the local copy (new thumbnail and file).
  /// Merge and split create new documents that the server consumes
  /// afterwards like uploads.
  Future<void> editPages(
    List<PaperlessDocument> docs,
    BulkMethod method,
    Map<String, Object?> parameters, {
    Duration versionTimeout = const Duration(seconds: 90),
    Duration pollInterval = const Duration(seconds: 1),
  }) async {
    final waitsForVersion = method == BulkMethod.rotate || method == BulkMethod.deletePages;
    // The server state right before the edit; the local copy may be older.
    final baselines = waitsForVersion
        ? [for (final d in docs) await api.getDocument(d.id)]
        : const <PaperlessDocument>[];
    final taskId = await api.bulkEdit(docs.map((d) => d.id).toList(), method, parameters);
    if (taskId != null) {
      final task = await api.waitForTask(taskId, timeout: const Duration(minutes: 3));
      if (task != null && task.state == TaskState.failure) {
        throw AppException(AppErrorKind.server, message: task.message ?? 'PDF edit failed');
      }
    }
    if (!waitsForVersion) return;
    final deadline = DateTime.now().add(versionTimeout);
    final removedPages = method == BulkMethod.deletePages ? asIntList(parameters['pages']).toSet().length : 0;
    for (final doc in baselines) {
      // The new file version is written by a follow-up task. Wait until the
      // document changed (and lost the deleted pages), then until it is
      // stable, so the cached copy, thumbnail and file are final.
      PaperlessDocument? previous;
      while (true) {
        final current = await api.getDocument(doc.id);
        final changed =
            current.modified != doc.modified &&
            (removedPages == 0 || doc.pageCount == null || current.pageCount == doc.pageCount! - removedPages);
        final stable = changed && previous != null && previous.modified == current.modified;
        if (stable || DateTime.now().isAfter(deadline)) {
          await documents.cacheDocuments([current], withContent: true);
          break;
        }
        previous = changed ? current : null;
        await Future<void>.delayed(pollInterval);
      }
    }
  }

  static Map<String, Object?> _bulkToFields(PaperlessDocument doc, BulkMethod method, Map<String, Object?> p) {
    Set<int> ids(Object? v) => v is List ? v.whereType<int>().toSet() : const {};
    switch (method) {
      case BulkMethod.setCorrespondent:
        return {DocumentField.correspondent: p['correspondent']};
      case BulkMethod.setDocumentType:
        return {DocumentField.documentType: p['document_type']};
      case BulkMethod.setStoragePath:
        return {DocumentField.storagePath: p['storage_path']};
      case BulkMethod.addTag:
        return {
          DocumentField.tags: ({...doc.tagIds, p['tag']! as int}.toList()..sort()),
        };
      case BulkMethod.removeTag:
        return {DocumentField.tags: (doc.tagIds.where((t) => t != p['tag']).toList()..sort())};
      case BulkMethod.modifyTags:
        final tags = {...doc.tagIds, ...ids(p['add_tags'])}.difference(ids(p['remove_tags']));
        return {DocumentField.tags: tags.toList()..sort()};
      case BulkMethod.modifyCustomFields:
        final values = customFieldMap(doc.editableValues()[DocumentField.customFields]);
        final add = asMap(p['add_custom_fields']);
        for (final e in add.entries) {
          if (int.tryParse(e.key) case final id?) values[id] = e.value;
        }
        for (final id in asIntList(p['remove_custom_fields'])) {
          values.remove(id);
        }
        return {
          DocumentField.customFields: customFieldsToJson(values.entries.map((e) => CustomFieldValue(e.key, e.value))),
        };
      case BulkMethod.delete:
      case BulkMethod.reprocess:
      case BulkMethod.rotate:
      case BulkMethod.deletePages:
      case BulkMethod.merge:
      case BulkMethod.split:
        throw ArgumentError('$method cannot be queued');
    }
  }
}

enum _PushOutcome { done, conflict }
