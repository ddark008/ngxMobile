import 'package:drift/drift.dart';

import '../../domain/models/server.dart';
import '../api/paperless_api.dart';
import '../db/app_database.dart';
import '../db/mappers.dart';
import 'secure_store.dart';

/// Server profiles (stored in the database) and their tokens (secure storage).
class ProfileRepository {
  ProfileRepository({required this.db, required this.secure});

  final AppDatabase db;
  final SecureStore secure;

  Future<List<ServerProfile>> all() async {
    final rows = await (db.select(db.serverProfiles)..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
    return rows.map((r) => r.toDomain()).toList();
  }

  Stream<List<ServerProfile>> watchAll() => (db.select(
    db.serverProfiles,
  )..orderBy([(t) => OrderingTerm.asc(t.name)])).watch().map((rows) => rows.map((r) => r.toDomain()).toList());

  Future<ServerProfile?> byId(int id) async {
    final row = await (db.select(db.serverProfiles)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row?.toDomain();
  }

  Future<String?> token(int profileId) => secure.readToken(profileId);

  Future<ServerProfile> create({
    required String name,
    required String baseUrl,
    required String token,
    required ServerInfo info,
  }) async {
    final id = await db
        .into(db.serverProfiles)
        .insert(
          ServerProfilesCompanion.insert(
            name: name.trim(),
            baseUrl: normalizeServerUrl(baseUrl),
            username: Value(info.username),
            apiVersion: Value(info.negotiatedApiVersion),
            serverVersion: Value(info.serverVersion),
            lastUsedAt: Value(DateTime.now()),
          ),
        );
    await secure.writeToken(id, token);
    return (await byId(id))!;
  }

  Future<void> update(int id, {String? name, String? baseUrl, String? token, ServerInfo? info}) async {
    await (db.update(db.serverProfiles)..where((t) => t.id.equals(id))).write(
      ServerProfilesCompanion(
        name: name == null ? const Value.absent() : Value(name.trim()),
        baseUrl: baseUrl == null ? const Value.absent() : Value(normalizeServerUrl(baseUrl)),
        username: info == null ? const Value.absent() : Value(info.username),
        apiVersion: info == null ? const Value.absent() : Value(info.negotiatedApiVersion),
        serverVersion: info == null ? const Value.absent() : Value(info.serverVersion),
      ),
    );
    if (token != null) await secure.writeToken(id, token);
  }

  Future<void> touch(int id) => (db.update(
    db.serverProfiles,
  )..where((t) => t.id.equals(id))).write(ServerProfilesCompanion(lastUsedAt: Value(DateTime.now())));

  /// Deletes the profile, its token and all locally stored data.
  Future<void> delete(int id) async {
    await secure.deleteToken(id);
    await db.deleteProfileData(id);
  }
}
