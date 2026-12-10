#!/usr/bin/env bash
# Runs integration_test/desktop_walkthrough_test.dart on this Windows machine
# against the fake NeoPBX at a scaling of its screens, and keeps a picture of
# the whole screen after each step. Usage, from apps/mobile:
#
#   tool/ci_desktop_walkthrough.sh <scaling in per cent> <picture folder>
#
# With SCREENS=3 the runner's other screens (a virtual display driver) are put
# left and right of the main one, which alone takes the scaling, as on the
# owner's PC.
set -euo pipefail

scale="${1:?scaling, such as 125}"
out="${2:?picture folder}"
port=3399
cd "$(dirname "$0")/.."
dart run tool/gen_api.dart
mkdir -p "$out"
script="$(cygpath -w "$PWD/tool/windows_screen.ps1")"
powershell -NoProfile -ExecutionPolicy Bypass -File "$script" -Action resolution -Width 1920 -Height 1080
if [ "${SCREENS:-1}" -gt 1 ]; then
  powershell -NoProfile -ExecutionPolicy Bypass -File "$script" -Action arrange
  # Arranging gives the main screen its old mode back.
  powershell -NoProfile -ExecutionPolicy Bypass -File "$script" -Action resolution -Width 1920 -Height 1080
  powershell -NoProfile -ExecutionPolicy Bypass -File "$script" -Action scale -Value 100
  powershell -NoProfile -ExecutionPolicy Bypass -File "$script" -Action scale -Value "$scale" -MainOnly
else
  powershell -NoProfile -ExecutionPolicy Bypass -File "$script" -Action scale -Value "$scale"
fi

log="$(mktemp)"
dart run tool/fake_server.dart --port "$port" >"$log" 2>&1 &
fake=$!
trap 'kill "$fake" 2>/dev/null || true; rm -f "$log"' EXIT
for _ in $(seq 1 120); do
  if grep -q "fake NeoPBX at" "$log" 2>/dev/null; then break; fi
  sleep 0.5
done
password="$(sed -n 's/^password: \([^,]*\),.*/\1/p' "$log")"
[ -n "$password" ] || { cat "$log"; echo "the fake server did not start" >&2; exit 1; }

# A new start each time: the app's folder of an earlier scaling goes.
rm -rf "$LOCALAPPDATA/NeoPBX" "$APPDATA/NeoPBX" 2>/dev/null || true

flutter test integration_test/desktop_walkthrough_test.dart -d windows \
  --dart-define=NEOPBX_ALLOW_HTTP=true \
  --dart-define="NEOPBX_TEST_URL=http://127.0.0.1:$port" \
  --dart-define="NEOPBX_TEST_PASSWORD=$password" \
  --dart-define="NEOPBX_SHOT_DIR=$(cygpath -w "$out")" \
  --dart-define="NEOPBX_SHOT_SCRIPT=$script" \
  --dart-define="NEOPBX_SHOT_PREFIX=windows-$scale$( [ "${SCREENS:-1}" -gt 1 ] && echo "-$SCREENS-screens")" \
  --dart-define="NEOPBX_WALK_SCREENS=${SCREENS:-1}"
