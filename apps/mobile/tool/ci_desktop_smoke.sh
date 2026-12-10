#!/usr/bin/env bash
# Runs integration_test/desktop_smoke_test.dart on this Windows or macOS
# machine against the fake NeoPBX (tool/fake_server.dart), which it starts
# and stops. Usage, from apps/mobile:
#
#   tool/ci_desktop_smoke.sh windows|macos [required|optional]
#
# The second argument says whether the microphone check must pass (a
# runner with an audio input device) or may say there is none.
set -euo pipefail

device="${1:?windows or macos}"
audio="${2:-optional}"
port=3399
cd "$(dirname "$0")/.."

log="$(mktemp)"
dart run tool/fake_server.dart --port "$port" >"$log" 2>&1 &
fake=$!
trap 'kill "$fake" 2>/dev/null || true; rm -f "$log"' EXIT
for _ in $(seq 1 120); do
  if grep -q "fake NeoPBX at" "$log" 2>/dev/null; then break; fi
  sleep 0.5
done
cat "$log"
password="$(sed -n 's/^password: \([^,]*\),.*/\1/p' "$log")"
if [ -z "$password" ]; then
  echo "ci_desktop_smoke.sh: the fake server did not start" >&2
  exit 1
fi

flutter test integration_test/desktop_smoke_test.dart -d "$device" \
  --dart-define=NEOPBX_ALLOW_HTTP=true \
  --dart-define="NEOPBX_TEST_URL=http://127.0.0.1:$port" \
  --dart-define="NEOPBX_TEST_PASSWORD=$password" \
  --dart-define="NEOPBX_TEST_AUDIO=$audio"
