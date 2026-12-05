#!/bin/sh
# The server image's entrypoint. Started as root, it gives the server's data
# folder and the folders it shares with Asterisk their owner and mode, then
# runs the command as the user neopbx. Started as another user (docker run
# --user), it runs the command as it is.
#
# Who owns what (docs/install.md, "Folders and owners"):
#
#   folder                 owner:group          mode  why
#   /var/lib/neopbx        neopbx:neopbx        0700  the server's data, the ARI password
#   /etc/asterisk          neopbx:asterisk      2750  the server writes, Asterisk reads
#                                                     through its group; setgid keeps
#                                                     new files in Asterisk's group
#   /var/spool/asterisk    asterisk:asterisk    0750  Asterisk writes, the server reads
#   /var/lib/asterisk      asterisk:asterisk    0750  Asterisk's own data
#   /run/asterisk          asterisk:asterisk    0750  the control socket (0660), which the
#                                                     server reaches through the group
#   /var/lib/neopbx/media  neopbx:asterisk      2750  sound packs, uploaded prompts, music
#                                                     on hold: the server writes, Asterisk
#                                                     reads through its group
#
# Each folder is fixed only at its top, which is cheap. When the top had the
# wrong owner (a new bind mount, a restored backup), everything below gets
# the owner too.
set -eu

ASTERISK_ID=5060

# fix PATH OWNER:GROUP MODE
fix() {
	[ -d "$1" ] || return 0
	if [ "$(stat -c '%u:%g' "$1")" != "$2" ]; then
		chown -R "$2" "$1"
	fi
	chmod "$3" "$1"
}

# has_cap N: this process holds capability number N (10 is NET_BIND_SERVICE)
has_cap() {
	eff=$(sed -n 's/^CapEff:[[:space:]]*//p' /proc/self/status)
	[ $(((0x$eff >> $1) & 1)) = 1 ]
}

is_off() {
	case "$(printf '%s' "${1:-}" | tr '[:upper:]' '[:lower:]')" in
	0 | false | no | n | off) return 0 ;;
	esac
	return 1
}

if [ "$(id -u)" = 0 ]; then
	me="$(id -u neopbx):$(id -g neopbx)"
	data=${NEOPBX_DATA_DIR:-/var/lib/neopbx}
	mkdir -p "$data"
	fix "$data" "$me" 0700
	if ! is_off "${NEOPBX_ASTERISK:-on}"; then
		fix "${NEOPBX_ASTERISK_CONFIG_DIR:-/etc/asterisk}" "$(id -u neopbx):$ASTERISK_ID" 2750
		fix "${NEOPBX_ASTERISK_SPOOL_DIR:-/var/spool/asterisk}" "$ASTERISK_ID:$ASTERISK_ID" 0750
		fix /var/lib/asterisk "$ASTERISK_ID:$ASTERISK_ID" 0750
		media=${NEOPBX_MEDIA_DIR:-$data/media}
		mkdir -p "$media"
		fix "$media" "$(id -u neopbx):$ASTERISK_ID" 2750
		control=${NEOPBX_ASTERISK_CONTROL:-/run/asterisk/asterisk.ctl}
		fix "${control%/*}" "$ASTERISK_ID:$ASTERISK_ID" 0750
	fi
	# With NET_BIND_SERVICE (compose.yml adds it) the server keeps that one
	# capability as an ambient capability, so it can open the HTTPS and
	# HTTP ports below 1024 as neopbx. Ambient capabilities pass
	# no-new-privileges; file capabilities would not.
	if has_cap 10; then
		exec setpriv --reuid=neopbx --regid=neopbx --init-groups \
			--inh-caps=-all,+net_bind_service --ambient-caps=-all,+net_bind_service -- "$@"
	fi
	# su-exec takes neopbx's groups from /etc/group: neopbx and asterisk
	exec su-exec neopbx "$@"
fi
exec "$@"
