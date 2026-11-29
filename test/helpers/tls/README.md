Throw-away certificates for `test/unit/tls_test.dart` only (a local TLS server
on 127.0.0.1 that requires a client certificate). The CA key was deleted after
signing. Never trust these anywhere else.

- `ca.pem` / `ca.der` – test CA
- `server.pem` / `server.key` – server certificate for localhost / 127.0.0.1
- `client.p12` (password `test-secret`), `client_bundle.pem` (unencrypted PEM),
  `client.pem` / `client.key` – client certificate
