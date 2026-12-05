#!/bin/bash
# Build the native-architecture tarball twice without the layer cache.
# Usage: docker/asterisk/test/repro.sh
set -euo pipefail

recipe=$(cd "$(dirname "$0")/.." && pwd)
ref=$("$recipe/ref.sh")
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

for build in first second; do
	echo "repro: $build clean build of $ref"
	time docker buildx build --no-cache --progress=plain --target tarball \
		--build-arg RECIPE_REF="$ref" --output "type=local,dest=$scratch/$build" "$recipe"
done

first=("$scratch/first/"*.tar.gz)
second=("$scratch/second/"*.tar.gz)
if cmp -s "${first[@]}" "${second[@]}"; then
	echo "repro: identical tarballs ($(sha256sum "${first[@]}" | cut -d' ' -f1))"
	exit 0
fi

echo 'repro: tarballs differ'
sha256sum "${first[@]}" "${second[@]}"
for build in first second; do
	mkdir "$scratch/$build/tree"
	tar -xzf "$scratch/$build/"*.tar.gz -C "$scratch/$build/tree"
	tar --full-time --numeric-owner -tvzf "$scratch/$build/"*.tar.gz > "$scratch/$build/entries"
done
diff -qr --no-dereference "$scratch/first/tree" "$scratch/second/tree" || true
diff -u "$scratch/first/entries" "$scratch/second/entries" || true
exit 1
