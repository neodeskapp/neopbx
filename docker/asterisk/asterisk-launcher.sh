#!/bin/bash
# Keep the bundled OpenSSL's config and provider search path inside the tree.
# Resolve symlinks so this also works via /usr/local/bin and after relocation.
set -eu

launcher=$(readlink -f -- "$0")
bindir=${launcher%/*}
prefix=${bindir%/*}

export OPENSSL_CONF=$prefix/share/neopbx/openssl.cnf
export OPENSSL_MODULES=$prefix/lib/ossl-modules
# NeoPBX writes logger.conf with times in UTC and a trailing Z, which is
# only true when Asterisk runs in UTC. The same for every start: the
# container, systemd and the console (#19).
export TZ=UTC

# Asterisk uses argv[0] to recognise rasterisk and to restart itself.
exec -a "$0" "$bindir/asterisk.bin" "$@"
