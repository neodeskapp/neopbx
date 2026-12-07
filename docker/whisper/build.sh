#!/bin/sh
# Builds the local speech engine's archive for one architecture:
# whisper-cli from the pinned whisper.cpp source, with its licence and a
# notice, as speech-whisper-<tag>-<arch>.tar.gz in <out folder>.
#
#   docker/whisper/build.sh <out folder> [amd64|arm64]
#
# It needs Docker with buildx. The archive is the same bytes for the same
# files: sorted entries, a fixed time and owner, no gzip name.
set -eu

out=${1:?usage: build.sh <out folder> [amd64|arm64]}
arch=${2:-$(uname -m | sed 's/x86_64/amd64/; s/aarch64/arm64/')}
here=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=/dev/null
. "$here/source.env"

name="speech-whisper-$WHISPER_TAG-$arch"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

docker buildx build --platform "linux/$arch" \
	--build-arg WHISPER_REPOSITORY="$WHISPER_REPOSITORY" \
	--build-arg WHISPER_COMMIT="$WHISPER_COMMIT" \
	--output "type=local,dest=$work/files" "$here" >&2

test "$(cat "$work/files/COMMIT")" = "$WHISPER_COMMIT"
cat > "$work/files/NOTICE.md" <<EOF
# NeoPBX local speech engine

whisper-cli from whisper.cpp $WHISPER_TAG (commit $WHISPER_COMMIT,
$WHISPER_REPOSITORY), built statically on Alpine Linux for $arch.

whisper.cpp is published under the MIT licence; LICENSE holds its text.
The binary links musl libc (MIT) and libstdc++ and libgcc (GPL-3.0 with
the GCC Runtime Library Exception, which allows this use).
EOF
mkdir -p "$out"
tar --sort=name --mtime='2026-01-01 00:00:00Z' --owner=0 --group=0 --numeric-owner \
	-C "$work/files" -cf - COMMIT LICENSE NOTICE.md whisper-cli | gzip -n -9 > "$out/$name.tar.gz"
echo "$out/$name.tar.gz"
