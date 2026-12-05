#!/bin/bash
# Exercise Asterisk's SIP TLS listener with the host's OpenSSL client: TLS 1.2
# and 1.3 complete with certificate verification, TLS 1.0 and 1.1 are refused.
# The transport uses method sslv23, so the lower limit is the one in the
# bundled openssl.cnf.
# Usage: check-tls.sh <container-name> <test-config-dir>
set -euo pipefail

address=$(docker port "$1" 5061/tcp)
failed=0

for v in 1.2 1.3; do
	if ! handshake=$(timeout 10 openssl s_client -connect "$address" "-tls${v/./_}" -brief \
		-CAfile "$2/tls.crt" -verify_hostname localhost -verify_return_error </dev/null 2>&1) ||
		! grep -qx "Protocol version: TLSv$v" <<<"$handshake" ||
		! grep -qx 'Verification: OK' <<<"$handshake"; then
		echo "FAIL: SIP TLS $v handshake on $address"
		echo "$handshake"
		failed=1
	fi
done

# The client allows the old versions (security level 0), so the refusal must
# be the server's protocol version alert.
for v in 1 1.1; do
	handshake=$(timeout 10 openssl s_client -connect "$address" "-tls${v/./_}" -brief \
		-cipher 'DEFAULT:@SECLEVEL=0' </dev/null 2>&1) || true
	if ! grep -q 'alert protocol version' <<<"$handshake"; then
		echo "FAIL: SIP TLS on $address does not refuse TLS $v"
		echo "$handshake"
		failed=1
	fi
done

[ "$failed" = 0 ] || exit 1
echo "pjsip: TLS 1.2 and 1.3 handshakes with certificate verification passed, TLS 1.0 and 1.1 refused"
