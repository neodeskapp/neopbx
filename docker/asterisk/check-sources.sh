#!/bin/bash
# Proves that a tree and a source bundle belong together:
#
# - every ELF file of the tree is listed in its share/neopbx/sources.txt
#   with its SHA-256, and every line there names a file of the tree
# - the sources and licence of each line agree with the first rule of the
#   bundle's recipe/manifest.txt that matches the file
# - every source a line names has files in the bundle's SOURCES, and every
#   file in SOURCES is in the bundle with its SHA-256
# - every Debian-format source package (ubuntu:..., debian:...) has one .dsc
#   and every file the .dsc names, with the SHA-256 the .dsc gives
# - every line of recipe/debian-sources.txt is a source package in the bundle
#
# The build runs it before it packs the bundle; test/source-check.sh runs it
# on a published tarball and bundle.
#
# Usage: check-sources.sh <tree: the unpacked prefix> <bundle dir>
set -euo pipefail

tree=$1
bundle=$2
list=$tree/share/neopbx/sources.txt

bad=0
fail() {
	echo "check-sources: $*" >&2
	bad=1
}

for f in "$list" "$bundle/SOURCES" "$bundle/recipe/manifest.txt" "$bundle/recipe/debian-sources.txt"; do
	if [ ! -f "$f" ]; then
		echo "check-sources: $f is missing" >&2
		exit 1
	fi
done

# The bundle's files against SOURCES.
declare -A files=() sums=()
while read -r id file sum _; do
	files[$id]+="$file "
	sums[$file]=$sum
done < "$bundle/SOURCES"
if ! (cd "$bundle" && awk '{ print $3 "  " $2 }' SOURCES | sha256sum -c --quiet - 2>&1); then
	fail "files of the bundle are missing or do not match their SHA-256 in SOURCES"
fi

# Each Debian-format source package against its .dsc.
for id in "${!files[@]}"; do
	case $id in
	ubuntu:* | debian:*) ;;
	*) continue ;;
	esac
	dist=${id%%:*}
	read -ra fl <<< "${files[$id]}"
	dscs=()
	for f in "${fl[@]}"; do
		case $f in *.dsc) dscs+=("$f") ;; esac
	done
	if [ "${#dscs[@]}" != 1 ]; then
		fail "$id has ${#dscs[@]} .dsc files in the bundle"
		continue
	fi
	[ -f "$bundle/${dscs[0]}" ] || continue
	# The Checksums-Sha256 field: " <sha256> <size> <file>" lines.
	while read -r sum _ name; do
		want=$dist/$name
		if [[ " ${files[$id]}" != *" $want "* ]] || [ ! -f "$bundle/$want" ]; then
			fail "$id: $name, named in ${dscs[0]}, is not in the bundle"
		elif [ "${sums[$want]}" != "$sum" ]; then
			fail "$id: $name does not have the SHA-256 ${dscs[0]} gives"
		fi
	done < <(awk '/^Checksums-Sha256:/ { on = 1; next } on && /^ / { print; next } { on = 0 }' "$bundle/${dscs[0]}")
done

# The tree's ELF files against sources.txt.
declare -A listed=()
while read -r path sum ids _; do
	listed[$path]="$sum $ids"
done < "$list"
elf=0
while read -r f; do
	[ "$(od -An -tx1 -N4 "$f" | tr -d ' ')" = 7f454c46 ] || continue
	elf=$((elf + 1))
	rel=${f#"$tree"/}
	if [ -z "${listed[$rel]:-}" ]; then
		fail "$rel is not in share/neopbx/sources.txt"
	elif [ "${listed[$rel]%% *}" != "$(sha256sum "$f" | cut -d' ' -f1)" ]; then
		fail "$rel differs from the SHA-256 in share/neopbx/sources.txt"
	fi
	listed[$rel]+=" seen"
done < <(find "$tree" -type f)

# Each line against the manifest and the bundle.
mapfile -t rules < <(grep -v -e '^#' -e '^[[:space:]]*$' "$bundle/recipe/manifest.txt")
while read -r path _ ids licence; do
	if [[ ${listed[$path]} != *" seen" ]]; then
		fail "share/neopbx/sources.txt lists $path, which is not an ELF file of the tree"
	fi
	rule=
	for r in "${rules[@]}"; do
		read -r glob _ <<< "$r"
		# shellcheck disable=SC2053 # the rule is a pattern
		if [[ $path == $glob ]]; then
			rule=$r
			break
		fi
	done
	if [ -z "$rule" ]; then
		fail "$path matches no rule of the bundle's manifest.txt"
		continue
	fi
	read -r _ rule_ids rule_licence <<< "$rule"
	if [ "$licence" != "$rule_licence" ]; then
		fail "$path: licence '$licence', the manifest says '$rule_licence'"
	fi
	IFS=, read -ra idlist <<< "$ids"
	names=()
	for id in "${idlist[@]}"; do
		if [ -z "${files[$id]:-}" ]; then
			fail "$path: the source $id is not in the bundle"
		fi
		names+=("${id%%=*}")
	done
	# The manifest's sources come first, in order; Built-Using sources may
	# follow the Ubuntu package they belong to.
	IFS=, read -ra rule_list <<< "$rule_ids"
	for i in "${!rule_list[@]}"; do
		if [ "${names[$i]:-}" != "${rule_list[$i]}" ]; then
			fail "$path: sources $ids, the manifest says $rule_ids"
			break
		fi
	done
done < "$list"

# The image's Debian packages.
while read -r src ver; do
	if [ -z "${files["debian:$src=$ver"]:-}" ]; then
		fail "debian-sources.txt names $src $ver, which is not in the bundle"
	fi
done < <(grep -v -e '^#' -e '^[[:space:]]*$' "$bundle/recipe/debian-sources.txt")

if [ "$elf" = 0 ]; then
	fail "the tree has no ELF files"
fi
[ "$bad" = 0 ] || exit 1
echo "check-sources: $elf ELF files map to sources in the bundle; $(grep -c . "$bundle/SOURCES") bundle files match"
