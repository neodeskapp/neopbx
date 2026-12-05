#!/bin/sh
# Healthy when Asterisk answers on its control socket and has finished
# loading its modules.
set -eu

timeout 4 /opt/neopbx/asterisk/sbin/asterisk -C /etc/asterisk/asterisk.conf \
	-rx 'core waitfullybooted' 2>&1 | grep -q 'fully booted'
