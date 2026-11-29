import 'package:drift/drift.dart';

import '../../domain/models/document_filter.dart';
import '../db/app_database.dart';

class SavedSearch {
  const SavedSearch({required this.id, required this.name, required this.filter});

  final int id;
  final String name;
  final DocumentFilter filter;
}

/// Local search history and saved searches (per profile, never uploaded).
class SearchStore {
  SearchStore(this.db, this.profileId);

  final AppDatabase db;
  final int profileId;

  static const _historyLimit = 30;

  Stream<List<String>> watchHistory({int limit = 10}) =>
      (db.select(db.searchHistory)
            ..where((t) => t.profileId.equals(profileId))
            ..orderBy([(t) => OrderingTerm.desc(t.usedAt)])
            ..limit(limit))
          .watch()
          .map((rows) => rows.map((r) => r.query).toList());

  Future<void> addToHistory(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    await db
        .into(db.searchHistory)
        .insertOnConflictUpdate(SearchHistoryCompanion.insert(profileId: profileId, query: q, usedAt: DateTime.now()));
    await db.customStatement(
      'DELETE FROM search_history WHERE profile_id = ? AND query NOT IN '
      '(SELECT query FROM search_history WHERE profile_id = ? ORDER BY used_at DESC LIMIT $_historyLimit)',
      [profileId, profileId],
    );
  }

  Future<void> removeFromHistory(String query) =>
      (db.delete(db.searchHistory)..where((t) => t.profileId.equals(profileId) & t.query.equals(query))).go();

  Future<void> clearHistory() => (db.delete(db.searchHistory)..where((t) => t.profileId.equals(profileId))).go();

  Stream<List<SavedSearch>> watchSaved() =>
      (db.select(db.savedSearches)
            ..where((t) => t.profileId.equals(profileId))
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch()
          .map(
            (rows) =>
                rows.map((r) => SavedSearch(id: r.id, name: r.name, filter: DocumentFilter.decode(r.filter))).toList(),
          );

  Future<int> save(String name, DocumentFilter filter) => db
      .into(db.savedSearches)
      .insert(SavedSearchesCompanion.insert(profileId: profileId, name: name.trim(), filter: filter.encode()));

  Future<void> rename(int id, String name) => (db.update(
    db.savedSearches,
  )..where((t) => t.id.equals(id))).write(SavedSearchesCompanion(name: Value(name.trim())));

  Future<void> delete(int id) => (db.delete(db.savedSearches)..where((t) => t.id.equals(id))).go();
}
