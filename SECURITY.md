# Security Policy

ngxMobile handles sensitive documents, so security reports are taken seriously.

## Supported versions
Only the latest release receives security fixes.

## Reporting a vulnerability
**Do not open a public issue.** Use GitHub's private reporting:
<https://github.com/HydrAPI/ngxMobile/security/advisories/new>

Please include the affected version, platform, reproduction steps and impact. You will get a first
response within 7 days. Fixes are released as a new version with a `Security` section in the
changelog; the in-app update check highlights such releases.

## Design notes
- API tokens live in the Android Keystore / iOS Keychain; passwords are never stored.
- The PIN is stored only as a salted PBKDF2-HMAC-SHA256 hash.
- No telemetry; the only third-party request is the optional GitHub release check.
- Logs are kept in memory only and redacted.
- Cloud backup of app data is disabled on Android.
- The app never disables TLS validation. HTTP servers are allowed (self-hosting) but flagged.
