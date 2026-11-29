import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models/document.dart';
import '../../domain/models/sync_models.dart';

/// Fetches the latest server version (incl. full OCR content) into the cache.
final documentRefreshProvider = FutureProvider.autoDispose.family<PaperlessDocument, int>((ref, id) async {
  final session = requireSession(ref);
  final doc = await session.documents.refreshDocument(id);
  ref.read(serverUnreachableProvider.notifier).report(false);
  return doc;
});

final documentMetadataProvider = FutureProvider.autoDispose.family<DocumentMetadata, int>(
  (ref, id) => requireSession(ref).api.getMetadata(id),
);

final documentHistoryProvider = FutureProvider.autoDispose.family<List<DocumentHistoryEntry>, int>(
  (ref, id) => requireSession(ref).api.getHistory(id),
);

final documentSuggestionsProvider = FutureProvider.autoDispose.family<DocumentSuggestions, int>(
  (ref, id) => requireSession(ref).api.getSuggestions(id),
);

final documentNotesProvider = AsyncNotifierProvider.autoDispose
    .family<DocumentNotesController, List<DocumentNote>, int>(DocumentNotesController.new);

class DocumentNotesController extends AsyncNotifier<List<DocumentNote>> {
  DocumentNotesController(this.documentId);

  final int documentId;

  @override
  Future<List<DocumentNote>> build() => requireSession(ref).api.getNotes(documentId);

  Future<void> add(String text) async {
    final notes = await requireSession(ref).api.addNote(documentId, text);
    state = AsyncData(notes);
  }

  Future<void> remove(DocumentNote note) async {
    await requireSession(ref).api.deleteNote(documentId, note.id);
    state = AsyncData([...?state.value?.where((n) => n.id != note.id)]);
  }
}

/// Pending (unsynced) changes of one document.
final documentPendingProvider = Provider.autoDispose.family<List<PendingChange>, int>((ref, id) {
  final all = ref.watch(pendingChangesProvider).value ?? const [];
  return all.where((c) => c.documentId == id).toList();
});

final documentOfflineAvailableProvider = StreamProvider.autoDispose.family<bool, int>((ref, id) {
  final session = requireSession(ref);
  return ref.watch(fileStoreProvider).watchAvailable(session.profileId, id);
});
