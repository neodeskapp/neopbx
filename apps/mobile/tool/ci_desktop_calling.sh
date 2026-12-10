#!/usr/bin/env bash
# Runs the desktop app's calling test (integration_test/desktop_calling_test.dart)
# on Linux against a seeded NeoPBX server, Asterisk 24 and the phone farm.
# Expects the server and Asterisk running, PulseAudio with the virtual
# microphone and speaker (mic_sink, virt_mic, spk_sink) and an X display, as
# the CI job "desktop app (Linux)" starts them; then the harness in
# packages/call_engine/tool/asterisk_test drives the phone farm and checks the
# audio while the app runs.
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/../../.." && pwd)"
mobile_dir="$repo_root/apps/mobile"

# A new person's folders on Linux: the app starts signed out, whatever ran
# before in this session.
if [ "$(uname -s)" = Linux ]; then
  XDG_DATA_HOME="$(mktemp -d)" XDG_CONFIG_HOME="$(mktemp -d)" XDG_STATE_HOME="$(mktemp -d)"
  export XDG_DATA_HOME XDG_CONFIG_HOME XDG_STATE_HOME
fi

if [ -z "${NEOPBX_URL:-}" ] || [ -z "${NEOPBX_PASSWORD:-}" ] || [ -z "${DISPLAY:-}" ]; then
  echo "ci_desktop_calling.sh: NEOPBX_URL, NEOPBX_PASSWORD and DISPLAY are required" >&2
  exit 2
fi

driver_script="$(mktemp "${TMPDIR:-/tmp}/neopbx-desktop-driver-XXXXXX.sh")"
trap 'rm -f "$driver_script"' EXIT

# The harness starts the driver with NEOPBX_CONTROL_URL set to its control
# server on this machine.
cat >"$driver_script" <<'DRIVER'
#!/usr/bin/env bash
set -euo pipefail
cd "$MOBILE_DIR"
# The API client is not in git; flutter build compiles before its hook has
# written it, so write it first (docs/mobile.md)
dart run tool/gen_api.dart
test_file="${DESKTOP_TEST:-integration_test/desktop_calling_test.dart}"
echo "=== Running $test_file on Linux ==="
flutter test "$test_file" -d linux ${DESKTOP_TEST_FLAGS:-} \
  --dart-define=NEOPBX_ALLOW_HTTP=true \
  --dart-define="NEOPBX_TEST_URL=${NEOPBX_URL}" \
  --dart-define="NEOPBX_TEST_PASSWORD=${NEOPBX_PASSWORD}" \
  --dart-define="NEOPBX_CONTROL_URL=${NEOPBX_CONTROL_URL}"
DRIVER
chmod +x "$driver_script"

export MOBILE_DIR="$mobile_dir"
export NEOPBX_SIP_ADDR="${NEOPBX_SIP_ADDR:-127.0.0.1:5060}"
export CALL_ENGINE_DESKTOP=1
export CALL_ENGINE_DRIVER_CMD="bash '$driver_script'"
export CALL_ENGINE_SHOT_DIR="$mobile_dir/build/screenshots"
export CALL_ENGINE_AUDIO_DIR="$mobile_dir/build/screenshots/audio"

cd "$repo_root/apps/mobile/packages/call_engine/tool/asterisk_test"
go run .
