#!/bin/bash
# Proves that one tarball runs on every supported system: unpacks it in a
# plain Debian 12, Debian 13, Ubuntu 22.04 and Ubuntu 24.04 container, starts
# Asterisk with the test configuration and runs check.sh in each.
#
# Usage: distro-check.sh <tarball> [image ...]
# The images default to the four supported systems. The tarball's
# architecture must match the host's.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
tarball=$(realpath "$1")
shift
images=("$@")
if [ "${#images[@]}" = 0 ]; then
	images=(debian:12-slim debian:13-slim ubuntu:22.04 ubuntu:24.04)
fi

conf=$(mktemp -d)
trap 'rm -rf "$conf"' EXIT
"$here/make-config.sh" "$conf"

failed=()
for image in "${images[@]}"; do
	name=neopbx-asterisk-build-distro-$(tr -c 'a-z0-9\n' '-' <<<"$image")
	echo "=== $image"
	if docker run --rm --name "$name" \
		-v "$tarball:/neopbx/asterisk.tar.gz:ro" \
		-v "$conf:/etc/asterisk:ro" \
		-v "$here/check.sh:/neopbx/check.sh:ro" \
		"$image" bash -c '
			set -e
			tar -xzf /neopbx/asterisk.tar.gz -C /
			mkdir -p /var/lib/asterisk /var/spool/asterisk /var/log/asterisk /run/asterisk /var/cache/asterisk
			. /etc/os-release
			echo "system: $PRETTY_NAME, glibc $(ldd --version | head -n1 | awk "{ print \$NF }")"
			/neopbx/check.sh --start'; then
		echo "=== $image: passed"
	else
		echo "=== $image: FAILED"
		failed+=("$image")
	fi
done

if [ "${#failed[@]}" != 0 ]; then
	echo "distro-check: failed on ${failed[*]}"
	exit 1
fi
echo "distro-check: passed on ${images[*]}"
