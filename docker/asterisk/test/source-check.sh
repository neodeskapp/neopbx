#!/bin/bash
# Proves that a tarball and a source bundle belong together, and with
# --image that the image does too:
#
# - check-sources.sh on the unpacked tarball and bundle: every ELF file of
#   the tarball maps to sources in the bundle, whose files all match their
#   SHA-256 (see that script for the details)
# - the bundle's recipe hashes to the ref in the bundle's name and in the
#   tarball's buildinfo.txt
# - buildinfo.txt names the bundle by its SHA-256 and by the registry
#   reference it is published under, and names the commit
# - --image: the image's labels name the same ref, commit and source, its
#   /opt/neopbx/asterisk is the tarball's tree, and every ELF file outside it
#   belongs to a Debian package whose source package is in the bundle
#
# Usage: source-check.sh [options] <tarball> <bundle.tar>
#   --image <image>       check this image as well
#   --source-ref <ref>    the reference the bundle is published under
#                         (default: ref.sh --image of the bundle's recipe,
#                         with "-source")
#   --commit <sha>        the commit buildinfo.txt must name
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
image=
want_source_ref=
want_commit=
while [ $# -gt 2 ]; do
	case $1 in
	--image) image=$2 ;;
	--source-ref) want_source_ref=$2 ;;
	--commit) want_commit=$2 ;;
	*)
		echo "source-check: unknown option $1" >&2
		exit 2 ;;
	esac
	shift 2
done
if [ $# != 2 ]; then
	echo "usage: source-check.sh [--image <image>] [--source-ref <ref>] [--commit <sha>] <tarball> <bundle.tar>" >&2
	exit 2
fi
tarball=$(realpath "$1")
bundle=$(realpath "$2")

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

bad=0
fail() {
	echo "source-check: $*" >&2
	bad=1
}

mkdir "$tmp/tarball" "$tmp/bundle"
tar -xzf "$tarball" -C "$tmp/tarball"
tar -xf "$bundle" -C "$tmp/bundle"
info=$(find "$tmp/tarball" -path '*/share/neopbx/buildinfo.txt' | head -n1)
if [ -z "$info" ]; then
	echo "source-check: the tarball has no share/neopbx/buildinfo.txt" >&2
	exit 1
fi
tree=${info%/share/neopbx/buildinfo.txt}
tops=("$tmp/bundle"/*)
if [ "${#tops[@]}" != 1 ] || [ ! -d "${tops[0]}" ]; then
	echo "source-check: the bundle must hold exactly one folder" >&2
	exit 1
fi
dir=${tops[0]}

get() {
	sed -n "s/^$1=//p" "$info"
}

"$here/../check-sources.sh" "$tree" "$dir" || bad=1

# The recipe in the bundle, the bundle's name and the tarball's ref.
ref=$("$here/../ref.sh" --dir "$dir/recipe")
name=neopbx-asterisk-$ref-source
[ "$(basename "$dir")" = "$name" ] || fail "the bundle's recipe hashes to $ref, but its folder is $(basename "$dir")"
[ "$(basename "$bundle")" = "$name.tar" ] || fail "the bundle's recipe hashes to $ref, but the file is $(basename "$bundle")"
[ "$(get recipe_ref)" = "$ref" ] || fail "buildinfo.txt names recipe $(get recipe_ref), the bundle holds recipe $ref"

# Where the tarball says its source is.
source_ref=${want_source_ref:-$("$here/../ref.sh" --dir "$dir/recipe" --image)-source}
digest=sha256:$(sha256sum < "$bundle" | cut -d' ' -f1)
[ "$(get source_ref)" = "$source_ref" ] || fail "buildinfo.txt names the source $(get source_ref), it is published as $source_ref"
[ "$(get source_digest)" = "$digest" ] || fail "buildinfo.txt names the source digest $(get source_digest), the bundle is $digest"
[ "$(get source_file)" = "$name.tar" ] || fail "buildinfo.txt names the source file $(get source_file), the bundle is $name.tar"
commit=$(get recipe_commit)
if [ -n "$want_commit" ]; then
	[ "$commit" = "$want_commit" ] || fail "buildinfo.txt names commit $commit, not $want_commit"
fi
for f in SOURCE.txt sources.txt; do
	[ -s "$tree/share/neopbx/$f" ] || fail "the tarball has no share/neopbx/$f"
done
grep -qF "$source_ref" "$tree/share/neopbx/SOURCE.txt" || fail "SOURCE.txt does not name $source_ref"
grep -qF "${digest#sha256:}" "$tree/share/neopbx/SOURCE.txt" || fail "SOURCE.txt does not name the bundle's SHA-256"

if [ -n "$image" ]; then
	labels=$(docker image inspect --format '{{json .Config.Labels}}' "$image")
	label() {
		jq -r --arg k "$1" '.[$k] // ""' <<< "$labels"
	}
	[ "$(label io.neopbx.recipe-ref)" = "$ref" ] || fail "the image label io.neopbx.recipe-ref is '$(label io.neopbx.recipe-ref)', not $ref"
	[ "$(label org.opencontainers.image.revision)" = "$commit" ] || fail "the image label org.opencontainers.image.revision is '$(label org.opencontainers.image.revision)', not $commit"
	[ "$(label io.neopbx.source)" = "$source_ref" ] || fail "the image label io.neopbx.source is '$(label io.neopbx.source)', not $source_ref"
	[ "$(label io.neopbx.source-digest)" = "$digest" ] || fail "the image label io.neopbx.source-digest is '$(label io.neopbx.source-digest)', not $digest"

	# The image's tree is the tarball's, and the image's ELF files outside
	# it with the Debian package and the sources each comes from.
	prefix=$(get prefix)
	name=${ASTERISK_TEST_CONTAINER_PREFIX:-neopbx-asterisk-build-}source-check-$$
	docker run --rm --name "$name" --user 0 --entrypoint bash \
		-v "$info:/mnt/buildinfo.txt:ro" "$image" -euo pipefail -c '
		cmp -s /mnt/buildinfo.txt "$0/share/neopbx/buildinfo.txt" || { echo "buildinfo-differs - -"; exit 0; }
		(cd "$0" && awk "{ print \$2 \"  \" \$1 }" share/neopbx/sources.txt | sha256sum -c --quiet -) > /dev/null 2>&1 ||
			echo "tree-differs - -"
		declare -A owner=() sources=()
		for l in /var/lib/dpkg/info/*.list; do
			p=$(basename "$l" .list)
			p=${p%%:*}
			while read -r f; do
				owner[$f]=$p
				case $f in /lib/* | /lib64/* | /bin/* | /sbin/*) owner[/usr$f]=$p ;; esac
			done < "$l"
		done
		while read -r p s; do
			sources[$p]=$s
		done < <(dpkg-query -W -f "\${Package} \${source:Package}=\${source:Version}|\${Built-Using}, \${Static-Built-Using}\n" |
			sed -e "s/ (= /=/g" -e "s/)//g" -e "s/|, *\$//" -e "s/|, */,/" -e "s/|/,/" -e "s/, */,/g" -e "s/,\$//")
		find / -xdev -type f ! -path "$0/*" ! -path "/proc/*" ! -path "/sys/*" |
			while read -r f; do
				[ "$(od -An -tx1 -N4 "$f" 2> /dev/null | tr -d " ")" = 7f454c46 ] || continue
				p=${owner[$f]:--}
				echo "$f $p ${sources[$p]:--}"
			done' "$prefix" > "$tmp/image-elf"
	declare -A have=()
	while read -r id _; do
		have[$id]=1
	done < "$dir/SOURCES"
	n=0
	while read -r f p s; do
		case $f in
		buildinfo-differs) fail "the image's buildinfo.txt differs from the tarball's"; continue ;;
		tree-differs) fail "the image's $prefix differs from the tarball's sources.txt"; continue ;;
		esac
		n=$((n + 1))
		if [ "$p" = - ]; then
			fail "the image's $f belongs to no Debian package"
			continue
		fi
		IFS=, read -ra list <<< "$s"
		for src in "${list[@]}"; do
			[ -n "${have["debian:$src"]:-}" ] || fail "the image's $f is from $p, whose source $src is not in the bundle"
		done
	done < "$tmp/image-elf"
	[ "$n" -gt 0 ] || fail "found no ELF files in the image's Debian base"
	echo "source-check: $n ELF files of the image's Debian base map to Debian sources in the bundle"
fi

[ "$bad" = 0 ] || exit 1
echo "source-check: $(basename "$tarball") and $(basename "$bundle") match (recipe $ref, commit $commit, source $source_ref@$digest)"
