#!/bin/bash
#
# Checks the appliance's root tasks without a VM (docs/vm-image.md):
# what they refuse of what people type on the VM's screen, the network
# file they write, and the setup code's form. The tasks run against a
# scratch folder (NEOPBX_APPLIANCE_ROOT) with stubs of the programs they
# call.
#
#   appliance/test/unit.sh

set -Eeuo pipefail

here=$(cd "$(dirname "$0")" && pwd)
agent=$here/../rootfs/usr/lib/neopbx-appliance/neopbx-appliance
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

pass() { printf 'ok   %s\n' "$*"; }
fail() {
	printf 'FAIL %s\n' "$*" >&2
	failures=$((failures + 1))
}

# The programs the tasks call, as stubs that log their arguments
mkdir -p "$work/bin" "$work/root/usr/share/zoneinfo/Europe" "$work/root/usr/local/bin"
: >"$work/root/usr/share/zoneinfo/Europe/Berlin"
for p in networkctl timedatectl systemctl agetty chown; do
	printf '#!/bin/sh\necho "%s $*" >>"%s/calls"\n' "$p" "$work" >"$work/bin/$p"
	chmod +x "$work/bin/$p"
done
# No server answers: the setup counts as not done
printf '#!/bin/sh\nexit 7\n' >"$work/bin/curl"
chmod +x "$work/bin/curl"

run() {
	PATH=$work/bin:$PATH NEOPBX_APPLIANCE_ROOT=$work/root bash "$agent" "$@"
}

net=$work/root/etc/systemd/network/10-neopbx.network

# refused DESCRIPTION ARGS...: the task fails and writes no network file
refused() {
	local what=$1
	shift
	rm -f "$net"
	if run "$@" >/dev/null 2>&1; then
		fail "accepted $what: $*"
	elif [ -f "$net" ]; then
		fail "wrote the network file for $what"
	else
		pass "refuses $what"
	fi
}

refused "an address without a prefix" network static 192.168.1.20 192.168.1.1 192.168.1.1
refused "a prefix of 33" network static 192.168.1.20/33 192.168.1.1 192.168.1.1
refused "a prefix of 0" network static 192.168.1.20/0 192.168.1.1 192.168.1.1
refused "a part above 255" network static 192.168.1.256/24 192.168.1.1 192.168.1.1
refused "a host name as gateway" network static 192.168.1.20/24 router.local 192.168.1.1
refused "an empty DNS list" network static 192.168.1.20/24 192.168.1.1 ""
refused "a DNS server that is no address" network static 192.168.1.20/24 192.168.1.1 "192.168.1.1,dns.example"
refused "a line break in an address" network static $'192.168.1.20/24\nDNS=1.1.1.1' 192.168.1.1 192.168.1.1
refused "a time zone outside the zone files" timezone set Mars/Olympus
refused "a time zone with a path" timezone set ../../etc/passwd
refused "a user name with a space" new-password "own er"
refused "an empty user name" new-password ""

if run network static 192.168.1.20/24 192.168.1.1 "192.168.1.1, 9.9.9.9" >/dev/null 2>&1 && grep -q '^DNS=9.9.9.9$' "$net"; then
	pass "spaces in the DNS list do not count"
else
	fail "a DNS list with a space after the comma"
fi

if run network static 192.168.1.20/24 192.168.1.1 192.168.1.1,2001:db8::53 && [ -f "$net" ]; then
	want=$(printf '%s\n' "[Network]" "Address=192.168.1.20/24" "Gateway=192.168.1.1" "DNS=192.168.1.1" "DNS=2001:db8::53")
	got=$(sed -n '/^\[Network\]/,/^DNS=2001/p' "$net")
	if [ "$got" = "$want" ] && grep -q '^Type=ether$' "$net" && ! grep -q '^DHCP=' "$net"; then
		pass "a fixed address writes Address, Gateway and one DNS line each, for every Ethernet port"
	else
		fail "the network file for a fixed address: $(cat "$net")"
	fi
	if [ "$(run network show)" = "$(printf '%s\n' "mode static" "address 192.168.1.20/24" "gateway 192.168.1.1" "dns 192.168.1.1" "dns 2001:db8::53")" ]; then
		pass "network show reads the fixed address back"
	else
		fail "network show: $(run network show)"
	fi
else
	fail "a fixed address was refused"
fi
if run network dhcp && grep -q '^DHCP=yes$' "$net" && ! grep -q '^Address=' "$net" && [ "$(run network show)" = "mode dhcp" ]; then
	pass "DHCP replaces the fixed address"
else
	fail "the network file for DHCP: $(cat "$net")"
fi
if [ "$(stat -c %a "$net")" = 644 ]; then
	pass "the network file has mode 0644"
else
	fail "the network file has mode $(stat -c %a "$net")"
fi

if run timezone set Europe/Berlin && grep -q '^timedatectl set-timezone Europe/Berlin$' "$work/calls"; then
	pass "a known time zone is set"
else
	fail "the time zone was not set"
fi

# The setup code: made once at boot, two groups of four from the alphabet,
# not shown on the prompts before the server says the setup is open
codes=$work/root/etc/neopbx/setup-code
run boot
code=$(cat "$codes")
if [[ $code =~ ^[ACDEFGHJKMNPQRTUVWXY34679]{4}-[ACDEFGHJKMNPQRTUVWXY34679]{4}$ ]]; then
	pass "the setup code has two groups of four characters that cannot be mixed up"
else
	fail "the setup code is $code"
fi
run boot
if [ "$(cat "$codes")" = "$code" ]; then
	pass "a second start keeps the code"
else
	fail "a second start made a new code"
fi
if grep -q "$code" "$work/root/etc/issue.d/neopbx.issue"; then
	fail "the prompts show the code before the server says the setup is open"
else
	pass "the prompts do not show the code before the server answers"
fi
seen=""
for _ in $(seq 1 40); do
	rm -f "$codes"
	run boot
	seen+=$(tr -d '-' <"$codes")
done
if [ "$(fold -w1 <<<"$seen" | sort -u | tr -d '\n')" = "34679ACDEFGHJKMNPQRTUVWXY" ]; then
	pass "320 characters of new codes use every character of the alphabet and no other"
else
	fail "the codes use $(fold -w1 <<<"$seen" | sort -u | tr -d '\n')"
fi

# An update's step left behind by a run that lost its power goes at boot
mkdir -p "$work/root/var/lib/neopbx/updates"
echo '{"step":"install"}' >"$work/root/var/lib/neopbx/updates/progress.json"
run boot
if [ -e "$work/root/var/lib/neopbx/updates/progress.json" ]; then
	fail "the step of an update that ended with the power stays after a start"
else
	pass "the step of an update that ended with the power goes at the next start"
fi

if [ "$failures" -gt 0 ]; then
	echo "$failures failed"
	exit 1
fi
echo "all passed"
