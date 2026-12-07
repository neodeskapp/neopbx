#!/bin/sh
#
# Builds the gateway neopbx-sbc for every machine it runs on, the way CI
# and the publish workflow do:
#
#   install/sbc/build.sh OUTDIR
#
# OUTDIR gets neopbx-sbc-<version>-linux-<arch> for amd64, arm64 and armv7,
# each with a .sha256 file. The gateway is pure Go, so one machine builds
# all three.

set -eu

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
out=${1:?usage: build.sh OUTDIR}
mkdir -p "$out"
out=$(cd "$out" && pwd)
version=$(tr -d '[:space:]' <"$repo/VERSION")

for arch in amd64 arm64 armv7; do
	f=neopbx-sbc-$version-linux-$arch
	goarch=$arch
	goarm=
	if [ "$arch" = armv7 ]; then
		goarch=arm
		goarm=7
	fi
	(cd "$repo/neopbx-server" &&
		CGO_ENABLED=0 GOOS=linux GOARCH=$goarch GOARM=$goarm \
			go build -trimpath -ldflags "-s -w" -o "$out/$f" ./cmd/neopbx-sbc)
	(cd "$out" && sha256sum "$f" >"$f.sha256")
	echo "$out/$f"
done
