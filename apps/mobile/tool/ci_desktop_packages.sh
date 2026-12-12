#!/usr/bin/env bash
# Builds the desktop app for release with <version>, packages it
# (tool/package_linux.sh), then installs, starts and removes each package
# (docs/mobile.md, "Packages") on this runner: the deb with apt, the
# AppImage as it is, the rpm with dnf in a Fedora container. Started, each
# must write its start with the build's version into the app's log and keep
# running; removed, nothing of it may stay. Usage, from apps/mobile:
#
#   tool/ci_desktop_packages.sh <version>
set -euo pipefail

version="${1:?version}"
cd "$(dirname "$0")/.."
# The API client is not in git; the build compiles before its hook has
# written it, so write it first (docs/mobile.md)
dart run tool/gen_api.dart
flutter build linux --release --build-name="$version" --dart-define=NEOPBX_VERSION="$version"
rm -rf build/packages
bash tool/package_linux.sh "$version"
packages="$PWD/build/packages"
deb="$(ls "$packages"/neopbx-desktop-"$version"-linux-*.deb)"
rpm="$(ls "$packages"/neopbx-desktop-"$version"-linux-*.rpm)"
appimage="$(ls "$packages"/neopbx-desktop-"$version"-linux-*.AppImage)"

fail() {
  echo "ci_desktop_packages.sh: $*" >&2
  exit 1
}

# Starts $1 as a new person on an X server of its own and waits for the
# app's start in its log: the version the package was built with, then
# still running five seconds later.
start() {
  local program="$1" label="$2" home
  home="$(mktemp -d)"
  mkdir -p "$home/state" "$home/config" "$home/data"
  HOME="$home" XDG_STATE_HOME="$home/state" XDG_CONFIG_HOME="$home/config" XDG_DATA_HOME="$home/data" \
    xvfb-run -a dbus-run-session -- "$program" >"$home/out.log" 2>&1 &
  local pid=$! found=""
  for _ in $(seq 1 60); do
    found="$(grep -rhs '"event":"start"' "$home/state/neopbx/logs" || true)"
    [ -n "$found" ] && break
    kill -0 "$pid" 2>/dev/null || break
    sleep 1
  done
  if [ -z "$found" ]; then
    cat "$home/out.log" >&2
    fail "$label did not start"
  fi
  grep -q "\"version\":\"$version\"" <<<"$found" || fail "$label started as another version: $found"
  sleep 5
  kill -0 "$pid" 2>/dev/null || { cat "$home/out.log" >&2; fail "$label ended after its start"; }
  pkill -TERM -P "$pid" 2>/dev/null || true
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
  pkill -f /opt/neopbx/neopbx 2>/dev/null || true
  echo "$label: started as $version"
}

# The deb, with apt as a person would.
sudo apt-get install -y "$deb" >/dev/null
[ "$(cat /opt/neopbx/package-kind)" = deb ] || fail "the deb's package kind is not deb"
[ -f /usr/share/applications/neopbx.desktop ] || fail "the deb has no menu entry"
start /usr/bin/neopbx deb
sudo apt-get remove -y neopbx-desktop >/dev/null
for p in /opt/neopbx /usr/bin/neopbx /usr/share/applications/neopbx.desktop; do
  [ ! -e "$p" ] && [ ! -L "$p" ] || fail "$p is still there after removing the deb"
done
echo "deb: installed, started and removed"

# The AppImage, as it is downloaded.
chmod +x "$appimage"
start "$appimage" AppImage

# The rpm, with dnf on Fedora: installed, its kind, removed.
docker run --rm -v "$packages:/packages:ro" fedora:41 bash -c "
  set -e
  dnf -q install -y /packages/$(basename "$rpm") >/dev/null
  [ \"\$(cat /opt/neopbx/package-kind)\" = rpm ]
  [ -x /opt/neopbx/neopbx ] && [ -L /usr/bin/neopbx ]
  dnf -q remove -y neopbx-desktop >/dev/null
  [ ! -e /opt/neopbx ] && [ ! -L /usr/bin/neopbx ]
"
echo "rpm: installed and removed on Fedora"
