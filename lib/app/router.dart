import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models/app_settings.dart';
import '../domain/models/document_filter.dart';
import '../domain/models/label.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/documents/document_detail_page.dart';
import '../features/documents/document_edit_page.dart';
import '../features/documents/documents_page.dart';
import '../features/documents/page_editor_page.dart';
import '../features/favorites/favorites_page.dart';
import '../features/labels/label_documents_page.dart';
import '../features/labels/labels_page.dart';
import '../features/letters/letters_page.dart';
import '../features/more/more_page.dart';
import '../features/onboarding/login_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/search/search_page.dart';
import '../features/settings/about_page.dart';
import '../features/settings/appearance_settings_page.dart';
import '../features/settings/changelog_page.dart';
import '../features/settings/diagnostics_page.dart';
import '../features/settings/general_settings_page.dart';
import '../features/settings/letter_settings_page.dart';
import '../features/settings/notification_settings_page.dart';
import '../features/settings/security_settings_page.dart';
import '../features/settings/server_profiles_page.dart';
import '../features/settings/settings_page.dart';
import '../features/settings/sync_settings_page.dart';
import '../features/storage/storage_page.dart';
import '../features/sync/sync_page.dart';
import '../features/trash/trash_page.dart';
import '../features/upload/upload_page.dart';
import '../features/upload/upload_queue_page.dart';
import '../features/viewer/document_viewer_page.dart';
import 'providers.dart';
import 'shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

abstract final class Routes {
  static const setup = '/setup';
  static const welcome = '/welcome';
  static const home = '/home';
  static const documents = '/documents';
  static const search = '/search';
  static const favorites = '/favorites';
  static const more = '/more';
  static const uploads = '/uploads';
  static const upload = '/upload';
  static const sync = '/sync';
  static const storage = '/storage';
  static const trash = '/trash';
  static const letters = '/letters';
  static const settings = '/settings';

  static String document(int id) => '/document/$id';
  static String documentEdit(int id) => '/document/$id/edit';
  static String documentView(int id) => '/document/$id/view';
  static String documentPages(int id) => '/document/$id/pages';
  static String labels(LabelKind kind) => '/labels/${kind.name}';
  static String labelDocuments(LabelKind kind, int id) => '/labels/${kind.name}/$id';
  static String settingsPage(String name) => '/settings/$name';
}

String startLocation(StartPage page) => switch (page) {
  StartPage.dashboard => Routes.home,
  StartPage.documents => Routes.documents,
  StartPage.search => Routes.search,
  StartPage.favorites => Routes.favorites,
};

/// Re-evaluates redirects when the session changes.
class _SessionListenable extends ChangeNotifier {
  void notify() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final listenable = _SessionListenable();
  ref.listen(sessionProvider, (_, _) => listenable.notify());
  ref.onDispose(listenable.dispose);

  final start = startLocation(ref.read(initialSettingsProvider).startPage);

  // The introduction is shown once, before the first server is connected.
  String signedOutLocation() => ref.read(settingsProvider).onboardingDone ? Routes.setup : Routes.welcome;

  Page<void> fade(GoRouterState state, Widget child) => MaterialPage(key: state.pageKey, child: child);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: ref.read(sessionProvider) == null ? signedOutLocation() : start,
    refreshListenable: listenable,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      final hasSession = ref.read(sessionProvider) != null;
      final location = state.matchedLocation;
      final atSetup = location == Routes.setup;
      final atWelcome = location == Routes.welcome;
      if (!hasSession && !atSetup && !atWelcome) return signedOutLocation();
      if (hasSession && atWelcome) return start;
      if (hasSession && atSetup && state.uri.queryParameters['add'] != '1') return start;
      return null;
    },
    routes: [
      GoRoute(path: Routes.welcome, builder: (context, state) => const OnboardingPage()),
      GoRoute(
        path: Routes.setup,
        builder: (context, state) => LoginPage(addingProfile: state.uri.queryParameters['add'] == '1'),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.home, pageBuilder: (c, s) => fade(s, const DashboardPage()))],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.documents,
                pageBuilder: (c, s) => fade(
                  s,
                  DocumentsPage(
                    initialFilter: s.extra is DocumentFilter
                        ? s.extra! as DocumentFilter
                        // ngxmobile://app/documents?inbox=1 (home screen widget).
                        : s.uri.queryParameters['inbox'] == '1'
                        ? const DocumentFilter(inboxOnly: true, sortField: SortField.added)
                        : null,
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.search,
                pageBuilder: (c, s) =>
                    fade(s, SearchPage(initialFilter: s.extra is DocumentFilter ? s.extra! as DocumentFilter : null)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.favorites, pageBuilder: (c, s) => fade(s, const FavoritesPage()))],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.more, pageBuilder: (c, s) => fade(s, const MorePage()))],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/document/:id',
        builder: (c, s) => DocumentDetailPage(documentId: int.parse(s.pathParameters['id']!)),
        routes: [
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'edit',
            builder: (c, s) => DocumentEditPage(documentId: int.parse(s.pathParameters['id']!)),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'view',
            builder: (c, s) => DocumentViewerPage(documentId: int.parse(s.pathParameters['id']!)),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'pages',
            builder: (c, s) => PageEditorPage(documentId: int.parse(s.pathParameters['id']!)),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/labels/:kind',
        builder: (c, s) => LabelsPage(kind: LabelKind.values.byName(s.pathParameters['kind']!)),
        routes: [
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: ':id',
            builder: (c, s) => LabelDocumentsPage(
              kind: LabelKind.values.byName(s.pathParameters['kind']!),
              labelId: int.parse(s.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.upload,
        builder: (c, s) => UploadPage(
          initialFiles: s.extra is List<SharedFile> ? s.extra! as List<SharedFile> : const [],
          request: s.extra is UploadRequest ? s.extra! as UploadRequest : null,
          startScan: s.uri.queryParameters['scan'] == '1',
        ),
      ),
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: Routes.letters, builder: (c, s) => const LettersPage()),
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: Routes.uploads, builder: (c, s) => const UploadQueuePage()),
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: Routes.sync, builder: (c, s) => const SyncPage()),
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: Routes.storage, builder: (c, s) => const StoragePage()),
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: Routes.trash, builder: (c, s) => const TrashPage()),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.settings,
        builder: (c, s) => const SettingsPage(),
        routes: [
          GoRoute(parentNavigatorKey: rootNavigatorKey, path: 'servers', builder: (c, s) => const ServerProfilesPage()),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'security',
            builder: (c, s) => const SecuritySettingsPage(),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'appearance',
            builder: (c, s) => const AppearanceSettingsPage(),
          ),
          GoRoute(parentNavigatorKey: rootNavigatorKey, path: 'sync', builder: (c, s) => const SyncSettingsPage()),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'notifications',
            builder: (c, s) => const NotificationSettingsPage(),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'general',
            builder: (c, s) => const GeneralSettingsPage(),
          ),
          GoRoute(parentNavigatorKey: rootNavigatorKey, path: 'letters', builder: (c, s) => const LetterSettingsPage()),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'scanner',
            builder: (c, s) => const ScannerSettingsPage(),
          ),
          GoRoute(parentNavigatorKey: rootNavigatorKey, path: 'about', builder: (c, s) => const AboutPage()),
          GoRoute(parentNavigatorKey: rootNavigatorKey, path: 'changelog', builder: (c, s) => const ChangelogPage()),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'diagnostics',
            builder: (c, s) => const DiagnosticsPage(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
