#!/bin/bash
#
# One proof of the VM image on this runner: proof/vm.sh HOW FROM TO
set -Eeuo pipefail
how=${1:?} from=${2:?} to=${3:?}
repo=$(cd "$(dirname "$0")/.." && pwd)
dir=$RUNNER_TEMP/vm
mkdir -p "$dir"
sudo apt-get update -q >/dev/null
sudo apt-get install -y -q --no-install-recommends qemu-system-x86 qemu-utils dnsmasq-base tesseract-ocr imagemagick >/dev/null &
get() { # VERSION NAME OUT, checked against the release's sums
	curl -fsSL --retry 3 -o "$3" "https://github.com/neo-stk/neopbx/releases/download/v$1/$2"
	want=$(curl -fsSL --retry 3 "https://github.com/neo-stk/neopbx/releases/download/v$1/SHA256SUMS" | awk -v n="$2" '$2 == n || $2 == "*" n {print $1}')
	[ -n "$want" ] && [ "$(sha256sum "$3" | cut -d' ' -f1)" = "$want" ] || { echo "::error::$2 does not match SHA256SUMS"; exit 1; }
}
get "$from" "neopbx-$from-amd64.qcow2" "$dir/image.qcow2"
[ "$how" = console ] || get "$to" "neopbx-appliance-$to-linux-amd64.tar" "$dir/bundle.tar"
wait %1
sudo chmod 0666 /dev/kvm
qemu-img create -q -f qcow2 -F qcow2 -b "$dir/image.qcow2" "$dir/disk.qcow2"
sudo ip tuntap add dev neopbxtap0 mode tap user "$(id -un)"
sudo ip addr add 192.168.100.1/24 dev neopbxtap0
sudo ip link set neopbxtap0 up
sudo dnsmasq --interface=neopbxtap0 --bind-interfaces --except-interface=lo --port=0 \
	--dhcp-range=192.168.100.10,192.168.100.10,12h --dhcp-option=3 --dhcp-option=6 --pid-file="$dir/dnsmasq.pid"
export PROOF_NODE=$RUNNER_TEMP/proof-node
mkdir -p "$PROOF_NODE"
npm install --silent --no-audit --no-fund --prefix "$PROOF_NODE" playwright-core@1.64.1
"$RUNNER_TEMP/proof" -repo "$repo" -shots "$repo/shots" -kind vm -how "$how" -from "$from" -to "$to" -disk "$dir/disk.qcow2"
