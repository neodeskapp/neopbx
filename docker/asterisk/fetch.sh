#!/bin/sh
# Downloads the Asterisk release, the pjproject tarball it bundles, libsrtp
# and the open-source Opus codec into /src, and stops unless each matches its pinned SHA-256 and the
# Asterisk release carries a good signature from the pinned release key.
#
# Usage: fetch.sh <recipe dir>
set -eu

recipe=$1
. "$recipe/versions.env"

mkdir -p /src
cd /src

download() {
	curl -fsSL --retry 5 --retry-delay 3 -o "$2" "$1"
}

check_sha256() {
	echo "$2  $1" | sha256sum -c - >/dev/null || {
		echo "fetch: $1 does not match its pinned SHA-256" >&2
		sha256sum "$1" >&2
		exit 1
	}
}

ast=asterisk-$ASTERISK_VERSION.tar.gz
download "$ASTERISK_URL" "$ast"
download "$ASTERISK_URL.asc" "$ast.asc"
check_sha256 "$ast" "$ASTERISK_SHA256"

# The signature must come from the pinned key: gpgv only trusts the keyring
# it is given, and the status lines must name the pinned fingerprint.
gnupg=$(mktemp -d)
gpg --homedir "$gnupg" --quiet --dearmor \
	-o "$gnupg/release.gpg" "$recipe/keys/asterisk-release-key.asc"
gpgv --keyring "$gnupg/release.gpg" --status-fd 1 "$ast.asc" "$ast" \
	> "$gnupg/status" 2>/dev/null || {
	echo "fetch: the signature of $ast does not verify" >&2
	exit 1
}
grep -q "^\[GNUPG:\] VALIDSIG $ASTERISK_SIGNER " "$gnupg/status" || {
	echo "fetch: $ast is not signed by $ASTERISK_SIGNER" >&2
	exit 1
}
rm -rf "$gnupg"

pj=pjproject-$PJPROJECT_VERSION.tar.bz2
download "$PJPROJECT_URL" "$pj"
check_sha256 "$pj" "$PJPROJECT_SHA256"

srtp=libsrtp-$LIBSRTP_VERSION.tar.gz
download "$LIBSRTP_URL" "$srtp"
check_sha256 "$srtp" "$LIBSRTP_SHA256"

mkdir -p opus
download "$OPUS_CODEC_URL/codec_opus_open_source.c" opus/codec_opus_open_source.c
download "$OPUS_CODEC_URL/ex_opus.h" opus/ex_opus.h
check_sha256 opus/codec_opus_open_source.c "$OPUS_CODEC_C_SHA256"
check_sha256 opus/ex_opus.h "$OPUS_CODEC_H_SHA256"

echo "fetch: asterisk $ASTERISK_VERSION, pjproject $PJPROJECT_VERSION libsrtp $LIBSRTP_VERSION and the Opus codec verified"
