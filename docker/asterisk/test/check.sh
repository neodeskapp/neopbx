#!/bin/bash
# Checks the copyright banner and version of a running Asterisk from inside
# its container. Checks that every listed module runs, ARI answers its user
# and refuses a wrong password, and the PJSIP transports are bound.
#
# Usage: check.sh [--start | startup-log]
#   --start       start Asterisk before checking the running instance
#   startup-log   captured startup output (default /tmp/asterisk.out)
#
# Needs only bash and coreutils, so it runs in the plain distribution images
# and in the slim runtime image alike. The configuration is the one in
# docker/asterisk/test/etc with a modules.conf from the module list.
set -uo pipefail

prefix=/opt/neopbx/asterisk
ast=$prefix/sbin/asterisk
list=$prefix/share/neopbx/modules.txt
log=/var/log/asterisk/messages.log
ari_user=neopbx
ari_password=neopbx-test-only
failed=0

fail() {
	echo "FAIL: $*"
	failed=$((failed + 1))
}

rx() {
	timeout 20 "$ast" -C /etc/asterisk/asterisk.conf -rx "$1" 2>&1
}

startup_log=${1:-/tmp/asterisk.out}
if [ "$startup_log" = "--start" ]; then
	startup_log=/tmp/asterisk.out
	"$ast" -C /etc/asterisk/asterisk.conf -f -n > "$startup_log" 2>&1 &
fi

# Wait until the control socket answers and every module is loaded.
for _ in $(seq 1 60); do
	if rx 'core waitfullybooted' | grep -q 'fully booted'; then
		break
	fi
	sleep 1
done
if ! rx 'core waitfullybooted' | grep -q 'fully booted'; then
	echo "FAIL: Asterisk did not finish starting"
	tail -40 "$startup_log" 2>/dev/null
	tail -40 "$log" 2>/dev/null
	exit 1
fi

# The launcher runs Asterisk in UTC, whatever TZ it was started with (#19):
# logger.conf writes times with a trailing Z.
tz_ok=0
for p in /proc/[0-9]*; do
	if [ "$(cat "$p/comm" 2>/dev/null)" = asterisk.bin ] &&
		tr '\0' '\n' <"$p/environ" 2>/dev/null | grep -qx 'TZ=UTC'; then
		tz_ok=1
	fi
done
if [ "$tz_ok" != 1 ]; then
	fail "Asterisk does not run with TZ=UTC"
fi

# sources.txt records the manifest rules that matched the installed ELF files.
# The first source is the library's own package, before any Built-Using entries.
lgpl_libraries=$(awk '/[ (]LGPL-/ {
	sub(/^ubuntu:/, "", $3)
	sub(/=.*/, "", $3)
	print $3
}' "$prefix/share/neopbx/sources.txt" | sort -u)
if [ -z "$lgpl_libraries" ]; then
	fail "the tarball manifest lists no LGPL libraries"
fi

check_banner() {
	local where=$1 output=$2 library notices
	notices=$(grep -F 'GNU Lesser General Public License' <<<"$output" |
		grep -F "$prefix/share/licenses/")
	for library in $lgpl_libraries; do
		grep -Fq "Includes $library, Copyright " <<<"$notices" ||
			fail "$where banner lacks the LGPL notice for $library"
	done
}

before=$failed
if startup=$(cat "$startup_log"); then
	check_banner startup "$startup"
else
	fail "could not read Asterisk's startup output"
fi
if remote=$(timeout 20 "$ast" -C /etc/asterisk/asterisk.conf -r -n 2>&1 <<<'quit'); then
	check_banner 'remote console' "$remote"
else
	fail "could not open and quit the remote console"
	echo "$remote"
fi
[ "$failed" = "$before" ] && echo "banners: startup and remote console name the LGPL libraries"

version=$(rx 'core show version')
echo "$version"
want=$(sed -n 's/^asterisk_version=//p' "$prefix/share/neopbx/buildinfo.txt")
case "$version" in
"Asterisk $want "*) ;;
*) fail "core show version does not name Asterisk $want" ;;
esac

# Every listed module runs, and nothing else is loaded.
modules=$(rx 'module show')
n=0
running=0
while read -r m; do
	n=$((n + 1))
	if grep -Eq "^$m\.so[[:space:]].*[[:space:]][0-9]+[[:space:]]+Running[[:space:]]" <<<"$modules"; then
		running=$((running + 1))
	else
		fail "module $m is not running"
		grep -E "^$m\.so" <<<"$modules"
	fi
done < "$list"
loaded=$(grep -Ec '^[a-z0-9_]+\.so[[:space:]]' <<<"$modules")
if [ "$loaded" != "$n" ]; then
	fail "$loaded modules are loaded, the list has $n"
fi
echo "modules: $running of $n running"

# Both fax modules must be running (above) and SpanDSP must register both modes.
fax=$(rx 'fax show capabilities')
if grep -Eq '^Capabilities[[:space:]]*: SEND RECEIVE T\.38 G\.711 GATEWAY$' <<<"$fax"; then
	echo "fax: SpanDSP reports T.38 and G.711"
else
	fail "SpanDSP did not register T.38 and G.711 fax"
	echo "$fax"
fi

# Every codec translates to and from signed linear audio, which recording,
# playback and mixing need.
before=$failed
for codec in ulaw alaw g722 gsm opus; do
	paths=$(rx "core show translation paths $codec")
	if ! grep -Eq "^[[:space:]]*$codec:[0-9]+ +To slin:[0-9]+ +: \(" <<<"$paths"; then
		fail "no translation from $codec to slin"
	fi
	paths=$(rx "core show translation paths slin")
	if ! grep -Eq "^[[:space:]]*slin:[0-9]+ +To $codec:[0-9]+ +: \(" <<<"$paths"; then
		fail "no translation from slin to $codec"
	fi
done
[ "$failed" = "$before" ] && echo "codecs: ulaw, alaw, g722, gsm and opus translate"

# The module loader reports a module it could not load or that declined.
if grep -E 'loader\.c' "$log" | grep -Ei 'declin|fail|unable|error'; then
	fail "the module loader reported problems (lines above)"
fi
if grep -E '\] ERROR\[' "$log"; then
	fail "Asterisk logged errors (lines above)"
fi

# ARI over HTTP, with bash's /dev/tcp so no HTTP client is needed.
ari_get() {
	local auth
	auth=$(printf '%s:%s' "$1" "$2" | base64 -w0)
	exec 3<>/dev/tcp/127.0.0.1/8088 || return 1
	printf 'GET /ari/asterisk/info HTTP/1.1\r\nHost: localhost\r\nAuthorization: Basic %s\r\nConnection: close\r\n\r\n' "$auth" >&3
	timeout 5 cat <&3
	exec 3<&-
}
answer=$(ari_get "$ari_user" "$ari_password")
status=$(head -n1 <<<"$answer" | tr -d '\r')
if [ "$status" != "HTTP/1.1 200 OK" ]; then
	fail "ARI answered '$status' to its user"
elif ! grep -Eq "\"version\": ?\"$want\"" <<<"$answer"; then
	fail "ARI's asterisk/info does not name version $want"
else
	echo "ari: $status, version $want"
fi
status=$(ari_get "$ari_user" wrong-password | head -n1 | tr -d '\r')
if [ "$status" != "HTTP/1.1 401 Unauthorized" ]; then
	fail "ARI answered '$status' to a wrong password"
fi

# PJSIP: the transports exist and their sockets are bound. /proc/net reports
# ports in hex and uses state 0A for a listening TCP socket.
before=$failed
transports=$(rx 'pjsip show transports')
for t in transport-udp transport-tcp transport-tls transport-ws; do
	grep -q "Transport:  $t " <<<"$transports" || fail "transport $t is missing"
done
listening() {
	local proto=$1 state=$2 port=$3 files=()
	for f in "/proc/net/$proto" "/proc/net/${proto}6"; do
		[ -r "$f" ] && files+=("$f")
	done
	awk -v state="$state" -v port="$(printf '%04X' "$port")" 'FNR > 1 { split($2, a, ":"); if (a[2] == port && (state == "" || $4 == state)) found = 1 }
		END { exit !found }' "${files[@]}"
}
if ! listening udp "" 5060; then
	fail "nothing listens on UDP 5060"
fi
if ! listening tcp 0A 5060; then
	fail "nothing listens on TCP 5060"
fi
if ! listening tcp 0A 5061; then
	fail "nothing listens on TCP 5061 (SIP TLS)"
fi
[ "$failed" = "$before" ] && echo "pjsip: udp, tcp, tls and ws transports up"

if [ "$failed" != 0 ]; then
	echo "check: FAILED"
	exit 1
fi
echo "check: passed"
