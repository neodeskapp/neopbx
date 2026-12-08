#!/bin/bash
#
# Checks the formats build.sh made against the qcow2 they were converted
# from (docs/vm-image.md):
#
#   appliance/test/formats.sh OUT
#
# OUT is build.sh's --out folder. SHA256SUMS names every file and matches;
# the OVA holds descriptor, manifest and disk in that order, the manifest's
# SHA-256 match, and the descriptor names the disk's size; the OVA's VMDK,
# the VHDX and the unpacked raw image hold the same disk as the qcow2
# (qemu-img compare). It needs qemu-img, xz and tar.

set -Eeuo pipefail

out=$(cd "${1:?usage: formats.sh OUT}" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/neopbx-vm-image-formats.XXXXXX")
trap 'rm -rf "$work"' EXIT

pass() { printf 'ok   %s\n' "$*"; }
fail() {
	printf 'FAIL %s\n' "$*" >&2
	exit 1
}

cd "$out"
qcow2=$(find . -maxdepth 1 -name 'neopbx-*-amd64.qcow2' | head -n 1)
[ -n "$qcow2" ] || fail "$out has no qcow2"
name=$(basename "$qcow2" .qcow2)

[ -f SHA256SUMS ] || fail "no SHA256SUMS"
sha256sum -c --quiet SHA256SUMS || fail "SHA256SUMS does not match"
for f in "$name".*; do
	case "$f" in *.log) continue ;; esac
	grep -q "  $f\$" SHA256SUMS || fail "SHA256SUMS does not name $f"
done
pass "SHA256SUMS names every image and matches"

same() { # FORMAT FILE: the disk in FILE is the qcow2's
	qemu-img compare -q -f qcow2 -F "$1" "$qcow2" "$2" || fail "$2 does not hold the same disk as $qcow2"
}

if [ -f "$name.ova" ]; then
	order=$(tar -tf "$name.ova" | tr '\n' ' ')
	[ "$order" = "$name.ovf $name.mf $name-disk1.vmdk " ] || fail "the OVA lists $order"
	tar -xf "$name.ova" -C "$work"
	(cd "$work" && while read -r line; do
		f=$(sed -n 's/^SHA256(\(.*\))= .*/\1/p' <<<"$line")
		want=${line##* }
		[ "$(sha256sum "$f" | cut -d' ' -f1)" = "$want" ] || exit 1
	done <"$name.mf") || fail "the OVA's manifest does not match its files"
	capacity=$(qemu-img info "$qcow2" | sed -n 's/^virtual size: .*(\([0-9]*\) bytes).*/\1/p')
	grep -q "ovf:capacity=\"$capacity\"" "$work/$name.ovf" || fail "the descriptor does not name the disk's size $capacity"
	grep -q "ovf:size=\"$(stat -c %s "$work/$name-disk1.vmdk")\"" "$work/$name.ovf" || fail "the descriptor does not name the VMDK's size"
	same vmdk "$work/$name-disk1.vmdk"
	rm -f "$work/$name-disk1.vmdk"
	pass "the OVA: descriptor, manifest and disk in order, manifest and sizes match, the same disk"
fi
if [ -f "$name.vhdx" ]; then
	same vhdx "$name.vhdx"
	pass "the VHDX holds the same disk"
fi
if [ -f "$name.raw.xz" ]; then
	# cp writes the zeros as holes: unpacked, the disk is 32 GB
	# shellcheck disable=SC2216 # cp reads the pipe through /dev/stdin
	xz -d -c "$name.raw.xz" | cp --sparse=always /dev/stdin "$work/disk.raw"
	same raw "$work/disk.raw"
	rm -f "$work/disk.raw"
	pass "the raw image holds the same disk"
fi
