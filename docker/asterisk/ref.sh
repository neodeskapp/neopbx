#!/bin/bash
# Prints the image tag that belongs to the Asterisk recipe in this checkout:
# "<asterisk version>-<first 12 hex digits of the recipe hash>", for example
# 24.0.0-3f2a9c1d0b7e. The workflow pushes the image under this tag, so a job
# can pull exactly the image its checkout describes.
#
# The recipe is every file under docker/asterisk except test/ and the notes
# (*.md): what goes into the build. The hash covers each file's path and
# content, as the working tree has them, so local edits change the tag too.
#
# Usage: ref.sh           prints the tag
#        ref.sh --image   prints the full image name with the tag
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
repo=$(git -C "$here" rev-parse --show-toplevel)
rel=${here#"$repo"/}

. "$here/versions.env"

hash=$(
	cd "$repo"
	git ls-files -co --exclude-standard -- "$rel" |
		grep -v -e "^$rel/test/" -e '\.md$' |
		LC_ALL=C sort |
		while read -r f; do
			[ -f "$f" ] || continue
			printf '%s\0' "${f#"$rel"/}"
			sha256sum < "$f" | cut -d' ' -f1
		done | sha256sum | cut -c1-12
)
tag=$ASTERISK_VERSION-$hash

if [ "${1:-}" = "--image" ]; then
	echo "ghcr.io/neodeskapp/neopbx-asterisk:$tag"
else
	echo "$tag"
fi
