#!/bin/bash
# Makes the Asterisk image of this checkout's recipe available locally and
# prints its name. It uses the local copy when there is one, pulls it from
# GHCR otherwise, and builds it here when the registry does not have it yet
# (a recipe change that is not on main, or a private package without a
# login). The image is also tagged neopbx-asterisk:dev.
#
# Usage: get.sh [--build]
#   --build   skip the registry and build here
#
# Only the image name goes to stdout:
#   image=$(docker/asterisk/get.sh)
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
. "$here/versions.env"
ref=$("$here/ref.sh")
image=$("$here/ref.sh" --image)

say() {
	echo "get.sh: $*" >&2
}

build() {
	say "building $image (a cold build takes about 10 minutes)"
	docker build "$here" --target image \
		--build-arg RECIPE_REF="$ref" \
		--build-arg ASTERISK_VERSION="$ASTERISK_VERSION" \
		--tag "$image" >&2
}

if [ "${1:-}" = "--build" ]; then
	build
elif docker image inspect "$image" > /dev/null 2>&1; then
	say "using the local $image"
elif docker pull --quiet "$image" > /dev/null 2>&1; then
	say "pulled $image"
else
	say "the registry has no $image"
	build
fi

docker tag "$image" neopbx-asterisk:dev
echo "$image"
