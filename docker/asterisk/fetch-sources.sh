#!/bin/bash
# Downloads the source packages in <list> ("<source package> <version>"
# lines) from the archive snapshot this system's packages came from
# (/etc/neopbx-apt-snapshot) into <dest>/<dist>/. apt checks every file
# against the snapshot's signed index. The script checks them again after
# the download and writes one line per file to <dest>/SOURCES.<dist>:
#
#   <dist>:<source package>=<version> <dist>/<file> <sha256> <url>
#
# Usage: fetch-sources.sh <ubuntu|debian> <list> <dest>
set -euo pipefail

dist=$1
list=$2
dest=$3

snapshot=$(cat /etc/neopbx-apt-snapshot)
. /etc/os-release
c=$VERSION_CODENAME

# Only the source indexes of the snapshot, in a private apt state.
apt=$(mktemp -d)
mkdir -p "$apt/lists/partial" "$apt/parts" "$apt/cache/archives/partial"
case $dist in
ubuntu)
	for suite in "$c" "$c-updates" "$c-security"; do
		echo "deb-src [check-valid-until=no] https://snapshot.ubuntu.com/ubuntu/$snapshot $suite main universe"
	done > "$apt/sources.list" ;;
debian)
	key=/usr/share/keyrings/debian-archive-keyring.pgp
	cat > "$apt/sources.list" <<-EOF
		deb-src [check-valid-until=no signed-by=$key] http://snapshot.debian.org/archive/debian/$snapshot $c main
		deb-src [check-valid-until=no signed-by=$key] http://snapshot.debian.org/archive/debian/$snapshot $c-updates main
		deb-src [check-valid-until=no signed-by=$key] http://snapshot.debian.org/archive/debian-security/$snapshot $c-security main
	EOF
	;;
*)
	echo "fetch-sources: unknown distribution $dist" >&2
	exit 1 ;;
esac
opts=(
	-o "Dir::Etc::SourceList=$apt/sources.list"
	-o "Dir::Etc::SourceParts=$apt/parts"
	-o "Dir::State::Lists=$apt/lists"
	-o "Dir::Cache=$apt/cache"
	-o APT::Sandbox::User=root
	-o Acquire::Retries=5
)
apt-get "${opts[@]}" update -qq

mkdir -p "$dest/$dist"
out=$dest/SOURCES.$dist
: > "$out"
# "<hash type> <hash> <file>" as the signed index gives them; apt prints the
# strongest hash it has (SHA512 for Ubuntu 22.04, SHA256 for Debian 13).
: > "$apt/index"
grep -v -e '^#' -e '^[[:space:]]*$' "$list" | LC_ALL=C sort -u |
	while read -r src ver; do
		if ! apt-get "${opts[@]}" source --print-uris -qq "$src=$ver" > "$apt/uris" 2>&1 ||
			! grep -q "^'" "$apt/uris"; then
			echo "fetch-sources: the $dist snapshot $snapshot has no source package $src $ver" >&2
			cat "$apt/uris" >&2
			exit 1
		fi
		grep "^'" "$apt/uris" | while read -r url file _ hash; do
			case $hash in
			SHA256:* | SHA512:*) ;;
			*)
				echo "fetch-sources: no SHA-256 or SHA-512 for $file in the $dist index" >&2
				exit 1 ;;
			esac
			echo "${hash%%:*} ${hash#*:} $dist/$file" >> "$apt/index"
			echo "$dist:$src=$ver $dist/$file - ${url//\'/}"
		done >> "$out"
		# snapshot.debian.org drops connections now and then, more often
		# than apt's own retries cover.
		for try in 1 2 3 4 5; do
			if (cd "$dest/$dist" && apt-get "${opts[@]}" source --download-only -qq "$src=$ver" > /dev/null); then
				break
			fi
			if [ "$try" = 5 ]; then
				echo "fetch-sources: could not download $src $ver from the $dist snapshot" >&2
				exit 1
			fi
			echo "fetch-sources: download of $src $ver failed (try $try of 5), trying again" >&2
			sleep $((try * 15))
		done
	done

# The files on disk must be the ones the signed index named.
for type in SHA256 SHA512; do
	grep -q "^$type " "$apt/index" || continue
	(cd "$dest" && awk -v t="$type" '$1 == t { print $2 "  " $3 }' "$apt/index" |
		"$(echo "$type" | tr 'A-Z' 'a-z')sum" -c --quiet -) || {
		echo "fetch-sources: a downloaded file does not match its $type in the $dist index" >&2
		exit 1
	}
done
# SOURCES gives the SHA-256 of every file.
while read -r id file _ url; do
	echo "$id $file $(sha256sum < "$dest/$file" | cut -d' ' -f1) $url"
done < "$out" > "$apt/sources"
mv "$apt/sources" "$out"
rm -rf "$apt"
echo "fetch-sources: $(grep -c . "$out") files of $(cut -d' ' -f1 "$out" | sort -u | wc -l) $dist source packages ($(du -sh "$dest/$dist" | cut -f1))"
