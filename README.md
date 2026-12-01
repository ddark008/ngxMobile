<p align="center">
  <img src="assets/icons/app_icon.svg" width="96" alt="ngxMobile logo">
</p>

<h1 align="center">ngxMobile</h1>

<p align="center">
  A native, offline-first mobile client for <a href="https://docs.paperless-ngx.com/">Paperless-ngx</a><br>
  Flutter · Material 3 Expressive · Android
</p>

<p align="center">
  <a href="https://github.com/kzg-software/ngxMobile/actions/workflows/ci.yml"><img src="https://github.com/kzg-software/ngxMobile/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/kzg-software/ngxMobile/releases"><img src="https://img.shields.io/github/v/release/kzg-software/ngxMobile?include_prereleases" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="License"></a>
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Paperless--ngx-API%20v5%E2%80%93v10-17541f" alt="Paperless-ngx">
</p>

ngxMobile is **not** a web view: it talks to the official Paperless-ngx REST API, keeps a local
database for offline use, queues your edits and uploads, and notifies you about new documents.
It is an independent open-source project and is not affiliated with Paperless-ngx.

## Screenshots

<table>
<tr>
<td align="center"><img src="docs/screenshots/01_login.png" width="190" alt="Server connection"><br><sub>Server connection</sub></td>
<td align="center"><img src="docs/screenshots/02_dashboard_light.png" width="190" alt="Dashboard"><br><sub>Dashboard</sub></td>
<td align="center"><img src="docs/screenshots/03_documents.png" width="190" alt="Documents"><br><sub>Documents</sub></td>
<td align="center"><img src="docs/screenshots/04_document_detail.png" width="190" alt="Document details"><br><sub>Document details</sub></td>
<td align="center"><img src="docs/screenshots/05_pdf_viewer.png" width="190" alt="PDF viewer"><br><sub>PDF viewer</sub></td>
</tr>
<tr>
<td align="center"><img src="docs/screenshots/06_search.png" width="190" alt="Full-text search"><br><sub>Full-text search</sub></td>
<td align="center"><img src="docs/screenshots/07_settings.png" width="190" alt="Settings"><br><sub>Settings</sub></td>
<td align="center"><img src="docs/screenshots/08_dashboard_dark.png" width="190" alt="Dashboard (dark)"><br><sub>Dashboard (dark)</sub></td>
<td align="center"><img src="docs/screenshots/09_documents_dark.png" width="190" alt="Documents (dark)"><br><sub>Documents (dark)</sub></td>
</tr>
</table>

_Real screenshots of the app (Android 15 emulator) running against a Paperless-ngx 3.5.1 server with fictional demo documents. Recreate them with `tool/screenshots.sh`._

## Features

- **Dashboard** – document and inbox counts, recently added/opened, favourites, saved searches, sync status; sections are configurable.
- **Documents** – infinite scroll, sorting (date, title, correspondent, …), combinable filters, multi-select bulk editing, detail view with metadata, OCR text, notes and history, editing, archiving, delete & trash, share links.
- **Custom fields** – view, edit, add and remove values of all field types (text, number, amount, date, yes/no, link, selection, document links) and filter by them (ranges, contains, selection, "has field") – online and offline.
- **Edit pages** – rotate, delete pages, split a document and merge several documents; Paperless-ngx edits the PDF on the server.
- **PDF viewer** – zoom, page jump, thumbnails overview, fullscreen, works offline.
- **Search** – Paperless full-text index (ranked, highlighted), title/content mode, autocomplete, history, saved searches.
- **Upload** – files, gallery, camera, edge-detecting document scanner, "Share to ngxMobile" (Android), persistent queue with progress, retry and status. OCR is done by Paperless-ngx.
- **Offline-first** – local mirror of all metadata (optionally OCR text), offline PDFs (single documents, favourites or all documents), edits queued and synced later with **conflict detection** – newer server data is never silently overwritten.
- **Notifications** – new documents, finished uploads, sync errors (local, no push service).
- **Security** – PIN + biometrics app lock, tokens in Keystore/Keychain, app-switcher cover, optional screenshot blocking, no telemetry, backups disabled.
- **Single sign-on** – if your Paperless-ngx offers OIDC (or another SSO provider) the login screen shows a *Sign in with …* button; you authenticate on your server's own login page and ngxMobile only receives your API token.
- **Certificates** – mutual TLS with client certificates (`.p12`/`.pfx`/PEM), own CA certificates and explicitly trusted self-signed certificates (SHA-256 pinning, validation is never switched off) – for the API, background sync, the file picker and SSO.
- **Letters** – write letters (DIN 5008 A/B, AT, CH, FR, UK, US Letter, fold marks, multi-page, formatted text) with address book and templates and file them in Paperless with correspondent and tags.
- **Receipt & ASN scanner** – file digital receipts from their QR code; scan ASN stickers on paper originals to jump to the document (offline too).
- **Show in file picker** (Android) – other apps can pick your Paperless documents directly in the system file picker, e.g. to upload or attach them, without saving them first.
- **Home screen widget** (Android) – number of documents in the inbox, updated by every sync, with buttons for scanning and uploading. The count is hidden while the app lock is enabled.
- **Multiple servers**, German & English, in-app changelog, "recommend" sharing, update check via GitHub Releases, tablet layout (navigation rail).

## Design

Material 3 Expressive applied deliberately: tonal colour scheme with **dynamic colour** on Android 12+,
expressive buttons and icon buttons, carousel for recent documents, rounded containers, spring-based
page transitions; dense data stays calm. Light/dark/system, reduce-motion setting, edge-to-edge.

## Platforms
**Android 7+** (tested on Android 15). iOS is not supported and not distributed: there are no iOS builds,
no iOS CI and no App Store/TestFlight release. (The generated `ios/` folder is unmaintained.)

## Installation
See [docs/installation.md](docs/installation.md). In short: download the APK from
[Releases](https://github.com/kzg-software/ngxMobile/releases), verify the SHA-256 sum, install, then enter
your server address and sign in (password or API token).

## Offline mode
All metadata is mirrored locally (*Settings → Sync & offline*). Browse, filter and search without a connection;
mark documents (or favourites) for offline PDFs. Edits, deletions and uploads made offline are queued and
sent automatically when the server is reachable. If the same field changed on the server meanwhile, you
choose *keep mine / keep server / apply only non-conflicting changes*. Details: [architecture](docs/architecture.md).

## Notifications – honest limitations
Paperless-ngx has no mobile push. ngxMobile checks periodically in the background (Android WorkManager). The OS decides when this runs: **minimum 15 minutes on Android, often much less
frequent in battery saver/Doze.** Notifications are
therefore delayed and **not real-time**. Excluding the app from battery optimisation helps on Android.

## Security & privacy
Details in [SECURITY.md](SECURITY.md) and in the app (*About → Privacy*). The only third-party request is the
optional GitHub release check (`api.github.com`); no analytics, no crash reporting, no document data leaves
your device except to your own server. HTTP servers are allowed for self-hosting but clearly flagged.

## Update checker
*Settings → About* compares the installed version with the latest GitHub release (SemVer, optional
pre-releases), shows release date and changelog, highlights security releases and offers the APK download.
Installation is always done by you via the OS – nothing is installed automatically.

## Build & test
```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test --exclude-tags live
flutter build apk --release
```
More in [docs/development.md](docs/development.md). **Tests:** unit, repository/sync/upload (in-memory DB),
API client (HTTP mock server), whole-app widget tests, live tests against a real Paperless-ngx 3.5, and an
end-to-end integration test (see [docs/testing.md](docs/testing.md)).

## CI/CD
GitHub Actions: format, analyze, tests, live API tests (Paperless-ngx service container), Android builds, licence check,
dependency review, Dependabot; tag-triggered signed release with
SHA-256 sums. See [docs/release.md](docs/release.md).

## Known limitations
See [docs/testing.md](docs/testing.md#known-limitations) – notably: Android only, custom field definitions are managed in the web interface, notes, sharing links and page editing need a connection.

## Contributing, bugs, security
[CONTRIBUTING.md](CONTRIBUTING.md) · [Report a bug](https://github.com/kzg-software/ngxMobile/issues/new/choose) ·
[Report a vulnerability privately](SECURITY.md) · [Code of Conduct](CODE_OF_CONDUCT.md)

## License
[Apache License 2.0](LICENSE). Third-party licences: [docs/dependencies.md](docs/dependencies.md).

## Credits
[Paperless-ngx](https://github.com/paperless-ngx/paperless-ngx) team and community; Flutter and the packages
listed in `pubspec.yaml`.
