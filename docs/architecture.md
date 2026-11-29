# Architecture

ngxMobile is a feature-first Flutter app with a layered structure.

```
lib/
├── app/        App shell: router, providers (Riverpod DI), shell navigation, sync controller
├── core/       Cross-cutting: theme/tokens, errors, logging, l10n, formatters
├── data/       API client (Dio), Drift database, repositories (documents, labels, files,
│               sync engine, upload queue, profiles, secure store, search store)
├── domain/     Pure Dart models and logic (filters, conflict resolver, settings)
├── features/   UI per feature: dashboard, documents, viewer, search, upload, labels,
│               favorites, sync, storage, trash, settings, lock, onboarding
├── services/   Notifications, background work (WorkManager/BGTask), app lock, update check
├── shared/     Reusable widgets
└── l10n/       ARB files (en, de)
```

## Key decisions
| Topic | Choice | Why |
|---|---|---|
| State / DI | Riverpod 3 | Testable, compile-safe overrides; the same composition (`ProfileSession`) is used by UI and background isolate |
| Database | Drift (SQLite) | Typed queries, streams, works in the background isolate |
| HTTP | Dio | Progress, cancellation, interceptors, multipart |
| Routing | go_router | Declarative, stateful shell for tabs |
| PDF | pdfrx | PDFium based, no extra native setup, offline files |
| Design | `material_ui` + Material 3 Expressive variants | Flutter 3.50 moved Material into this package |
| Secrets | flutter_secure_storage | Keystore / Keychain |
| Background | workmanager | Android WorkManager |

## Data flow
Reads are online-first with automatic fallback to the local mirror (`DocumentRepository.fetchPage`).
Writes go through an **outbox** (`pending_changes`): the edit is applied locally at once, then
`SyncEngine.pushPending` sends it.

## Offline sync & conflict strategy
1. Every edit stores the new field values **and the base values** it was made from.
2. Before sending, the current server document is fetched and merged three-way
   (`domain/sync/conflict_resolver.dart`):
   - server still has base value → local value is sent;
   - server already has local value → nothing is sent;
   - server has a third value → **conflict**, nothing is overwritten;
   - tags are merged as sets (never conflict).
3. Conflicts are shown in *Synchronization* with *keep mine / keep server / apply only
   non-conflicting changes*. Deletes are conflicts if the server copy changed after the user saw it.
4. Network errors keep the change queued; validation/permission errors mark it *failed* (retry/discard).

The mirror syncs incrementally using `modified__gt`, detects deletions by comparing ids, and never
overwrites documents with unsent local edits.

## Background work
Periodic task `io.github.ngxmobile.refresh` pushes edits, syncs, processes uploads and checks for
new documents (`NewDocumentChecker`: first run only sets a baseline; notified ids are persisted).
OS limits apply: Android ≥15 min and Doze/battery-saver deferral; iOS decides when `BGAppRefreshTask`
runs (often a few times per day). Notifications are therefore **not real-time**.

## TLS / certificates
`TlsConfig` (per profile, JSON in secure storage) holds the client certificate, an optional CA
and the SHA-256 fingerprints of explicitly trusted server certificates. `data/api/tls.dart` builds
a `SecurityContext` from it and a `badCertificateCallback` that accepts *only* those fingerprints
(and records the rejected certificate so the setup screen can offer to trust it). Every Dio
instance for a profile (foreground, background isolate, file-picker engine) is created from it.
SSO with client certificates runs in `SsoActivity.kt` (plain Android WebView that answers
`onReceivedClientCertRequest`), because the Flutter WebView plugin always declines.

## File picker (Android documents provider)
`NgxDocumentsProvider.kt` exposes one root per server profile. Roots and lock settings are cached
natively by the app (`filePickerConfig`), so the system picker never waits for Flutter. Folder
listings, search, thumbnails and file access are answered by a headless Flutter engine
(`ProviderEngine.kt` → `documentsProvider` in `main.dart` → `DocumentsProviderHost`) that uses the
same repositories, cache and TLS settings as the app and shuts down after a few idle minutes.

## Security
Tokens and client certificates in secure storage, PIN as salted PBKDF2, redacted in-memory logs, backups disabled,
app-switcher cover, optional `FLAG_SECURE`, no telemetry.
