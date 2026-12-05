#!/bin/bash
# Packs /stage$PREFIX into /out/neopbx-asterisk-<version>-linux-<arch>.tar.gz.
# The archive is the same for the same tree: sorted names, fixed times and
# owners, no gzip timestamp.
#
# Usage: pack.sh <recipe dir> <recipe ref>
set -euo pipefail

recipe=$1
ref=${2:-unknown}
. "$recipe/versions.env"

root=/stage$PREFIX
arch=$(dpkg --print-architecture)

cat > "$root/share/neopbx/buildinfo.txt" <<EOF
asterisk_version=$ASTERISK_VERSION
asterisk_sha256=$ASTERISK_SHA256
pjproject_version=$PJPROJECT_VERSION
pjproject_sha256=$PJPROJECT_SHA256
libsrtp_version=$LIBSRTP_VERSION
libsrtp_sha256=$LIBSRTP_SHA256
tiff_version=$TIFF_VERSION
tiff_dsc_sha256=$TIFF_DSC_SHA256
opus_codec_commit=$OPUS_CODEC_COMMIT
recipe_ref=$ref
arch=$arch
build_system=$(. /etc/os-release && echo "$ID $VERSION_ID")
glibc=$(ldd --version | head -n1 | awk '{ print $NF }')
apt_snapshot=$(cat /etc/neopbx-apt-snapshot)
prefix=$PREFIX
EOF

mkdir -p /out
out=/out/neopbx-asterisk-$ASTERISK_VERSION-linux-$arch.tar.gz
tar --sort=name --mtime="@$SOURCE_DATE_EPOCH" \
	--owner=0 --group=0 --numeric-owner \
	--pax-option=exthdr.name=%d/PaxHeaders/%f,delete=atime,delete=ctime \
	-C /stage -c "${PREFIX#/}" | gzip -n -9 > "$out"
(cd /out && sha256sum "$(basename "$out")" > "$(basename "$out").sha256")
echo "pack: $out ($(du -h "$out" | cut -f1))"
