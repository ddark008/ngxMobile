# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Mutual TLS: per server, a client certificate (PKCS#12 `.p12`/`.pfx` or PEM) can be imported and
  is used for every connection – API, uploads, downloads, thumbnails, background sync, the file
  picker and single sign-on (native sign-in on Android, since the WebView plugin cannot present
  client certificates). Stored encrypted in the Android Keystore-backed secure storage.
- Self-signed and private-CA certificates: import an own CA certificate (PEM/DER), or trust a
  server certificate after checking its details and SHA-256 fingerprint. Only exactly the trusted
  certificate is accepted – validation is never switched off.
- Clear error messages when a server requires a client certificate or rejects it.
- "Show in file picker" (Android, on by default, Settings → General): other apps can pick
  documents directly from ngxMobile – e.g. for an upload or an e-mail attachment – without saving
  them first. Folders for inbox, favourites, offline files, recently opened, all documents, tags,
  correspondents and document types; search, recents and thumbnails. Respects the app lock.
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
