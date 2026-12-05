#!/bin/bash
# Prints the "<source package> <version>" lines of debian-sources.txt for an
# image: the source of every installed Debian package and the sources named
# in their Built-Using and Static-Built-Using fields, for each platform. It
# reads the dpkg status file and runs nothing in the image, so a foreign
# architecture needs no emulation. Merge the output into debian-sources.txt
# after the base image or the snapshot moves; the image build names the
# lines it misses as well.
#
# Usage: debian-sources.sh <image> [platform ...]
#   platforms default to linux/amd64 and linux/arm64
set -euo pipefail

image=$1
shift
platforms=("$@")
if [ "${#platforms[@]}" = 0 ]; then
	platforms=(linux/amd64 linux/arm64)
fi

tmp=$(mktemp -d)
name=${ASTERISK_TEST_CONTAINER_PREFIX:-neopbx-asterisk-build-}debian-sources-$$
cleanup() {
	docker rm -f "$name" > /dev/null 2>&1 || true
	rm -rf "$tmp"
}
trap cleanup EXIT

for platform in "${platforms[@]}"; do
	docker create --quiet --platform "$platform" --name "$name" "$image" > /dev/null
	docker cp "$name:/var/lib/dpkg/status" "$tmp/status"
	docker rm "$name" > /dev/null
	awk '
		/^Package:/ { src = ""; sver = ""; ver = ""; bu = "" }
		/^Version:/ { ver = $2 }
		/^Source:/ { src = $2; if ($3 ~ /^\(/) { sver = $3; gsub(/[()]/, "", sver) } }
		/^Package:/ { pkg = $2 }
		/^(Built-Using|Static-Built-Using):/ { sub(/^[^:]*: */, ""); bu = bu ", " $0 }
		/^$/ {
			if (pkg == "") next
			print (src == "" ? pkg : src), (sver == "" ? ver : sver)
			n = split(bu, a, /, */)
			for (i = 1; i <= n; i++) {
				if (a[i] == "") continue
				x = a[i]; sub(/ \(= /, " ", x); sub(/\)/, "", x); print x
			}
			pkg = ""
		}' "$tmp/status"
done | LC_ALL=C sort -u
