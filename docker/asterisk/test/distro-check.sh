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

# The libraries built from source carry Ubuntu's hardening (#101): full
# RELRO with BIND_NOW. The host needs readelf (binutils).
libs=$(mktemp -d)
tar -xzf "$tarball" -C "$libs" --wildcards '*/libtiff.so.*' '*/libsrtp2.so.*'
for lib in $(find "$libs" -type f -name 'lib*.so.*'); do
	if ! readelf -d "$lib" | grep -Eq 'BIND_NOW|FLAGS_1.*NOW'; then
		echo "distro-check: $(basename "$lib") is linked without BIND_NOW"
		failed+=("hardening")
	fi
	if ! readelf -lW "$lib" | grep -q GNU_RELRO; then
		echo "distro-check: $(basename "$lib") has no RELRO"
		failed+=("hardening")
	fi
done
if [ -z "$(find "$libs" -type f -name 'lib*.so.*')" ]; then
	echo "distro-check: the tarball has no libtiff or libsrtp"
	failed+=("hardening")
fi
rm -rf "$libs"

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
