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
# The API client is not in git; flutter build compiles before its hook has
# written it, so write it first (docs/mobile.md)
dart run tool/gen_api.dart

# A new person's folders on Linux: the app starts signed out, whatever ran
# before in this session.
if [ "$(uname -s)" = Linux ]; then
  XDG_DATA_HOME="$(mktemp -d)" XDG_CONFIG_HOME="$(mktemp -d)" XDG_STATE_HOME="$(mktemp -d)"
  export XDG_DATA_HOME XDG_CONFIG_HOME XDG_STATE_HOME
fi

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

# Root's policy file is made through sudo where the runner allows it
# without a password: there the smoke test must make and read it.
root_policy=optional
if [ "$device" != windows ] && sudo -n true 2>/dev/null; then root_policy=required; fi

flutter test integration_test/desktop_smoke_test.dart -d "$device" \
  --dart-define=NEOPBX_ALLOW_HTTP=true \
  --dart-define="NEOPBX_TEST_URL=http://127.0.0.1:$port" \
  --dart-define="NEOPBX_TEST_PASSWORD=$password" \
  --dart-define="NEOPBX_TEST_AUDIO=$audio" \
  --dart-define="NEOPBX_TEST_ROOT_POLICY=$root_policy"

# The runner hands --server= of the start to the app.
if [ "$device" = linux ]; then
  flutter drive -d linux --driver=test_driver/integration_test.dart \
    --target=integration_test/desktop_server_argument_test.dart \
    -a --server=https://pbx.fernhill.example
fi
