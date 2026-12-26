#!/bin/bash
# The rpm on Fedora: FROM installed and started, dnf puts TO over it, started again
set -Eeuo pipefail
from=${1:?} to=${2:?} dir=$(mktemp -d)
for v in "$from" "$to"; do
	base=https://github.com/neo-stk/neopbx/releases/download/desktop-v$v
	f=neopbx-desktop-$v-linux-x86_64.rpm
	curl -fsSL --retry 3 -o "$dir/$f" "$base/$f"
	[ "$(curl -fsSL "$base/manifest.json" | jq -r --arg n "$f" '.files[]|select(.name==$n).sha256')" = "$(sha256sum "$dir/$f" | cut -d' ' -f1)" ]
done
chmod 755 "$dir"
docker run --rm -i -v "$dir:/p:ro" fedora:41 bash -s "$from" "$to" <<'IN'
set -e
runs() { # VERSION: starts as it and stays up
	rm -rf /tmp/h; install -d -o person /tmp/h
	runuser -u person -- env HOME=/tmp/h XDG_STATE_HOME=/tmp/h/state XDG_CONFIG_HOME=/tmp/h/config XDG_DATA_HOME=/tmp/h/data \
		xvfb-run -a dbus-run-session -- /usr/bin/neopbx >/tmp/out.log 2>&1 &
	for _ in $(seq 60); do grep -rhs '"event":"start"' /tmp/h/state/neopbx/logs | grep -q "\"version\":\"$1\"" && break; sleep 1; done
	grep -rhs '"event":"start"' /tmp/h/state/neopbx/logs | grep -q "\"version\":\"$1\"" || { cat /tmp/out.log; echo "FAIL the rpm does not start as $1"; exit 1; }
	sleep 5
	pgrep -f /opt/neopbx/neopbx >/dev/null || { cat /tmp/out.log; echo "FAIL it ended after its start"; exit 1; }
	echo "ok   the rpm runs as $1"
	pkill -f /opt/neopbx/neopbx; sleep 2
}
useradd person
dnf -q install -y xorg-x11-server-Xvfb dbus-daemon libglvnd-gles libglvnd-egl mesa-libEGL mesa-dri-drivers procps-ng util-linux "/p/neopbx-desktop-$1-linux-x86_64.rpm" >/dev/null 2>&1
runs "$1"
dnf -q upgrade -y "/p/neopbx-desktop-$2-linux-x86_64.rpm" >/dev/null 2>&1
rpm -q neopbx-desktop
[ "$(rpm -q --qf '%{VERSION}' neopbx-desktop)" = "$2" ]
runs "$2"
echo "=== proven"
IN
