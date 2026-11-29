# Installation

## Android
1. Download `ngxMobile-<version>.apk` and `SHA256SUMS.txt` from the
   [Releases](https://github.com/kzg-software/ngxMobile/releases) page.
2. Verify: `sha256sum -c SHA256SUMS.txt` (the signing certificate fingerprint is in
   `signing-certificate.txt`).
3. Open the APK and allow installation from your browser/file manager when asked.
Requires Android 7.0 (API 24) or newer. Dynamic colour needs Android 12+.

## Connecting to your server
1. Enter your server address, e.g. `https://paperless.example.com` (HTTP works but is flagged).
2. Sign in with username and password (used once to fetch a token, never stored) **or** paste an
   API token from Paperless-ngx → *My Profile* → *API Auth Token*.
3. *Test connection* shows server version and API version.
4. **Single sign-on:** if your server has OIDC/SSO configured, a *Sign in with …* button appears
   below the address. You sign in on your server's login page inside the app; afterwards ngxMobile
   uses your existing Paperless API token (it is never regenerated). Notes:
   - New SSO users have **no permissions** in Paperless-ngx until an admin grants them (or sets
     `PAPERLESS_SOCIAL_ACCOUNT_DEFAULT_GROUPS`); the app then shows permission errors.
   - Behind a reverse proxy make sure Paperless-ngx generates `https://` callback URLs
     (`PAPERLESS_URL`, and `PAPERLESS_ACCOUNT_DEFAULT_HTTP_PROTOCOL` for plain-HTTP test setups).
Self-signed certificates: install your CA on the device; the app never disables TLS validation.

## Updating
*Settings → About → Check for updates* compares against GitHub Releases and links to the APK.
The app never installs anything by itself.
