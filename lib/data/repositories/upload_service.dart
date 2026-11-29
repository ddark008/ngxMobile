import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';
import '../../domain/models/label.dart';
import '../../domain/models/server.dart';
import '../../domain/models/sync_models.dart';
import '../api/paperless_api.dart';
import '../db/app_database.dart';
import '../db/mappers.dart';

/// File types Paperless-ngx can consume out of the box (images, PDF, text;
/// office formats require Tika/Gotenberg on the server).
const supportedUploadExtensions = [
  'pdf', 'png', 'jpg', 'jpeg', 'tif', 'tiff', 'gif', 'webp', 'txt', 'csv', 'md', 'eml', //
  'doc', 'docx', 'odt', 'rtf', 'xls', 'xlsx', 'ods', 'ppt', 'pptx', 'odp',
];

String? guessMimeType(String fileName) {
  final ext = p.extension(fileName).toLowerCase().replaceFirst('.', '');
  return switch (ext) {
    'pdf' => 'application/pdf',
    'png' => 'image/png',
    'jpg' || 'jpeg' => 'image/jpeg',
    'tif' || 'tiff' => 'image/tiff',
    'gif' => 'image/gif',
    'webp' => 'image/webp',
    'txt' || 'md' || 'csv' => 'text/plain',
    'eml' => 'message/rfc822',
    _ => null,
  };
}

typedef UploadFinished = Future<void> Function(UploadJob job);

/// Persistent upload queue.
///
/// Files are copied into the app's private storage when queued, so uploads
/// survive app restarts and the source (e.g. a shared file) may disappear.
/// After the upload the Paperless consumption task is polled until the
/// document exists or the server reports an error (e.g. duplicates).
class UploadService {
  UploadService({
    required this.db,
    required this.api,
    required this.profileId,
    required this.storageDir,
    this.onFinished,
    this.pollInterval = const Duration(seconds: 2),
    this.pollTimeout = const Duration(minutes: 3),
  });

  final AppDatabase db;
  final PaperlessApi api;
  final int profileId;
  final Directory storageDir;
  final UploadFinished? onFinished;
  final Duration pollInterval;
  final Duration pollTimeout;

  static const _tag = 'Upload';
  bool _running = false;

  Stream<List<UploadJob>> watchJobs() =>
      (db.select(db.uploadJobs)
            ..where((t) => t.profileId.equals(profileId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  /// Queues a file. [source] is copied; [deleteSource] removes the original
  /// afterwards (used for temporary scanner output).
  Future<int> enqueue(
    File source, {
    required String fileName,
    UploadMetadata metadata = const UploadMetadata(),
    bool deleteSource = false,
  }) async {
    final dir = Directory(p.join(storageDir.path, 'uploads'))..createSync(recursive: true);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final target = p.join(dir.path, '${stamp}_${fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')}');
    final copied = await source.copy(target);
    if (deleteSource) {
      try {
        await source.delete();
      } on FileSystemException catch (_) {}
    }
    return enqueueStream(copied, fileName: fileName, metadata: metadata, alreadyCopied: true);
  }

  /// Queues data that has already been written to [file] inside the upload
  /// directory (used for content:// streams).
  Future<int> enqueueStream(
    File file, {
    required String fileName,
    UploadMetadata metadata = const UploadMetadata(),
    bool alreadyCopied = false,
  }) async {
    final id = await db
        .into(db.uploadJobs)
        .insert(
          UploadJobsCompanion.insert(
            profileId: profileId,
            filePath: file.path,
            fileName: fileName,
            mimeType: Value(guessMimeType(fileName)),
            sizeBytes: Value(await file.length()),
            metadata: Value(encodeMap(metadata.toJson())),
          ),
        );
    AppLogger.info(_tag, 'Queued upload #$id');
    return id;
  }

  /// Where callers should write streamed files before [enqueueStream].
  File stagingFile(String fileName) {
    final dir = Directory(p.join(storageDir.path, 'uploads'))..createSync(recursive: true);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    return File(p.join(dir.path, '${stamp}_${fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')}'));
  }

  Future<void> _update(int id, UploadJobsCompanion values) => (db.update(
    db.uploadJobs,
  )..where((t) => t.id.equals(id))).write(values.copyWith(updatedAt: Value(DateTime.now())));

  /// Processes the queue sequentially. Safe to call repeatedly; concurrent
  /// calls return immediately.
  Future<void> process() async {
    if (_running) return;
    _running = true;
    try {
      // Jobs interrupted by an app kill are picked up again.
      await (db.update(db.uploadJobs)
            ..where((t) => t.profileId.equals(profileId) & t.state.equals(UploadState.uploading.name)))
          .write(UploadJobsCompanion(state: Value(UploadState.queued.name), progress: const Value(0)));

      while (true) {
        final row =
            await (db.select(db.uploadJobs)
                  ..where(
                    (t) =>
                        t.profileId.equals(profileId) &
                        t.state.isIn([UploadState.queued.name, UploadState.processing.name]),
                  )
                  ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
                  ..limit(1))
                .getSingleOrNull();
        if (row == null) break;
        final job = row.toDomain();
        final keepGoing = job.state == UploadState.processing ? await _poll(job) : await _upload(job);
        if (!keepGoing) break;
      }
    } finally {
      _running = false;
    }
  }

  /// Returns false if processing should stop (offline / still processing).
  Future<bool> _upload(UploadJob job) async {
    final file = File(job.filePath);
    if (!file.existsSync()) {
      await _fail(job, 'File no longer available');
      return true;
    }
    await _update(job.id, UploadJobsCompanion(state: Value(UploadState.uploading.name), progress: const Value(0)));
    var lastReported = 0.0;
    try {
      final taskId = await api.uploadDocument(
        job.filePath,
        fileName: job.fileName,
        metadata: job.metadata,
        onProgress: (sent, total) {
          if (total <= 0) return;
          final progress = sent / total;
          if (progress - lastReported >= 0.02 || progress >= 1) {
            lastReported = progress;
            unawaited(_update(job.id, UploadJobsCompanion(progress: Value(progress))));
          }
        },
      );
      await _update(
        job.id,
        UploadJobsCompanion(
          state: Value(UploadState.processing.name),
          progress: const Value(1),
          taskId: Value(taskId),
          attempts: Value(job.attempts + 1),
        ),
      );
      final refreshed = await (db.select(db.uploadJobs)..where((t) => t.id.equals(job.id))).getSingle();
      return await _poll(refreshed.toDomain());
    } on AppException catch (e) {
      if (e.isConnectivityProblem) {
        await _update(
          job.id,
          UploadJobsCompanion(
            state: Value(UploadState.queued.name),
            progress: const Value(0),
            attempts: Value(job.attempts + 1),
            error: Value(e.kind.name),
          ),
        );
        AppLogger.info(_tag, 'Upload #${job.id} postponed (offline)');
        return false;
      }
      await _fail(job, e.message ?? e.kind.name);
      return true;
    }
  }

  Future<bool> _poll(UploadJob job) async {
    final taskId = job.taskId;
    if (taskId == null) {
      await _fail(job, 'Missing task id');
      return true;
    }
    final deadline = DateTime.now().add(pollTimeout);
    while (DateTime.now().isBefore(deadline)) {
      PaperlessTask? task;
      try {
        task = await api.getTask(taskId);
      } on AppException catch (e) {
        if (e.isConnectivityProblem) return false;
        rethrow;
      }
      if (task != null && task.isFinished) {
        if (task.state == TaskState.success) {
          await _update(
            job.id,
            UploadJobsCompanion(
              state: Value(UploadState.done.name),
              documentId: Value(task.documentId),
              error: const Value(null),
            ),
          );
          await _deleteFile(job);
          AppLogger.info(_tag, 'Upload #${job.id} consumed as document ${task.documentId}');
          if (job.metadata.removeInboxTags && task.documentId != null) {
            await _removeInboxTags(task.documentId!);
          }
          await _notify(job.id);
        } else {
          await _fail(job, task.message ?? 'Consumption failed');
        }
        return true;
      }
      await Future<void>.delayed(pollInterval);
    }
    // Still processing (large file / busy server): keep the state and poll
    // again during the next run.
    AppLogger.info(_tag, 'Upload #${job.id} still processing');
    return false;
  }

  Future<void> _removeInboxTags(int documentId) async {
    try {
      final inbox = (await api.getLabels(LabelKind.tag)).where((t) => t.isInboxTag);
      for (final tag in inbox) {
        await api.bulkEdit([documentId], BulkMethod.removeTag, {'tag': tag.id});
      }
    } on AppException catch (e) {
      AppLogger.warning(_tag, 'Inbox tags not removed from document $documentId', e);
    }
  }

  Future<void> _fail(UploadJob job, String message) async {
    await _update(job.id, UploadJobsCompanion(state: Value(UploadState.failed.name), error: Value(message)));
    AppLogger.warning(_tag, 'Upload #${job.id} failed', message);
    await _notify(job.id);
  }

  Future<void> _notify(int id) async {
    if (onFinished == null) return;
    final row = await (db.select(db.uploadJobs)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row != null) await onFinished!(row.toDomain());
  }

  Future<void> retry(UploadJob job) => _update(
    job.id,
    UploadJobsCompanion(
      state: Value(
        job.taskId != null && job.state == UploadState.processing
            ? UploadState.processing.name
            : UploadState.queued.name,
      ),
      progress: const Value(0),
      error: const Value(null),
      taskId: job.state == UploadState.failed ? const Value(null) : Value(job.taskId),
    ),
  );

  Future<void> remove(UploadJob job) async {
    await _deleteFile(job);
    await (db.delete(db.uploadJobs)..where((t) => t.id.equals(job.id))).go();
  }

  Future<void> clearFinished() async {
    final rows = await (db.select(
      db.uploadJobs,
    )..where((t) => t.profileId.equals(profileId) & t.state.equals(UploadState.done.name))).get();
    for (final r in rows) {
      await remove(r.toDomain());
    }
  }

  Future<void> _deleteFile(UploadJob job) async {
    try {
      final f = File(job.filePath);
      if (f.existsSync()) await f.delete();
    } on FileSystemException catch (e) {
      AppLogger.warning(_tag, 'Could not delete upload file', e.message);
    }
  }
}
