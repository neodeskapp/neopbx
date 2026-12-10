#!/usr/bin/env bash
# Runs the phone app's push test on an Android emulator (docs/mobile.md,
# "Push"): a seeded NeoPBX server with real Asterisk 24, the phone farm, and
# the push relay with a fake Google service that the harness runs
# (packages/call_engine/tool/asterisk_test/push_steps.go). Expected to run
# inside reactivecircus/android-emulator-runner after PulseAudio, NeoPBX and
# Asterisk are started. The server must trust NEOPBX_PUSH_RELAY_CERT
# (SSL_CERT_FILE) and allow its network (NEOPBX_PUSH_RELAY_NETWORKS).
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/../../.." && pwd)"
mobile_dir="$repo_root/apps/mobile"

for v in NEOPBX_URL NEOPBX_PORT NEOPBX_PASSWORD NEOPBX_PUSH_RELAY_ADDR NEOPBX_PUSH_RELAY_CERT NEOPBX_PUSH_RELAY_KEY; do
  if [ -z "${!v:-}" ]; then
    echo "ci_android_push.sh: $v is required" >&2
    exit 2
  fi
done

echo "=== Configuring emulator audio and permissions ==="
(timeout 90 adb shell am wait-for-broadcast-idle || true)
adb reverse "tcp:${NEOPBX_PORT}" "tcp:${NEOPBX_PORT}"
adb emu avd hostmicon || true
adb shell settings put system sound_effects_enabled 0 || true
adb shell settings put system dtmf_tone 0 || true
adb shell cmd audio set-ringer-mode SILENT >/dev/null 2>&1 || true
for _ in $(seq 1 15); do
  adb shell cmd media_session volume --stream 0 --adj raise >/dev/null 2>&1 || true
  adb shell cmd media_session volume --stream 2 --adj raise >/dev/null 2>&1 || true
done

driver_script="$(mktemp /tmp/neopbx-android-push-XXXXXX.sh)"
cleanup() {
  local rc=$?
  rm -f "$driver_script"
  if [ "$rc" -ne 0 ]; then
    echo "=== Dart (flutter) log ===" >&2
    adb logcat -d -s flutter | tail -n 150 >&2 || true
    echo "=== Android logcat (push, calls, tail) ===" >&2
    adb logcat -d | grep -E "flutter|neopbx|Telecom|DebugPush|ActivityManager.*(neopbx|Foreground)" | tail -n 200 >&2 || true
    echo "=== Notifications ===" >&2
    adb shell dumpsys notification --noredact | grep -A3 "pkg=org.neopbx.app" | head -n 60 >&2 || true
  fi
  exit "$rc"
}
trap cleanup EXIT

control_port="${CALL_ENGINE_CONTROL_PORT:-18955}"

cd "$mobile_dir"
# The API client is not in git; flutter build compiles before its hook has
# written it, so write it first (docs/mobile.md)
dart run tool/gen_api.dart
echo "=== Building the debug app with the push test ==="
flutter build apk --debug \
  -t integration_test/push_test.dart \
  --dart-define=NEOPBX_ALLOW_HTTP=true \
  --dart-define=NEOPBX_TEST_PURE_TONES=true \
  --dart-define="NEOPBX_TEST_URL=http://127.0.0.1:${NEOPBX_PORT}" \
  --dart-define="NEOPBX_TEST_PASSWORD=${NEOPBX_PASSWORD}" \
  --dart-define="NEOPBX_CONTROL_URL=http://10.0.2.2:${control_port}"

echo "=== Installing the APK with runtime permissions granted ==="
adb install -r -g build/app/outputs/flutter-apk/app-debug.apk
adb shell pm grant org.neopbx.app android.permission.RECORD_AUDIO || true
adb shell pm grant org.neopbx.app android.permission.POST_NOTIFICATIONS || true
# A side-loaded app on Android 14 may lose the full-screen incoming call
# screen; a phone app from the store has it (docs/mobile-telecom.md).
adb shell appops set org.neopbx.app USE_FULL_SCREEN_INTENT allow || true
adb shell locksettings set-disabled false >/dev/null 2>&1 || true

cat >"$driver_script" <<'DRIVER'
#!/usr/bin/env bash
set -euo pipefail
cd "$MOBILE_DIR"

(timeout 60 adb shell am wait-for-broadcast-idle || true)
adb reverse "tcp:${NEOPBX_PORT}" "tcp:${NEOPBX_PORT}"

echo "=== On the device: sign in and register for push ==="
# flutter drive at times never returns after a passed run (#787). The host's
# steps below still have to run, so only this part ends a minute after
# "All tests passed!"; the job's own bound covers the steps.
BOUNDED_GRACE=60 "$MOBILE_DIR/../../.github/emulator/bounded.sh" 900 flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/push_test.dart \
  --use-application-binary=build/app/outputs/flutter-apk/app-debug.apk \
  --keep-app-running

step() {
  echo "=== $1 ==="
  curl -fsS --max-time 300 -X POST -H 'Content-Type: application/json' \
    --data-binary "$2" "${NEOPBX_HOST_CONTROL_URL}/step/$1"
  echo
}
step push-call '{"target":"200","caller":"Jonas Weber"}'
step push-call-again '{"target":"200","caller":"Jonas Weber"}'
step push-message "$(printf '{"sender":"e2e_user","password":"%s","to":"e2e_owner","text":"Is the 3 pm meeting still on?"}' "$NEOPBX_PASSWORD")"
step push-call-frozen '{"target":"200","caller":"Jonas Weber"}'
DRIVER
chmod +x "$driver_script"

export MOBILE_DIR="$mobile_dir"
export NEOPBX_PORT NEOPBX_PASSWORD
export NEOPBX_SIP_ADDR="${NEOPBX_SIP_ADDR:-127.0.0.1:5060}"
export CALL_ENGINE_CONTROL_LISTEN="0.0.0.0:${control_port}"
export CALL_ENGINE_DRIVER_CMD="bash '$driver_script'"
# Audio through the emulator drops blocks and wobbles; the checks know its
# pattern (emulator.go in the harness, #853)
export CALL_ENGINE_EMULATOR_AUDIO=1

cd "$repo_root/apps/mobile/packages/call_engine/tool/asterisk_test"
go run .
