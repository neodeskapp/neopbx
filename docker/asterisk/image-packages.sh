#!/bin/bash
# Installs the image's own Debian packages (ca-certificates) on the Debian
# base image, from the Debian archive snapshot the base image was made from,
# so the same recipe gets the same package versions. Then records every
# installed package with its source package in
# /usr/share/doc/neopbx-asterisk/debian-packages.txt and stops when a source
# package (or one named in a Built-Using field) is missing from
# debian-sources.txt: the source bundle holds exactly the sources listed
# there.
#
# Usage: image-packages.sh <recipe dir>
set -euo pipefail

recipe=$1
export DEBIAN_FRONTEND=noninteractive

# The base image names its snapshot in a comment of its apt sources:
#   # http://snapshot.debian.org/archive/debian/20261123T000000Z
sources=/etc/apt/sources.list.d/debian.sources
snapshot=$(sed -n 's|^# http://snapshot\.debian\.org/archive/debian/\([0-9TZ]*\)$|\1|p' "$sources" | head -n1)
if [ -z "$snapshot" ]; then
	echo "image-packages: $sources names no snapshot.debian.org timestamp" >&2
	exit 1
fi
. /etc/os-release

cp "$sources" /tmp/debian.sources
cat > "$sources" <<EOF
Types: deb
URIs: http://snapshot.debian.org/archive/debian/$snapshot
Suites: $VERSION_CODENAME $VERSION_CODENAME-updates
Components: main
Signed-By: /usr/share/keyrings/debian-archive-keyring.pgp
Check-Valid-Until: no

Types: deb
URIs: http://snapshot.debian.org/archive/debian-security/$snapshot
Suites: $VERSION_CODENAME-security
Components: main
Signed-By: /usr/share/keyrings/debian-archive-keyring.pgp
Check-Valid-Until: no
EOF
apt-get -o Acquire::Retries=5 update -qq
apt-get -o Acquire::Retries=5 install -y -qq --no-install-recommends ca-certificates > /dev/null
rm -rf /var/lib/apt/lists/*
# Containers built on this image get the base image's own sources back.
mv /tmp/debian.sources "$sources"
echo "$snapshot" > /etc/neopbx-apt-snapshot

# <package> <version> <source>=<version>[,<built-using source>=<version>...]
doc=/usr/share/doc/neopbx-asterisk
mkdir -p "$doc"
dpkg-query -W -f '${binary:Package} ${Version} ${source:Package}=${source:Version}|${Built-Using}, ${Static-Built-Using}\n' |
	sed -e 's/ (= /=/g' -e 's/)//g' -e 's/|, *$//' -e 's/|, */,/' -e 's/|/,/' -e 's/, */,/g' -e 's/,$//' |
	LC_ALL=C sort > "$doc/debian-packages.txt"

missing=$(
	cut -d' ' -f3 "$doc/debian-packages.txt" | tr ',' '\n' | LC_ALL=C sort -u |
		while IFS='=' read -r src ver; do
			if ! grep -qxF "$src $ver" "$recipe/debian-sources.txt"; then
				echo "$src $ver"
			fi
		done
)
if [ -n "$missing" ]; then
	echo "image-packages: these sources are missing from debian-sources.txt:" >&2
	echo "$missing" >&2
	exit 1
fi
echo "image-packages: $(wc -l < "$doc/debian-packages.txt") packages from snapshot $snapshot, every source in debian-sources.txt"
