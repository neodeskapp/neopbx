#!/usr/bin/env bash
# Runs the real-Asterisk call_engine integration test against a seeded NeoPBX
# server and NeoPBX's Asterisk 24 image from the test stack (docs/test-stack.md).
#
# Prerequisites on Linux:
#   - neopbx-server and devseed binaries in NEOPBX_BIN_DIR (default: $RUNNER_TEMP/bin)
#   - Built Linux bundle of example/ in CALL_ENGINE_APP_BIN
#   - Docker with NeoPBX's Asterisk image available (docker/asterisk/get.sh)
#   - pulseaudio, pacat, parec, pactl, xvfb-run, go
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/../../../../../.." && pwd)"
bin_dir="${NEOPBX_BIN_DIR:-${RUNNER_TEMP:-/tmp}/neopbx-bin}"
app_bin="${CALL_ENGINE_APP_BIN:-$repo_root/apps/mobile/packages/call_engine/example/build/linux/x64/release/bundle/call_engine_example}"
stack_name="call-engine-it"
ast_dir="/tmp/neopbx-asterisk-${stack_name}"
ast_container="neopbx-${stack_name}-asterisk"
pulse_dir="/tmp/pulse-call-engine-$$"

if [ ! -x "$app_bin" ]; then
  echo "run.sh: built example app missing at $app_bin" >&2
  exit 2
fi

cleanup() {
  local rc=$?
  set +e
  if [ "$rc" -ne 0 ]; then
    echo "=== NeoPBX server log ===" >&2
    "$repo_root/.github/test-stack/up.sh" logs "$stack_name" >&2 || true
    echo "=== Asterisk container log (tail 120) ===" >&2
    docker logs --tail 120 "$ast_container" >&2 || true
  fi
  docker rm -f "$ast_container" >/dev/null 2>&1 || true
  "$repo_root/.github/test-stack/up.sh" stop "$stack_name" >/dev/null 2>&1 || true
  if [ -n "${XDG_RUNTIME_DIR:-}" ]; then
    pulseaudio --kill >/dev/null 2>&1 || true
  fi
  sudo rm -rf "$ast_dir" >/dev/null 2>&1 || rm -rf "$ast_dir" >/dev/null 2>&1 || true
  rm -rf "$pulse_dir" >/dev/null 2>&1 || true
  exit "$rc"
}
trap cleanup EXIT

# 1. Start isolated PulseAudio with a remapped non-monitor virtual microphone
#    (libwebrtc skips PulseAudio .monitor sources) and a virtual speaker sink.
mkdir -p "$pulse_dir"
chmod 700 "$pulse_dir"
export XDG_RUNTIME_DIR="$pulse_dir"
export PULSE_RUNTIME_PATH="$pulse_dir/pulse"

pulseaudio --daemonize=yes --exit-idle-time=-1 --disallow-exit -n \
  --load="module-native-protocol-unix" \
  --load="module-null-sink sink_name=mic_sink rate=48000 channels=1 sink_properties=device.description=CallEngineMic" \
  --load="module-remap-source master=mic_sink.monitor source_name=virt_mic rate=48000 channels=1 source_properties=device.description=VirtualMic" \
  --load="module-null-sink sink_name=spk_sink rate=48000 channels=1 sink_properties=device.description=CallEngineSpeaker"

for _ in $(seq 1 30); do
  if pactl info >/dev/null 2>&1; then
    break
  fi
  sleep 0.2
done
pactl set-default-source virt_mic
pactl set-default-sink spk_sink

# 2. Prepare shared Asterisk directories per docs/test-stack.md.
if ! getent group neopbx-asterisk >/dev/null 2>&1; then
  sudo groupadd --system --gid 5060 neopbx-asterisk
fi
sudo usermod -aG neopbx-asterisk "$USER"
sudo rm -rf "$ast_dir"
mkdir -p "$ast_dir"
chmod 0755 "$ast_dir"
sudo install -d -m 2750 -o "$USER" -g 5060 "$ast_dir/etc" "$ast_dir/media"
sudo install -d -m 0750 -o 5060 -g 5060 "$ast_dir/spool" "$ast_dir/spool/recording" "$ast_dir/lib" "$ast_dir/run"
sudo install -d -m 2770 -o 5060 -g 5060 "$ast_dir/spool/fax"

# 3. Start seeded NeoPBX server wired to real Asterisk.
sg neopbx-asterisk -c "cd '$repo_root' && STACK_SESSION_LIMIT=off .github/test-stack/up.sh start '$stack_name' '$bin_dir' \
  NEOPBX_ASTERISK=on \
  NEOPBX_ASTERISK_CONFIG_DIR='$ast_dir/etc' \
  NEOPBX_ASTERISK_SPOOL_DIR='$ast_dir/spool' \
  NEOPBX_ASTERISK_CONTROL='$ast_dir/run/asterisk.ctl' \
  NEOPBX_MEDIA_DIR='$ast_dir/media' \
  NEOPBX_EXTERNAL_ADDRESS=192.0.2.10 \
  NEOPBX_LOCAL_NETWORKS=127.0.0.0/8"

for _ in $(seq 1 60); do
  [ -f "$ast_dir/etc/pjsip_transports.conf" ] && break
  sleep 0.5
done
if [ ! -f "$ast_dir/etc/pjsip_transports.conf" ]; then
  echo "run.sh: Asterisk config files did not appear" >&2
  exit 1
fi
chmod -R g+rX "$ast_dir/media"

# 4. Start Asterisk 24 container on host network.
ast_image="$("$repo_root/docker/asterisk/get.sh")"
docker rm -f "$ast_container" >/dev/null 2>&1 || true
docker run -d --name "$ast_container" --network host --cap-drop ALL \
  --security-opt no-new-privileges:true \
  -v "$ast_dir/etc:/etc/asterisk:ro" \
  -v "$ast_dir/etc:$ast_dir/etc:ro" \
  -v "$ast_dir/media:$ast_dir/media:ro" \
  -v "$ast_dir/spool:$ast_dir/spool" \
  -v "$ast_dir/run:$ast_dir/run" \
  -v "$ast_dir/lib:/var/lib/asterisk" \
  "$ast_image" >/dev/null

server_url="$("$repo_root/.github/test-stack/up.sh" url "$stack_name")"
secrets_dir="$("$repo_root/.github/test-stack/up.sh" secrets "$stack_name")"

connected=0
for _ in $(seq 1 90); do
  health="$(curl -sf "$server_url/api/health" 2>/dev/null || true)"
  if grep -q '"asterisk":"connected"' <<<"$health"; then
    connected=1
    break
  fi
  sleep 0.5
done
if [ "$connected" -ne 1 ]; then
  echo "run.sh: NeoPBX server did not report asterisk connected (last health: ${health:-none})" >&2
  exit 1
fi

# 5. Run the Go test harness + built Flutter Linux example app.
NEOPBX_PASSWORD="$(cat "$secrets_dir/e2e_password")"
export NEOPBX_URL="$server_url"
export NEOPBX_PASSWORD
export NEOPBX_SIP_ADDR="127.0.0.1:5060"
export CALL_ENGINE_APP_BIN="$app_bin"

cd "$repo_root/apps/mobile/packages/call_engine/tool/asterisk_test"
go run .
