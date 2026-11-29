# Development

Requirements: Flutter 3.50+ (Dart 3.14), JDK 17+, Android SDK (compileSdk 37), Docker (optional).

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Drift
flutter gen-l10n
flutter analyze && flutter test --exclude-tags live
flutter run
```

## Tests
- `test/unit`, `test/data` – models, conflict resolver, repositories, sync, uploads (in-memory DB)
- `test/api` – API client against a local HTTP mock server (`test/helpers/mock_paperless.dart`)
- `test/widget` – whole-app widget tests against the in-process mock
- `test/live` – against a real Paperless-ngx (`PAPERLESS_URL=… flutter test test/live`)
- `integration_test` – end-to-end on a device/emulator against a real server

## Local Paperless-ngx for testing
```sh
docker run -d --name redis redis:7
docker run -d -p 8000:8000 --link redis -e PAPERLESS_REDIS=redis://redis:6379 \
  -e PAPERLESS_ADMIN_USER=admin -e PAPERLESS_ADMIN_PASSWORD=admin \
  -e PAPERLESS_SECRET_KEY=$(openssl rand -hex 32) ghcr.io/paperless-ngx/paperless-ngx
```
The Android emulator reaches the host as `http://10.0.2.2:8000`.

## Screenshots
`tool/screenshots.sh` runs the integration test and captures real device screenshots into
`docs/screenshots/`.

## Release signing
Never commit keystores. Locally use `android/key.properties`; CI uses secrets (see release.md).
