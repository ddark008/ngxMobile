# Installation

## Android
1. Download `ngxMobile-<version>.apk` and `SHA256SUMS.txt` from the
   [Releases](https://github.com/HydrAPI/ngxMobile/releases) page.
2. Verify: `sha256sum -c SHA256SUMS.txt` (the signing certificate fingerprint is in
   `signing-certificate.txt`).
3. Open the APK and allow installation from your browser/file manager when asked.
Requires Android 7.0 (API 24) or newer. Dynamic colour needs Android 12+.

## iOS
Distributed via TestFlight / App Store once published (needs an Apple developer account; see
[release.md](release.md)). Until then build it yourself with Xcode (iOS 15+).

## Connecting to your server
1. Enter your server address, e.g. `https://paperless.example.com` (HTTP works but is flagged).
2. Sign in with username and password (used once to fetch a token, never stored) **or** paste an
   API token from Paperless-ngx → *My Profile* → *API Auth Token*.
3. *Test connection* shows server version and API version.
Self-signed certificates: install your CA on the device; the app never disables TLS validation.

## Updating
*Settings → About → Check for updates* compares against GitHub Releases and links to the APK.
The app never installs anything by itself.
