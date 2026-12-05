#!/bin/bash
# Proves that one tarball runs on every supported system: unpacks it in a
# plain Debian 12, Debian 13, Ubuntu 22.04 and Ubuntu 24.04 container, starts
# Asterisk with the test configuration and runs check.sh in each.
#
# Usage: distro-check.sh <tarball> [image ...]
# The images default to the four supported systems. The tarball's
# architecture must match the host's. The host needs openssl.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
tarball=$(realpath "$1")
shift
images=("$@")
if [ "${#images[@]}" = 0 ]; then
	images=(debian:12-slim debian:13-slim ubuntu:22.04 ubuntu:24.04)
fi

conf=$(mktemp -d)
name=${ASTERISK_TEST_CONTAINER_PREFIX:-neopbx-asterisk-build-}distro-$$
cleanup() {
	docker rm -f "$name" >/dev/null 2>&1 || true
	rm -rf "$conf"
}
trap cleanup EXIT
"$here/make-config.sh" "$conf"

failed=()
for image in "${images[@]}"; do
	echo "=== $image"
	if docker run -d --name "$name" \
		-v "$tarball:/neopbx/asterisk.tar.gz:ro" \
		-v "$conf:/etc/asterisk:ro" \
		-v "$here/check.sh:/neopbx/check.sh:ro" \
		-v "$here/host-openssl.cnf:/neopbx/host-openssl.cnf:ro" \
		-p 127.0.0.1::5061 \
		-e TZ=Europe/Berlin \
		"$image" bash -ec '
			tar -xzf /neopbx/asterisk.tar.gz -C /
			mkdir -p /var/lib/asterisk /var/spool/asterisk /var/log/asterisk /run/asterisk /var/cache/asterisk
			mkdir -p /usr/lib/ssl
			rm -f /usr/lib/ssl/openssl.cnf
			cp /neopbx/host-openssl.cnf /usr/lib/ssl/openssl.cnf
			. /etc/os-release
			echo "system: $PRETTY_NAME, glibc $(ldd --version | head -n1 | awk "{ print \$NF }")"
			exec /opt/neopbx/asterisk/sbin/asterisk -f -n -C /etc/asterisk/asterisk.conf >/tmp/asterisk.out 2>&1' >/dev/null &&
		docker exec "$name" /neopbx/check.sh &&
		"$here/check-tls.sh" "$name" "$conf"; then
		echo "=== $image: passed"
	else
		docker logs --tail 40 "$name" 2>&1 || true
		docker exec "$name" tail -40 /tmp/asterisk.out 2>&1 || true
		echo "=== $image: FAILED"
		failed+=("$image")
	fi
	docker rm -f "$name" >/dev/null
done

if [ "${#failed[@]}" != 0 ]; then
	echo "distro-check: failed on ${failed[*]}"
	exit 1
fi
echo "distro-check: passed on ${images[*]}"
