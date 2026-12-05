#!/bin/sh
# Starts Asterisk in the foreground with the configuration NeoPBX wrote to
# /etc/asterisk. The image carries no configuration of its own. The log goes
# to the container output without terminal colours (-n).
set -eu

if [ ! -f /etc/asterisk/asterisk.conf ]; then
	echo "neopbx-asterisk: /etc/asterisk/asterisk.conf is missing." >&2
	echo "neopbx-asterisk: mount the configuration NeoPBX writes at /etc/asterisk." >&2
	exit 78
fi

exec /opt/neopbx/asterisk/sbin/asterisk -f -n -C /etc/asterisk/asterisk.conf "$@"
