import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Configured Paperless-ngx servers. Tokens are stored in secure storage.
@DataClassName('ServerProfileRow')
class ServerProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get baseUrl => text()();
  TextColumn get username => text().nullable()();
  IntColumn get apiVersion => integer().nullable()();
  TextColumn get serverVersion => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
}

/// Local mirror of document metadata (and optionally OCR content).
@DataClassName('CachedDocument')
class CachedDocuments extends Table {
  IntColumn get profileId => integer()();
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get content => text().nullable()();
  DateTimeColumn get created => dateTime().nullable()();
  DateTimeColumn get added => dateTime().nullable()();
  DateTimeColumn get modified => dateTime().nullable()();
  IntColumn get correspondentId => integer().nullable()();
  IntColumn get documentTypeId => integer().nullable()();
  IntColumn get storagePathId => integer().nullable()();

  /// Tag ids encoded as `,1,4,9,` so `LIKE '%,4,%'` filters work in SQL.
  TextColumn get tagIds => text().withDefault(const Constant(','))();
  IntColumn get archiveSerialNumber => integer().nullable()();
  TextColumn get originalFileName => text().nullable()();
  TextColumn get archivedFileName => text().nullable()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get pageCount => integer().nullable()();
  IntColumn get ownerId => integer().nullable()();
  BoolColumn get userCanChange => boolean().withDefault(const Constant(true))();
  IntColumn get notesCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get cachedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {profileId, id};
}

@DataClassName('CachedLabel')
class CachedLabels extends Table {
  IntColumn get profileId => integer()();

  /// [LabelKind.index]
  IntColumn get kind => integer()();
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get color => text().nullable()();
  TextColumn get textColor => text().nullable()();
  BoolColumn get isInboxTag => boolean().withDefault(const Constant(false))();
  IntColumn get documentCount => integer().nullable()();
  TextColumn get path => text().nullable()();
  BoolColumn get userCanChange => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {profileId, kind, id};
}

@DataClassName('FavoriteRow')
class Favorites extends Table {
  IntColumn get profileId => integer()();
  IntColumn get documentId => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {profileId, documentId};
}

@DataClassName('RecentDocumentRow')
class RecentDocuments extends Table {
  IntColumn get profileId => integer()();
  IntColumn get documentId => integer()();
  DateTimeColumn get openedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, documentId};
}

/// Downloaded document files. `pinned` files were explicitly made available
/// offline and are never evicted automatically; others are a cache.
@DataClassName('OfflineFileRow')
class OfflineFiles extends Table {
  IntColumn get profileId => integer()();
  IntColumn get documentId => integer()();
  TextColumn get filePath => text()();
  IntColumn get sizeBytes => integer()();
  DateTimeColumn get downloadedAt => dateTime()();
  DateTimeColumn get lastAccessedAt => dateTime()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();

  /// `modified` of the document when the file was downloaded.
  DateTimeColumn get sourceModified => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, documentId};
}

/// Outbox of local edits (see `ConflictResolver`).
@DataClassName('PendingChangeRow')
class PendingChanges extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId => integer()();
  IntColumn get documentId => integer()();

  /// [PendingChangeType.name]
  TextColumn get type => text()();

  /// JSON: field → new value.
  TextColumn get changes => text().withDefault(const Constant('{}'))();

  /// JSON: field → value before the edit.
  TextColumn get base => text().withDefault(const Constant('{}'))();
  DateTimeColumn get baseModified => dateTime().nullable()();

  /// [PendingChangeState.name]
  TextColumn get state => text().withDefault(const Constant('pending'))();

  /// JSON: server values of conflicting fields.
  TextColumn get serverValues => text().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('UploadJobRow')
class UploadJobs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId => integer()();
  TextColumn get filePath => text()();
  TextColumn get fileName => text()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get sizeBytes => integer().nullable()();

  /// JSON encoded [UploadMetadata].
  TextColumn get metadata => text().withDefault(const Constant('{}'))();

  /// [UploadState.name]
  TextColumn get state => text().withDefault(const Constant('queued'))();
  RealColumn get progress => real().withDefault(const Constant(0))();
  TextColumn get taskId => text().nullable()();
  IntColumn get documentId => integer().nullable()();
  TextColumn get error => text().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SearchHistoryRow')
class SearchHistory extends Table {
  IntColumn get profileId => integer()();
  TextColumn get query => text()();
  DateTimeColumn get usedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, query};
}

@DataClassName('SavedSearchRow')
class SavedSearches extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId => integer()();
  TextColumn get name => text()();

  /// JSON encoded [DocumentFilter].
  TextColumn get filter => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Documents that already triggered a "new document" notification.
@DataClassName('NotifiedDocumentRow')
class NotifiedDocuments extends Table {
  IntColumn get profileId => integer()();
  IntColumn get documentId => integer()();
  DateTimeColumn get notifiedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, documentId};
}

/// Per-profile key/value state of the sync engine.
@DataClassName('SyncStateRow')
class SyncState extends Table {
  IntColumn get profileId => integer()();
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, key};
}

@DriftDatabase(
  tables: [
    ServerProfiles,
    CachedDocuments,
    CachedLabels,
    Favorites,
    RecentDocuments,
    OfflineFiles,
    PendingChanges,
    UploadJobs,
    SearchHistory,
    SavedSearches,
    NotifiedDocuments,
    SyncState,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  static const databaseName = 'ngxmobile';

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_docs_created ON cached_documents (profile_id, created DESC)',
      );
      await customStatement('CREATE INDEX IF NOT EXISTS idx_docs_added ON cached_documents (profile_id, added DESC)');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_pending_profile ON pending_changes (profile_id, state)');
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() => driftDatabase(
    name: databaseName,
    // The background isolate (WorkManager) opens the same database.
    native: const DriftNativeOptions(shareAcrossIsolates: true, databaseDirectory: getApplicationSupportDirectory),
  );

  /// Removes everything stored for a server profile (used when a profile is
  /// deleted).
  Future<void> deleteProfileData(int profileId) => transaction(() async {
    for (final TableInfo<Table, Object?> table in [
      cachedDocuments,
      cachedLabels,
      favorites,
      recentDocuments,
      offlineFiles,
      pendingChanges,
      uploadJobs,
      searchHistory,
      savedSearches,
      notifiedDocuments,
      syncState,
    ]) {
      await customStatement('DELETE FROM ${table.actualTableName} WHERE profile_id = ?', [profileId]);
    }
    await (delete(serverProfiles)..where((t) => t.id.equals(profileId))).go();
  });

  Future<String?> readState(int profileId, String key) async {
    final row = await (select(
      syncState,
    )..where((t) => t.profileId.equals(profileId) & t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeState(int profileId, String key, String value) =>
      into(syncState).insertOnConflictUpdate(SyncStateCompanion.insert(profileId: profileId, key: key, value: value));
}
