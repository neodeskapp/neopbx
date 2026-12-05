#!/bin/bash
# Writes the test configuration into <dir>: the files in test/etc and a
# modules.conf that loads exactly the modules of modules.txt.
#
# Usage: make-config.sh <dir>
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
dir=$1

mkdir -p "$dir"
cp "$here"/etc/*.conf "$dir/"
openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj /CN=localhost \
	-addext subjectAltName=DNS:localhost -keyout "$dir/tls.key" -out "$dir/tls.crt" >/dev/null 2>&1
{
	echo "[modules]"
	echo "autoload = no"
	grep -v -e '^#' -e '^[[:space:]]*$' "$here/../modules.txt" | sed 's/.*/load => &.so/'
} > "$dir/modules.conf"
# The image runs Asterisk as an unprivileged user that must read these.
chmod 0755 "$dir"
chmod 0644 "$dir"/*.conf "$dir/tls.key" "$dir/tls.crt"
