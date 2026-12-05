#!/bin/bash
# Smoke test of the container image: it refuses to start without a
# configuration, starts with the test configuration as an unprivileged user,
# reports healthy, and passes check.sh (version, every module running, ARI
# answering its test user, PJSIP transports bound). ARI is also asked from
# the host through a published port.
#
# Usage: smoke.sh [image]     (default neopbx-asterisk:dev)
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
image=${1:-neopbx-asterisk:dev}
name=${ASTERISK_TEST_CONTAINER_PREFIX:-neopbx-asterisk-build-}smoke-$$

conf=$(mktemp -d)
cleanup() {
	docker rm -f "$name" > /dev/null 2>&1 || true
	rm -rf "$conf"
}
trap cleanup EXIT
"$here/make-config.sh" "$conf"
# Without /etc/asterisk/asterisk.conf the entrypoint stops with status 78.
set +e
out=$(docker run --rm --name "$name-no-config" "$image" 2>&1)
status=$?
set -e
if [ "$status" != 78 ]; then
	echo "FAIL: without configuration the image exited with $status, not 78"
	echo "$out"
	exit 1
fi
echo "smoke: refuses to start without configuration"

docker run -d --name "$name" \
	-v "$conf:/etc/asterisk:ro" \
	-v "$here/check.sh:/neopbx/check.sh:ro" \
	-p 127.0.0.1::8088 -p 127.0.0.1::5061 \
	"$image" > /dev/null

health=starting
for _ in $(seq 1 90); do
	health=$(docker inspect -f '{{.State.Health.Status}}' "$name" 2>/dev/null || echo gone)
	case "$health" in
	healthy | unhealthy | gone) break ;;
	esac
	sleep 1
done
if [ "$health" != healthy ]; then
	echo "FAIL: the container is $health, not healthy"
	docker logs --tail 60 "$name" 2>&1 || true
	exit 1
fi
echo "smoke: healthy"

uid=$(docker exec "$name" id -u)
if [ "$uid" = 0 ]; then
	echo "FAIL: Asterisk runs as root"
	exit 1
fi
echo "smoke: runs as uid $uid"

logs=$(docker logs "$name" 2>&1)
printf '%s\n' "$logs" | docker exec -i "$name" /neopbx/check.sh /dev/stdin
"$here/check-tls.sh" "$name" "$conf"

port=$(docker port "$name" 8088/tcp | head -n1 | sed 's/.*://')
# The test user of test/etc/ari.conf
ari_login=neopbx:neopbx-test-only
code=$(curl -s -o /dev/null -w '%{http_code}' --user "$ari_login" \
	"http://127.0.0.1:$port/ari/asterisk/info")
if [ "$code" != 200 ]; then
	echo "FAIL: ARI on the published port answered $code"
	exit 1
fi
echo "smoke: ARI answers on the published port"

if ! grep -q 'Asterisk Ready' <<<"$logs"; then
	echo "FAIL: Asterisk's log does not reach the container output"
	tail -n 30 <<<"$logs"
	exit 1
fi
if grep -q $'\e\[' <<<"$logs"; then
	echo "FAIL: the container output has terminal colour codes"
	exit 1
fi
echo "smoke: log reaches the container output"
echo "smoke: passed"
