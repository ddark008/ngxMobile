# Release process

Versions follow [SemVer](https://semver.org/). Pre-releases use `-beta.N`.

1. Update `version:` in `pubspec.yaml` (e.g. `1.1.0+2`) and move the *Unreleased* notes in
   `CHANGELOG.md` to a new `## [1.1.0] - YYYY-MM-DD` section.
2. Commit, then tag and push: `git tag v1.1.0 && git push origin main v1.1.0`.
3. `release.yml` verifies tag = pubspec version = changelog section, runs the tests, builds a
   **signed** APK and AAB, verifies the signature (`apksigner`), creates `SHA256SUMS.txt`, and
   publishes a GitHub Release with notes taken from the changelog.

## Secrets (Settings → Secrets and variables → Actions)
Android: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
`ANDROID_KEY_PASSWORD`. Create a keystore with
`keytool -genkeypair -v -keystore release.jks -alias ngxmobile -keyalg RSA -keysize 4096 -validity 10000`
and store it base64-encoded (`base64 -w0 release.jks`). Keep a backup – losing it prevents updates.

## iOS
`ios.yml` builds on macOS; without secrets it only compiles unsigned. For TestFlight add
`IOS_DISTRIBUTION_CERT_P12_BASE64`, `IOS_DISTRIBUTION_CERT_PASSWORD`, `IOS_PROVISIONING_PROFILE_BASE64`
(profile name `ngxMobile App Store`), `APP_STORE_CONNECT_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`,
`APP_STORE_CONNECT_KEY_P8_BASE64`. An Apple Developer Program membership is required.

## Reproducibility
Pinned Flutter version, `SOURCE_DATE_EPOCH` from the tagged commit, no dependency metadata in the
APK, checksums published with every release.
