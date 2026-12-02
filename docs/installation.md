# Installation

## Android
1. Download `ngxMobile-<version>.apk` and `SHA256SUMS.txt` from the
   [Releases](https://github.com/kzg-software/ngxMobile/releases) page.
2. Verify: `sha256sum -c SHA256SUMS.txt` (the signing certificate fingerprint is in
   `signing-certificate.txt`).
3. Open the APK and allow installation from your browser/file manager when asked.

`ngxMobile-<version>.apk` runs on every device. Each release also has smaller APKs that only contain
the code for one CPU architecture: `-arm64-v8a` for almost all current phones, `-armeabi-v7a` for
older 32-bit phones and `-x86_64` for emulators and Chromebooks. If you are not sure, take the
universal APK. All of them are signed with the same key, so later updates can use either file.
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
5. **Certificates** (expand *Certificates* on the setup screen, or *Settings → Servers →
   Certificates* later):
   - **Client certificate (mTLS)** – import a PKCS#12 file (`.p12`/`.pfx`, the password is asked
     for and checked) or a PEM bundle with certificate and unencrypted private key. It is presented
     whenever the server or reverse proxy (nginx `ssl_verify_client`, Traefik, Caddy …) asks for
     it: API, uploads, downloads, background sync, the file picker and SSO.
   - **From the Android certificate store** – choose a certificate installed under *Settings →
     Security → Encryption & credentials → Install a certificate → VPN & app user certificate*.
     The key never leaves Android; ngxMobile only uses it (through a local TLS tunnel protected by
     a random secret). If the list is empty, ngxMobile offers to install a `.p12` file into
     Android. Android's installer only accepts PKCS#12 files with legacy encryption
     (`openssl pkcs12 -export -legacy …`); otherwise import the file into the app instead.
   - **Own CA certificate** – PEM or DER; server certificates issued by it are trusted.
   - **Self-signed certificates** – when the server certificate cannot be verified, the app shows
     its subject, issuer, validity and SHA-256 fingerprint and asks whether to trust it. Only that
     exact certificate is accepted afterwards (it has to be trusted again after a renewal); TLS
     validation is never disabled.
   - **Trust system certificate authorities** can be switched off per server – then only the own CA
     and explicitly trusted (pinned) certificates are accepted.
   - SSO with a client certificate or own CA uses a native Android sign-in screen. PEM client
     certificates need an unencrypted PKCS#8 key there; PKCS#12 always works.

## Show in file picker (Android)
*Settings → General → Show in file picker* (on by default) adds ngxMobile to the system file picker
("Browse files in other apps"). Other apps – a browser upload form, a mail app, a messenger – can
pick documents directly; files that are not on the device yet are downloaded on demand (into the
normal cache). The list comes from the local mirror when it is enabled, otherwise from the server.
With the **app lock** enabled, documents are available for the lock timeout (at least five minutes)
after the app was last unlocked; otherwise the picker shows an *unlock* button that opens the app.

## Updating
*Settings → About → Check for updates* compares against GitHub Releases and links to the APK.
The app never installs anything by itself.
