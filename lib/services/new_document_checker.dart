import 'package:drift/drift.dart';

import '../core/logging/app_logger.dart';
import '../data/api/paperless_api.dart';
import '../data/db/app_database.dart';
import '../domain/models/document.dart';

/// Detects documents added since the last check.
///
/// * The first check after enabling only records a baseline – it never
///   floods the user with notifications for existing documents.
/// * Already notified ids are stored, so a document is reported once even if
///   checks overlap (foreground + background) or the baseline moves.
class NewDocumentChecker {
  NewDocumentChecker({required this.db, required this.api, required this.profileId});

  final AppDatabase db;
  final PaperlessApi api;
  final int profileId;

  static const _kBaseline = 'notify.baselineAdded';
  static const _tag = 'NewDocs';

  /// Returns documents that were not reported before and marks them as
  /// reported.
  Future<List<PaperlessDocument>> check() async {
    final baselineRaw = await db.readState(profileId, _kBaseline);
    if (baselineRaw == null) {
      await resetBaseline();
      return const [];
    }
    final result = await api.getDocumentsRaw({
      'ordering': '-added',
      'page_size': 50,
      'added__gt': baselineRaw,
      'fields': 'id,title,added,correspondent,modified',
    });
    if (result.results.isEmpty) return const [];

    final ids = result.results.map((d) => d.id).toList();
    final known = await (db.select(
      db.notifiedDocuments,
    )..where((t) => t.profileId.equals(profileId) & t.documentId.isIn(ids))).get();
    final knownIds = known.map((k) => k.documentId).toSet();
    final fresh = result.results.where((d) => !knownIds.contains(d.id)).toList();

    final now = DateTime.now();
    await db.batch((b) {
      b.insertAll(
        db.notifiedDocuments,
        fresh.map((d) => NotifiedDocumentsCompanion.insert(profileId: profileId, documentId: d.id, notifiedAt: now)),
        mode: InsertMode.insertOrIgnore,
      );
    });
    final newest = result.results
        .map((d) => d.added)
        .whereType<DateTime>()
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    if (newest != null) {
      await db.writeState(profileId, _kBaseline, newest.toUtc().toIso8601String());
    }
    // Keep the table small: entries older than 90 days are irrelevant
    // because the baseline has long moved past them.
    await (db.delete(db.notifiedDocuments)..where(
          (t) =>
              t.profileId.equals(profileId) & t.notifiedAt.isSmallerThanValue(now.subtract(const Duration(days: 90))),
        ))
        .go();
    AppLogger.info(_tag, '${fresh.length} new document(s)');
    return fresh;
  }

  /// Sets the baseline to the newest existing document (or now).
  Future<void> resetBaseline() async {
    DateTime baseline = DateTime.now().toUtc();
    try {
      final latest = await api.getDocumentsRaw({'ordering': '-added', 'page_size': 1, 'fields': 'id,added'});
      final added = latest.results.firstOrNull?.added;
      if (added != null) baseline = added.toUtc();
    } catch (e) {
      AppLogger.info(_tag, 'Baseline from local clock', e);
    }
    await db.writeState(profileId, _kBaseline, baseline.toIso8601String());
  }
}
