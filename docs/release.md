# Release process

Versions follow [SemVer](https://semver.org/). Pre-releases use `-beta.N`.

1. Update `version:` in `pubspec.yaml` (e.g. `1.1.0+2`) and move the *Unreleased* notes in
   `CHANGELOG.md` to a new `## [1.1.0] - YYYY-MM-DD` section.
2. Commit, then tag and push: `git tag v1.1.0 && git push origin main v1.1.0`.
3. `release.yml` verifies tag = pubspec version = changelog section, runs the tests, builds a
   **signed** universal APK, one APK per ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and the AAB,
   checks that every APK carries the release certificate (`apksigner`), creates `SHA256SUMS.txt`,
   and publishes a GitHub Release with notes taken from the changelog.

## Version codes
The build number in `pubspec.yaml` (`+6`) is not used as `versionCode` directly. The universal APK
and the AAB get build number × 10, the per-ABI APKs add an offset: `armeabi-v7a` +1, `arm64-v8a`
+2, `x86_64` +3 (`android/app/build.gradle.kts`). Build number 7 gives 70 for the universal APK
and 72 for `arm64-v8a`. Every APK of a release is newer than every APK of the previous release, so
users can move between the universal and their per-ABI APK with the next update. Always raise the
build number by at least one per release.

## Secrets (Settings → Secrets and variables → Actions)
Android: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
`ANDROID_KEY_PASSWORD`. Create a keystore with
`keytool -genkeypair -v -keystore release.jks -alias ngxmobile -keyalg RSA -keysize 4096 -validity 10000`
and store it base64-encoded (`base64 -w0 release.jks`). Keep a backup – losing it prevents updates.


## Reproducibility
Pinned Flutter version, `SOURCE_DATE_EPOCH` from the tagged commit, no dependency metadata in the
APK, checksums published with every release.
