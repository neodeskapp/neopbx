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

# The runners' close flow (native/close_flow.h), checked on its own.
if [ "$(uname -s)" = Linux ]; then
  close_test="$(mktemp)"
  c++ -std=c++17 -Wall -Wextra -Werror -o "$close_test" native/close_flow_test.cpp
  "$close_test"
  rm -f "$close_test"
fi

# Windows: the policy check takes PowerShell from the folder Windows names,
# also when SystemRoot and windir point somewhere else (a person can set
# them). The check runs in a program of its own with them pointing at a
# folder whose PowerShell answers with another file; it must read the file
# an administrator wrote.
if [ "$device" = windows ]; then
  probe="$(mktemp -d)"
  dart compile exe tool/policy_check_probe.dart -o "$probe/probe.exe" >/dev/null
  dart compile exe tool/fake_powershell.dart -o "$probe/fake.exe" >/dev/null
  mkdir -p "$probe/fake/System32/WindowsPowerShell/v1.0"
  cp "$probe/fake.exe" "$probe/fake/System32/WindowsPowerShell/v1.0/powershell.exe"
  policy_dir="$(cygpath -u "$PROGRAMDATA")/NeoPBX"
  mkdir -p "$policy_dir"
  printf '{"open_phone_links": false}' >"$policy_dir/policy.json"
  fake_root="$(cygpath -w "$probe/fake")"
  read_back="$(SystemRoot="$fake_root" windir="$fake_root" "$probe/probe.exe" "$(cygpath -w "$policy_dir/policy.json")")"
  rm -rf "$policy_dir" "$probe"
  read_back="${read_back//$'\r'/}"
  if [ "$read_back" != '{"open_phone_links": false}' ]; then
    echo "ci_desktop_smoke.sh: with SystemRoot elsewhere the policy check read: $read_back" >&2
    exit 1
  fi
  echo "policy check: PowerShell from Windows' own folder, SystemRoot elsewhere"
fi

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
