#!/bin/bash
#
# Tests of the installer's release check: a SHA256SUMS signed with a key
# made here passes, a changed one or another key's signature fails, and a
# file that does not match its line fails. Needs openssl; no network, no
# root. CI runs it with the other install tests.
#
#   install/test/release.sh

set -Eeuo pipefail

here=$(cd "$(dirname "$0")" && pwd)
install=$(cd "$here/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

# shellcheck source=install/install.sh
. "$install/install.sh"
set +e

check() {
	local what=$1 want=$2 got=$3
	if [ "$want" = "$got" ]; then
		printf 'ok   %s\n' "$what"
	else
		printf 'FAIL %s\n  want: %s\n  got:  %s\n' "$what" "$want" "$got"
		failures=$((failures + 1))
	fi
}

openssl genpkey -algorithm ed25519 -out "$work/key.pem" 2>/dev/null
openssl pkey -in "$work/key.pem" -pubout -out "$work/pub.pem"
openssl genpkey -algorithm ed25519 -out "$work/other.pem" 2>/dev/null
mkdir "$work/rel"
printf 'services: {}\n' >"$work/rel/compose.yml"
(cd "$work/rel" && sha256sum compose.yml >SHA256SUMS)
openssl pkeyutl -sign -inkey "$work/key.pem" -rawin -in "$work/rel/SHA256SUMS" -out "$work/rel/SHA256SUMS.sig"

verify_sums "$work/rel" "$work/pub.pem"
check "a SHA256SUMS signed with the release key checks" 0 $?
check_sum "$work/rel" compose.yml
check "a file that matches its line checks" 0 $?
check_sum "$work/rel" neopbx.sh
check "a file SHA256SUMS does not name fails" 1 $?

printf 'services: {x: 1}\n' >"$work/rel/compose.yml"
check_sum "$work/rel" compose.yml
check "a changed file fails" 1 $?

cp "$work/rel/SHA256SUMS" "$work/sums"
printf '%s  neopbx.sh\n' "$(printf x | sha256sum | cut -d' ' -f1)" >>"$work/rel/SHA256SUMS"
verify_sums "$work/rel" "$work/pub.pem"
check "a changed SHA256SUMS fails" 1 $?
cp "$work/sums" "$work/rel/SHA256SUMS"

openssl pkeyutl -sign -inkey "$work/other.pem" -rawin -in "$work/rel/SHA256SUMS" -out "$work/rel/SHA256SUMS.sig"
verify_sums "$work/rel" "$work/pub.pem"
check "another key's signature fails" 1 $?

# The installer carries the key the server checks updates with
want=$(grep -v '^#' "$install/../neopbx-server/updater/release-key.pub" | sed '/^$/d')
check "install.sh carries the server's release key" "$want" "$RELEASE_KEY"

# Without a key a release is refused, and says so
out=$( (RELEASE_KEY="" NATIVE=false RELEASE=1.0.0 install_release) 2>&1)
check "without a release key a release is refused" 1 "$(grep -c 'no release key yet' <<<"$out")"

[ "$failures" -eq 0 ] || { printf '%d failed\n' "$failures"; exit 1; }
printf 'all passed\n'
