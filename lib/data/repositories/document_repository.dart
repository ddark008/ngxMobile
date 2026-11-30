import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';
import '../../domain/models/custom_field.dart';
import '../../domain/models/document.dart';
import '../../domain/models/document_filter.dart';
import '../../domain/models/sync_models.dart';
import '../api/paperless_api.dart';
import '../db/app_database.dart';
import '../db/mappers.dart';

class DocumentPage {
  const DocumentPage({required this.items, required this.total, required this.hasMore, required this.fromCache});

  final List<PaperlessDocument> items;
  final int total;
  final bool hasMore;

  /// True when the server was unreachable and local data was returned.
  final bool fromCache;
}

/// Access to documents of one server profile. Online-first for reads with a
/// transparent fallback to the local mirror; writes go through the outbox
/// ([PendingChanges]) so they work offline and are conflict-checked.
class DocumentRepository {
  DocumentRepository({required this.db, required this.api, required this.profileId});

  final AppDatabase db;
  final PaperlessApi api;
  final int profileId;

  static const _tag = 'Documents';

  // ---------------------------------------------------------------------------
  // Reading
  // ---------------------------------------------------------------------------

  Future<DocumentPage> fetchPage(
    DocumentFilter filter, {
    required int page,
    int pageSize = 25,
    Set<int> inboxTagIds = const {},
    bool forceOffline = false,
  }) async {
    if (!forceOffline) {
      try {
        final result = await api.getDocuments(filter: filter, page: page, pageSize: pageSize);
        await cacheDocuments(result.results, withContent: false);
        return DocumentPage(
          items: await _applyPendingOverlay(result.results),
          total: result.count,
          hasMore: result.hasNext,
          fromCache: false,
        );
      } on AppException catch (e) {
        if (!e.isConnectivityProblem) rethrow;
        AppLogger.info(_tag, 'Server unreachable, using local data');
      }
    }
    final offset = (page - 1) * pageSize;
    final items = await queryLocal(filter, offset: offset, limit: pageSize + 1, inboxTagIds: inboxTagIds);
    final total = await countLocal(filter, inboxTagIds: inboxTagIds);
    return DocumentPage(
      items: items.take(pageSize).toList(),
      total: total,
      hasMore: items.length > pageSize,
      fromCache: true,
    );
  }

  /// Local edits that have not reached the server yet must stay visible even
  /// when a fresh server list is shown.
  Future<List<PaperlessDocument>> _applyPendingOverlay(List<PaperlessDocument> docs) async {
    if (docs.isEmpty) return docs;
    final pending = await (db.select(
      db.pendingChanges,
    )..where((t) => t.profileId.equals(profileId) & t.documentId.isIn(docs.map((d) => d.id)))).get();
    if (pending.isEmpty) return docs;
    final deleted = <int>{};
    final changes = <int, Map<String, Object?>>{};
    for (final p in pending) {
      if (p.type == PendingChangeType.delete.name) {
        deleted.add(p.documentId);
      } else {
        changes.putIfAbsent(p.documentId, () => {}).addAll(PendingChange.decodeMap(p.changes));
      }
    }
    return [
      for (final d in docs)
        if (!deleted.contains(d.id)) changes.containsKey(d.id) ? d.applyFields(changes[d.id]!) : d,
    ];
  }

  Expression<bool> _localWhere($CachedDocumentsTable t, DocumentFilter filter, Set<int> inboxTagIds) {
    Expression<bool> where = t.profileId.equals(profileId);
    final text = filter.text.trim();
    if (text.isNotEmpty) {
      final like = '%${text.replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
      // Full-text syntax is not available offline: approximate with substring
      // matching on title and stored OCR content.
      where =
          where &
          (filter.searchMode == SearchMode.title ? t.title.like(like) : (t.title.like(like) | t.content.like(like)));
    }
    for (final id in filter.tagIds) {
      where = where & t.tagIds.like('%,$id,%');
    }
    for (final id in filter.excludedTagIds) {
      where = where & t.tagIds.like('%,$id,%').not();
    }
    if (filter.inboxOnly) {
      if (inboxTagIds.isEmpty) return const Constant(false);
      where = where & inboxTagIds.map((id) => t.tagIds.like('%,$id,%')).reduce((a, b) => a | b);
    }
    if (filter.correspondentIds.isNotEmpty) where = where & t.correspondentId.isIn(filter.correspondentIds);
    if (filter.documentTypeIds.isNotEmpty) where = where & t.documentTypeId.isIn(filter.documentTypeIds);
    if (filter.storagePathIds.isNotEmpty) where = where & t.storagePathId.isIn(filter.storagePathIds);
    if (filter.createdFrom != null) where = where & t.created.isBiggerOrEqualValue(filter.createdFrom!);
    if (filter.createdTo != null) {
      where = where & t.created.isSmallerThanValue(filter.createdTo!.add(const Duration(days: 1)));
    }
    if (filter.addedFrom != null) where = where & t.added.isBiggerOrEqualValue(filter.addedFrom!);
    if (filter.addedTo != null) {
      where = where & t.added.isSmallerThanValue(filter.addedTo!.add(const Duration(days: 1)));
    }
    for (final c in filter.customFields) {
      where = where & customFieldExpression(t.actualTableName, c);
    }
    return where;
  }

  static String _likeEscape(String s) => s.replaceAll('!', '!!').replaceAll('%', '!%').replaceAll('_', '!_');

  /// SQL for one custom field criterion on the JSON column (SQLite JSON1),
  /// mirroring the server's `custom_field_query` semantics. Values are
  /// embedded as escaped literals.
  @visibleForTesting
  static Expression<bool> customFieldExpression(String table, CustomFieldCondition c) {
    String lit(Object? v) => switch (v) {
      final num n => '$n',
      final bool b => b ? '1' : '0',
      _ => "'${'$v'.replaceAll("'", "''")}'",
    };
    const value = r"json_extract(cf.value, '$.value')";
    // Monetary values are strings such as "EUR12.50": strip the currency.
    const number = "CAST(ltrim($value, 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz ') AS REAL)";
    final v = c.value;
    final test = switch (c.op) {
      CustomFieldOp.exists => '1',
      CustomFieldOp.contains => "lower($value) LIKE ${lit('%${_likeEscape('$v'.toLowerCase())}%')} ESCAPE '!'",
      CustomFieldOp.exact => '$value = ${lit(v)}',
      CustomFieldOp.anyOf => '$value IN (${(v is List ? v : [v]).map(lit).join(', ')})',
      CustomFieldOp.gte => v is num ? '$number >= $v' : '$value >= ${lit(v)}',
      CustomFieldOp.lte => v is num ? '$number <= $v' : '$value <= ${lit(v)}',
    };
    return CustomExpression<bool>(
      'EXISTS (SELECT 1 FROM json_each($table.custom_fields) cf '
      "WHERE json_extract(cf.value, '\$.field') = ${c.fieldId} AND $test)",
    );
  }

  Future<List<PaperlessDocument>> queryLocal(
    DocumentFilter filter, {
    int offset = 0,
    int limit = 50,
    Set<int> inboxTagIds = const {},
  }) async {
    final query = db.select(db.cachedDocuments)
      ..where((t) => _localWhere(t, filter, inboxTagIds))
      ..limit(limit, offset: offset);
    final mode = filter.sortDescending ? OrderingMode.desc : OrderingMode.asc;
    query.orderBy([
      (t) => switch (filter.effectiveSortField) {
        SortField.added => OrderingTerm(expression: t.added, mode: mode),
        SortField.modified => OrderingTerm(expression: t.modified, mode: mode),
        SortField.title => OrderingTerm(expression: t.title.lower(), mode: mode),
        SortField.archiveSerialNumber => OrderingTerm(expression: t.archiveSerialNumber, mode: mode),
        _ => OrderingTerm(expression: t.created, mode: mode),
      },
      (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
    ]);
    final rows = await query.get();
    return rows.map((r) => r.toDomain()).toList();
  }

  Future<int> countLocal(DocumentFilter filter, {Set<int> inboxTagIds = const {}}) async {
    final t = db.cachedDocuments;
    final count = t.id.count();
    final row =
        await (db.selectOnly(t)
              ..addColumns([count])
              ..where(_localWhere(t, filter, inboxTagIds)))
            .getSingle();
    return row.read(count) ?? 0;
  }

  /// Finds the document with an archive serial number: local mirror first
  /// (works offline), then the server.
  Future<PaperlessDocument?> findByAsn(int asn) async {
    final row =
        await (db.select(db.cachedDocuments)
              ..where((t) => t.profileId.equals(profileId) & t.archiveSerialNumber.equals(asn))
              ..limit(1))
            .getSingleOrNull();
    if (row != null) return row.toDomain();
    try {
      final page = await api.getDocuments(extraParams: {'archive_serial_number': '$asn'}, pageSize: 1);
      final doc = page.results.where((d) => d.archiveSerialNumber == asn).firstOrNull;
      if (doc != null) await cacheDocuments([doc], withContent: false);
      return doc;
    } on AppException catch (e) {
      if (e.isConnectivityProblem) return null;
      rethrow;
    }
  }

  Stream<PaperlessDocument?> watchDocument(int id) => (db.select(
    db.cachedDocuments,
  )..where((t) => t.profileId.equals(profileId) & t.id.equals(id))).watchSingleOrNull().map((row) => row?.toDomain());

  Future<PaperlessDocument?> getCached(int id) async {
    final row = await (db.select(
      db.cachedDocuments,
    )..where((t) => t.profileId.equals(profileId) & t.id.equals(id))).getSingleOrNull();
    return row?.toDomain();
  }

  /// Fetches the full document (including content) and updates the cache.
  /// Pending local edits are preserved in the cache.
  Future<PaperlessDocument> refreshDocument(int id) async {
    try {
      final doc = await api.getDocument(id);
      final overlaid = (await _applyPendingOverlay([doc])).firstOrNull ?? doc;
      await cacheDocuments([overlaid], withContent: true);
      return overlaid;
    } on AppException catch (e) {
      if (e.kind == AppErrorKind.notFound) {
        await removeFromCache([id]);
      }
      rethrow;
    }
  }

  Future<void> cacheDocuments(List<PaperlessDocument> docs, {required bool withContent}) async {
    if (docs.isEmpty) return;
    await db.batch((b) {
      for (final d in docs) {
        b.insert(
          db.cachedDocuments,
          d.toCompanion(profileId, withContent: withContent),
          onConflict: DoUpdate((_) => d.toCompanion(profileId, withContent: withContent)),
        );
      }
    });
  }

  Future<void> removeFromCache(Iterable<int> ids) =>
      (db.delete(db.cachedDocuments)..where((t) => t.profileId.equals(profileId) & t.id.isIn(ids))).go();

  Future<int> cachedCount() async {
    final t = db.cachedDocuments;
    final count = t.id.count();
    final row =
        await (db.selectOnly(t)
              ..addColumns([count])
              ..where(t.profileId.equals(profileId)))
            .getSingle();
    return row.read(count) ?? 0;
  }

  // ---------------------------------------------------------------------------
  // Favorites & recently opened (local only)
  // ---------------------------------------------------------------------------

  Stream<List<PaperlessDocument>> watchFavorites() {
    final f = db.favorites;
    final d = db.cachedDocuments;
    final query = db.select(f).join([innerJoin(d, d.profileId.equalsExp(f.profileId) & d.id.equalsExp(f.documentId))])
      ..where(f.profileId.equals(profileId))
      ..orderBy([OrderingTerm.desc(f.createdAt)]);
    return query.watch().map((rows) => rows.map((r) => r.readTable(d).toDomain()).toList());
  }

  Stream<Set<int>> watchFavoriteIds() => (db.select(
    db.favorites,
  )..where((t) => t.profileId.equals(profileId))).watch().map((rows) => rows.map((r) => r.documentId).toSet());

  Future<List<int>> favoriteIds() async {
    final rows = await (db.select(db.favorites)..where((t) => t.profileId.equals(profileId))).get();
    return rows.map((r) => r.documentId).toList();
  }

  Future<void> setFavorite(int documentId, bool favorite) async {
    if (favorite) {
      await db
          .into(db.favorites)
          .insertOnConflictUpdate(FavoritesCompanion.insert(profileId: profileId, documentId: documentId));
    } else {
      await (db.delete(
        db.favorites,
      )..where((t) => t.profileId.equals(profileId) & t.documentId.equals(documentId))).go();
    }
  }

  Future<void> recordOpened(int documentId) async {
    await db
        .into(db.recentDocuments)
        .insertOnConflictUpdate(
          RecentDocumentsCompanion.insert(profileId: profileId, documentId: documentId, openedAt: DateTime.now()),
        );
    // Keep the list short.
    await db.customStatement(
      'DELETE FROM recent_documents WHERE profile_id = ? AND document_id NOT IN '
      '(SELECT document_id FROM recent_documents WHERE profile_id = ? ORDER BY opened_at DESC LIMIT 50)',
      [profileId, profileId],
    );
  }

  Stream<List<PaperlessDocument>> watchRecent({int limit = 10}) {
    final r = db.recentDocuments;
    final d = db.cachedDocuments;
    final query = db.select(r).join([innerJoin(d, d.profileId.equalsExp(r.profileId) & d.id.equalsExp(r.documentId))])
      ..where(r.profileId.equals(profileId))
      ..orderBy([OrderingTerm.desc(r.openedAt)])
      ..limit(limit);
    return query.watch().map((rows) => rows.map((row) => row.readTable(d).toDomain()).toList());
  }

  // ---------------------------------------------------------------------------
  // Writing (through the outbox)
  // ---------------------------------------------------------------------------

  /// Records an edit of [doc]. Only fields whose value actually changed are
  /// stored. Several edits of the same document are combined, keeping the
  /// oldest base value so the three-way merge stays correct.
  Future<void> queueUpdate(PaperlessDocument doc, Map<String, Object?> newValues) async {
    final current = doc.editableValues();
    final changed = <String, Object?>{
      for (final e in newValues.entries)
        if (!_equal(current[e.key], e.value)) e.key: e.value,
    };
    if (changed.isEmpty) return;

    await db.transaction(() async {
      final existing =
          await (db.select(db.pendingChanges)..where(
                (t) =>
                    t.profileId.equals(profileId) &
                    t.documentId.equals(doc.id) &
                    t.type.equals(PendingChangeType.update.name) &
                    t.state.equals(PendingChangeState.pending.name),
              ))
              .getSingleOrNull();
      if (existing == null) {
        await db
            .into(db.pendingChanges)
            .insert(
              PendingChangesCompanion.insert(
                profileId: profileId,
                documentId: doc.id,
                type: PendingChangeType.update.name,
                changes: Value(encodeMap(changed)),
                base: Value(encodeMap({for (final k in changed.keys) k: current[k]})),
                baseModified: Value(doc.modified),
              ),
            );
      } else {
        final changes = {...PendingChange.decodeMap(existing.changes), ...changed};
        final base = {for (final k in changed.keys) k: current[k], ...PendingChange.decodeMap(existing.base)};
        await (db.update(db.pendingChanges)..where((t) => t.id.equals(existing.id))).write(
          PendingChangesCompanion(changes: Value(encodeMap(changes)), base: Value(encodeMap(base))),
        );
      }
      // Optimistic local update.
      await cacheDocuments([doc.applyFields(changed)], withContent: false);
    });
  }

  Future<void> queueDelete(List<PaperlessDocument> docs) => db.transaction(() async {
    for (final doc in docs) {
      // A delete supersedes pending edits of the same document.
      await (db.delete(
        db.pendingChanges,
      )..where((t) => t.profileId.equals(profileId) & t.documentId.equals(doc.id))).go();
      await db
          .into(db.pendingChanges)
          .insert(
            PendingChangesCompanion.insert(
              profileId: profileId,
              documentId: doc.id,
              type: PendingChangeType.delete.name,
              baseModified: Value(doc.modified),
              base: Value(encodeMap({'title': doc.title})),
            ),
          );
    }
    await removeFromCache(docs.map((d) => d.id));
    await (db.delete(
      db.favorites,
    )..where((t) => t.profileId.equals(profileId) & t.documentId.isIn(docs.map((d) => d.id)))).go();
  });

  static bool _equal(Object? a, Object? b) {
    if (a is List && b is List) {
      final sa = a.map((e) => '$e').toList()..sort();
      final sb = b.map((e) => '$e').toList()..sort();
      return sa.join(',') == sb.join(',');
    }
    if (a is String && b is String) return a.trim() == b.trim();
    return a == b;
  }
}
