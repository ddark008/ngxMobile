# Test & feature overview

| Area | Implemented | Verified by |
|---|---|---|
| Server connection (password/token, probe, API negotiation v5–v10) | ✅ | api tests, live test, e2e on emulator |
| Documents: list, filter, sort, paging, detail, edit, delete, archive, bulk edit | ✅ | api, repository, widget tests, live |
| Search (full-text, title/content, history, saved) | ✅ | repository + widget tests |
| PDF viewer, offline files | ✅ | e2e on emulator; file store tests |
| Upload queue (offline, retry, task polling v9/v10) | ✅ | repository + api + live tests |
| Offline mirror, outbox, conflict resolution | ✅ | `conflict_resolver_test`, `repositories_test`, live test |
| New-document detection (no duplicates) | ✅ | repositories test |
| Notifications / background | ✅ code | scheduling interval unit-tested; real OS scheduling **not** automatically testable |
| App lock (PIN hash, throttling, UI) | ✅ | unit (RFC 7914 vector) + widget tests |
| Update checker (SemVer, security flag) | ✅ | unit tests |
| Localisation en/de | ✅ | widget test switches language |

Run: `flutter test --exclude-tags live`.

## Known limitations
- Android only; iOS is out of scope.
- Biometric prompts, system scanner and OS background scheduling were not exercised on a physical device.
- Custom field definitions (creating fields, select options), workflows and mail rules are managed
  in the Paperless-ngx web interface; values can be viewed, edited and filtered in the app.
- Page operations (rotate, delete pages, merge, split) need a connection to the server.
- Notes, share links and trash need a connection.
- Notifications are delayed by OS background rules (see README).
- Material 3 Expressive in Flutter is still partial (`material_ui` 1.11); the app opts into the
  available expressive variants.
