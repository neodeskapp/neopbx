#!/bin/bash
# Runs every test that needs a real Asterisk: the call tests, the carrier
# simulator, desk phone provisioning, the phone farm through Asterisk (tag "calls"), the ARI
# integration tests, the config writer's test and the server's link to
# Asterisk (tag "asterisk").
# docs/call-tests.md describes them.
#
# Usage: run.sh [go test flags...]     for example: run.sh -count=20 -failfast
#
# The image is NEOPBX_ASTERISK_IMAGE, by default neopbx-asterisk:dev
# (docker/asterisk/get.sh makes it).
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
cd "$here/../../neopbx-server"
export NEOPBX_ASTERISK_IMAGE=${NEOPBX_ASTERISK_IMAGE:-neopbx-asterisk:dev}
go=${GO:-go}

"$go" test -race -count=1 -tags calls "$@" ./calls/... ./carriersim/... ./provisioning/
# Only the phone farm's test through Asterisk: CI's job "phone farm" runs
# its self-tests.
"$go" test -race -count=1 -tags calls -run '^TestAsterisk' "$@" ./phonefarm/
"$go" test -race -count=1 -tags asterisk "$@" ./asterisk/...
# Only the link's test through Asterisk: CI's job "go vet and test" runs
# the rest of the package.
"$go" test -race -count=1 -tags asterisk -run '^TestRealAsterisk$' "$@" ./pbx/
