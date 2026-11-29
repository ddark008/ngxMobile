import 'dart:ui';

import 'package:drift/drift.dart';

import '../../domain/models/label.dart';
import '../api/paperless_api.dart';
import '../db/app_database.dart';
import '../db/mappers.dart';

/// Tags, correspondents, document types and storage paths of one profile.
/// The local copy is replaced atomically on every refresh.
class LabelRepository {
  LabelRepository({required this.db, required this.api, required this.profileId});

  final AppDatabase db;
  final PaperlessApi api;
  final int profileId;

  Stream<LabelStore> watch() => (db.select(db.cachedLabels)..where((t) => t.profileId.equals(profileId))).watch().map(
    (rows) => LabelStore.fromLabels(rows.map((r) => r.toDomain())),
  );

  Future<LabelStore> load() async {
    final rows = await (db.select(db.cachedLabels)..where((t) => t.profileId.equals(profileId))).get();
    return LabelStore.fromLabels(rows.map((r) => r.toDomain()));
  }

  Future<void> refresh() async {
    final results = await Future.wait(LabelKind.values.map(api.getLabels));
    await db.transaction(() async {
      await (db.delete(db.cachedLabels)..where((t) => t.profileId.equals(profileId))).go();
      await db.batch((b) {
        for (final list in results) {
          b.insertAll(db.cachedLabels, list.map((l) => l.toCompanion(profileId)));
        }
      });
    });
  }

  Future<Label> create(LabelKind kind, {required String name, Color? color, bool isInbox = false, String? path}) async {
    final label = await api.createLabel(kind, {
      'name': name.trim(),
      if (kind == LabelKind.tag && color != null) 'color': toHexColor(color),
      if (kind == LabelKind.tag) 'is_inbox_tag': isInbox,
      if (kind == LabelKind.storagePath) 'path': path ?? '{{ title }}',
    });
    await db.into(db.cachedLabels).insertOnConflictUpdate(label.toCompanion(profileId));
    return label;
  }

  Future<Label> update(Label label, {String? name, Color? color, bool? isInbox, String? path}) async {
    final updated = await api.updateLabel(label.kind, label.id, {
      if (name != null) 'name': name.trim(),
      if (label.kind == LabelKind.tag && color != null) 'color': toHexColor(color),
      if (label.kind == LabelKind.tag && isInbox != null) 'is_inbox_tag': isInbox,
      if (label.kind == LabelKind.storagePath && path != null) 'path': path,
    });
    await db.into(db.cachedLabels).insertOnConflictUpdate(updated.toCompanion(profileId));
    return updated;
  }

  Future<void> delete(Label label) async {
    await api.deleteLabel(label.kind, label.id);
    await (db.delete(
      db.cachedLabels,
    )..where((t) => t.profileId.equals(profileId) & t.kind.equals(label.kind.index) & t.id.equals(label.id))).go();
  }
}
