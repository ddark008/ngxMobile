#!/usr/bin/env bash
# Captures the README screenshots from a real app build on a connected
# Android device/emulator: runs the integration test (which drives the app
# against a real Paperless-ngx server) and grabs the device screen with
# `adb screencap` whenever the test prints a NGX_SCREENSHOT:<name> marker.
#
#   PAPERLESS_URL=http://10.0.2.2:8000 tool/screenshots.sh [serial]
#
# Screenshots are written to docs/screenshots/.
set -euo pipefail
SERIAL="${1:-emulator-5554}"
OUT="docs/screenshots"
mkdir -p "$OUT"
flutter test integration_test/app_test.dart -d "$SERIAL" \
  --dart-define=SCREENSHOTS=true \
  --dart-define=PAPERLESS_URL="${PAPERLESS_URL:-http://10.0.2.2:8000}" \
  --dart-define=PAPERLESS_USER="${PAPERLESS_USER:?set PAPERLESS_USER}" \
  --dart-define=PAPERLESS_PASSWORD="${PAPERLESS_PASSWORD:?set PAPERLESS_PASSWORD}" 2>&1 |
  while IFS= read -r line; do
    echo "$line"
    if [[ "$line" == *NGX_SCREENSHOT:* ]]; then
      name="${line##*NGX_SCREENSHOT:}"
      name="${name//[^a-zA-Z0-9_]/}"
      adb -s "$SERIAL" exec-out screencap -p > "$OUT/$name.png"
      echo ">>> captured $name"
    fi
  done
