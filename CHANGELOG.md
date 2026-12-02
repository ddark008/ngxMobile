# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.6.0-beta.1] - 2026-12-02

### Added
- Releases also include smaller APKs for a single CPU architecture (`arm64-v8a`, `armeabi-v7a`,
  `x86_64`), with checksums in `SHA256SUMS.txt`. The universal APK stays the default download.

### Changed
- Redesigned document list: documents in rounded card groups with month headings when sorted by
  date, larger previews and rounded filter buttons that show the selection. The grid view uses
  rounded cards as well.
- Redesigned search: larger search field, the search mode (full text, title and content, title) as
  a button next to the filters, the matching text of full-text results as a highlighted quote, and
  saved searches, recent searches and search tips in card groups. "Save search" is a button in the
  top bar.
- The update check in the app always offers the universal APK.
- Android version codes are now the build number × 10 (plus 1–3 for the per-ABI APKs), so you can
  switch between the universal and the per-ABI APK with an update.

## [1.5.0] - 2026-12-01

### Added
- Introduction on the first start: four short pages about the app (skippable), before the server
  setup.
- "+" button on the start page: opens "Add document" with scanner, receipt scan, file upload and
  writing a letter.
- Floating navigation bar (Settings → Appearance → Navigation): a rounded bar that floats above the
  content instead of the full-width bar.

### Changed
- Redesigned start page: a large inbox card ("3 documents are waiting for you" / "All done"), cards
  for the document count and the sync state, shortcuts to tags, correspondents, document types and
  letters, and documents in grouped cards with previews. Empty sections are hidden. The server name
  is shown in one row with the settings and profile buttons.
- Redesigned document details: larger preview, date, correspondent and type at a glance, "Open" and
  "Edit" side by side, and the details grouped into assignment, custom fields, dates and file.
- Redesigned server list, server switcher and "Add server" / "Edit server": grouped cards with clear
  actions, and the sign-in form split into server, sign-in and optional settings.
- Bottom sheets open above the navigation bar.

## [1.4.0] - 2026-12-01

### Added
- Home screen widget (Android): shows the number of documents in the inbox and opens the inbox on
  tap, with buttons for scanning and uploading. The app and the background sync keep it up to date;
  with the app lock enabled the count is hidden. Add it from the launcher's widget list or via
  Settings → General → "Add widget to home screen".

### Changed
- Redesigned settings and the More tab in the Material 3 Expressive style: grouped rounded cards,
  tinted round icons, a large title that collapses while scrolling, current values shown at the end
  of a row instead of in a second line, and switches with a check mark.

### Fixed
- The bottom navigation bar was too tall: it reserved the height of the status bar above the icons.

## [1.3.0] - 2026-11-30

### Added
- "Keep all documents offline" (Settings → Sync & offline): the sync downloads the files of all
  documents (newest first), keeps them up to date and exempts them from the cache limit. Respects
  "Wi-Fi only", continues interrupted downloads with the next sync and shows the progress
  ("12 of 340") and how many documents are on the device.
- Custom fields: values are shown in the document details (amounts with currency, dates, selection
  labels, links, linked documents that open on tap), can be edited, added and removed when editing a
  document, and the new "Fields" filter finds documents by value range, text, selection, yes/no or
  presence. Values are part of the offline mirror; offline edits are merged per field during sync,
  so a field changed on the server meanwhile is kept and only real conflicts ask for a decision.
- Edit pages: rotate, delete pages and split a document (Edit pages in the document menu, with page
  previews), merge and rotate several selected documents. Paperless-ngx edits the PDF on the server;
  the app waits for the new version and refreshes thumbnail and file.

### Fixed
- Bottom navigation labels no longer wrap with a large system font size.

## [1.2.0] - 2026-11-29

### Added
- Mutual TLS: per server, a client certificate (PKCS#12 `.p12`/`.pfx` or PEM) can be imported and
  is used for every connection – API, uploads, downloads, thumbnails, background sync, the file
  picker and single sign-on (native sign-in on Android, since the WebView plugin cannot present
  client certificates). Stored encrypted in the Android Keystore-backed secure storage.
- Self-signed and private-CA certificates: import an own CA certificate (PEM/DER), or trust a
  server certificate after checking its details and SHA-256 fingerprint. Only exactly the trusted
  certificate is accepted – validation is never switched off.
- Client certificates from the Android certificate store (KeyChain): the key stays in Android and
  is only used, never exported – connections go through a local, secret-protected TLS tunnel.
  If no certificate is installed yet, the app explains why and opens Android's installer.
- Option to not trust the system's certificate authorities per server: then only the own CA and
  explicitly trusted (pinned) certificates are accepted.
- Clear error messages when a server requires a client certificate or rejects it.
- "Show in file picker" (Android, on by default, Settings → General): other apps can pick
  documents directly from ngxMobile – e.g. for an upload or an e-mail attachment – without saving
  them first. Folders for inbox, favourites, offline files, recently opened, all documents, tags,
  correspondents and document types; search, recents and thumbnails. Respects the app lock.
- Letters: write letters and file them in Paperless-ngx as PDF with correspondent, document type
  and tags (optionally kept out of the inbox). DIN 5008 form A and B, Austria, Switzerland, France,
  United Kingdom and US Letter (#10 window) with fold and punch marks, no decorative letterhead;
  modern style (DIN information block) or classic style (reference line),
  sans or serif font, formatted text (bold, italic, underlined, bullet lists), multiple pages,
  reference line, enclosures and footer. Drafts can be edited later. Address book with favourites
  and own sender addresses; templates for cancellation, withdrawal, objection, GDPR data access,
  change of address, payment reminder, parcel collection authorisation and a general letter,
  plus own templates. Defaults under Settings → Letters.
- Receipt scanner: scan the QR code of a digital receipt; the PDF or image is downloaded (also from
  receipt pages linking to it) and filed with fixed tags and document type, or opened in the
  upload form first.
- ASN stickers: scan the barcode on a paper original and the matching document opens immediately –
  also offline from the local mirror. Unknown ASNs can be uploaded with the number prefilled.
- "What's new": the changelog is shown in the app (Settings → What's new, About).
- "Recommend ngxMobile" shares a short recommendation with the project link.

## [1.1.0] - 2026-11-29

### Added
- Single sign-on (OIDC and other django-allauth providers): the app detects SSO providers on the
  server's login page, signs in through the server's own login page in a WebView and retrieves the
  existing Paperless API token (no token rotation, no SSO password ever seen by the app).
  Servers that only allow SSO are supported.

### Fixed
- Connection test now works for users without any permission (typical for freshly created SSO users).

## [1.0.0] - 2026-11-29

### Added
- Native Flutter client for Paperless-ngx (Android) with Material 3 Expressive design,
  dynamic colour, light/dark mode, adaptive navigation (bar on phones, rail on tablets).
- Dashboard (counts, inbox, recently added/opened, favourites, saved searches, sync status),
  configurable sections.
- Documents: infinite scrolling list, sorting, combinable filters, multi-selection with bulk edit,
  detail view (metadata, OCR text, notes, history), editing, archiving, deleting, trash, share links.
- PDF viewer with zoom, page jump, page overview, fullscreen, offline viewing.
- Search: Paperless full-text index with highlights, title/content search, autocomplete,
  history and saved searches.
- Upload: files, gallery, camera, document scanner, Android share target, persistent queue with retry.
- Offline-first: local database mirror, offline files, favourites kept offline, sync outbox with
  three-way conflict detection and user-facing conflict resolution.
- Local notifications for new documents, finished uploads and sync errors (WorkManager / BGTaskScheduler).
- App lock (PIN with PBKDF2, biometrics), app-switcher cover, optional screenshot blocking.
- Multiple server profiles, token or password login (password is never stored).
- Update checker based on GitHub Releases with changelog display.
- German and English localisation.
- CI/CD: formatting, analysis, tests, live API tests, Android builds, Dependabot,
  signed release workflow with SHA-256 checksums.
