import 'dart:io';

import '../data/api/paperless_api.dart';
import '../data/db/app_database.dart';
import '../data/repositories/document_repository.dart';
import '../data/repositories/file_store.dart';
import '../data/repositories/label_repository.dart';
import '../data/repositories/sync_engine.dart';
import '../data/repositories/upload_service.dart';
import '../domain/models/server.dart';
import '../domain/models/tls_config.dart';
import 'new_document_checker.dart';

/// Everything needed to work with one authenticated server profile.
///
/// Built by Riverpod for the UI and directly by the background isolate, so
/// both use exactly the same logic.
class ProfileSession {
  ProfileSession._({
    required this.profile,
    required this.api,
    required this.documents,
    required this.labels,
    required this.sync,
    required this.uploads,
    required this.newDocuments,
    required this.files,
    required this.tls,
  });

  factory ProfileSession.create({
    required AppDatabase db,
    required ServerProfile profile,
    required String token,
    required FileStore files,
    required Directory storageDir,
    UploadFinished? onUploadFinished,
    PaperlessApi? api,
    TlsConfig tls = TlsConfig.none,
  }) {
    final client =
        api ?? PaperlessApi(baseUrl: profile.baseUrl, token: token, apiVersion: profile.apiVersion ?? 9, tls: tls);
    final documents = DocumentRepository(db: db, api: client, profileId: profile.id);
    final labels = LabelRepository(db: db, api: client, profileId: profile.id);
    return ProfileSession._(
      profile: profile,
      api: client,
      documents: documents,
      labels: labels,
      files: files,
      sync: SyncEngine(db: db, api: client, profileId: profile.id, documents: documents, labels: labels, files: files),
      uploads: UploadService(
        db: db,
        api: client,
        profileId: profile.id,
        storageDir: storageDir,
        onFinished: onUploadFinished,
      ),
      newDocuments: NewDocumentChecker(db: db, api: client, profileId: profile.id),
      tls: tls,
    );
  }

  final ServerProfile profile;
  final PaperlessApi api;
  final DocumentRepository documents;
  final LabelRepository labels;
  final SyncEngine sync;
  final UploadService uploads;
  final NewDocumentChecker newDocuments;
  final FileStore files;

  /// TLS settings of the profile (client certificate, trusted certificates).
  final TlsConfig tls;

  int get profileId => profile.id;

  void dispose() => api.close();
}
