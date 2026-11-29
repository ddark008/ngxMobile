import 'package:drift/drift.dart';

import '../../domain/models/server.dart';
import '../../domain/models/tls_config.dart';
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

  Future<TlsConfig> tls(int profileId) async => TlsConfig.tryDecode(await secure.readTls(profileId)) ?? TlsConfig.none;

  Future<void> setTls(int profileId, TlsConfig tls) =>
      tls.isEmpty ? secure.deleteTls(profileId) : secure.writeTls(profileId, tls.encode());

  Future<ServerProfile> create({
    required String name,
    required String baseUrl,
    required String token,
    required ServerInfo info,
    TlsConfig tls = TlsConfig.none,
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
    await setTls(id, tls);
    return (await byId(id))!;
  }

  Future<void> update(int id, {String? name, String? baseUrl, String? token, ServerInfo? info, TlsConfig? tls}) async {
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
    if (tls != null) await setTls(id, tls);
  }

  Future<void> touch(int id) => (db.update(
    db.serverProfiles,
  )..where((t) => t.id.equals(id))).write(ServerProfilesCompanion(lastUsedAt: Value(DateTime.now())));

  /// Deletes the profile, its token and all locally stored data.
  Future<void> delete(int id) async {
    await secure.deleteToken(id);
    await secure.deleteTls(id);
    await db.deleteProfileData(id);
  }
}
