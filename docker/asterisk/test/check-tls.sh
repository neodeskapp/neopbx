#!/bin/bash
# Exercise Asterisk's SIP TLS listener with the host's OpenSSL client.
# Usage: check-tls.sh <container-name> <test-config-dir>
set -euo pipefail

address=$(docker port "$1" 5061/tcp)
if ! handshake=$(timeout 10 openssl s_client -connect "$address" -tls1_2 -brief \
	-CAfile "$2/tls.crt" -verify_hostname localhost -verify_return_error </dev/null 2>&1) ||
	! grep -qx 'Protocol version: TLSv1.2' <<<"$handshake" ||
	! grep -qx 'Verification: OK' <<<"$handshake"; then
	echo "FAIL: SIP TLS handshake on $address"
	echo "$handshake"
	exit 1
fi
echo "pjsip: TLS 1.2 handshake and certificate verification passed"
