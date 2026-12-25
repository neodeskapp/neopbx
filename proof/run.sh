#!/bin/bash
#
# One proof on this runner: the simulator's network, for another system than
# the runner's a container that boots systemd, then the proof program.
#
#   proof/run.sh SYSTEM -kind ... -how ... -from ... -to ...
#
# SYSTEM is "runner" or an image such as debian:12.

set -Eeuo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
system=${1:?usage: proof/run.sh SYSTEM [options of the proof program]}
shift
net=neopbx-proof
args=()

busy=$(sudo ss -Hltn '( sport = :80 or sport = :443 )')
if [ "$system" = runner ] && [ -n "$busy" ]; then
	echo "::error::This runner started with port 80 or 443 in use (actions/runner-images#15496). Run the job again."
	exit 1
fi

# The simulator is main's Asterisk build, whatever the server under proof runs
ref=$(sed -n 's/^PIN_ASTERISK_REF="\(.*\)"$/\1/p' "$repo/install/neopbx.sh")
export NEOPBX_ASTERISK_IMAGE=ghcr.io/neo-stk/neopbx-asterisk:$ref
docker pull -q "$NEOPBX_ASTERISK_IMAGE"
# The proof's printer listens on 631, the only port the server takes for one on its own machine
sudo sysctl -q net.ipv4.ip_unprivileged_port_start=631
docker network create --internal --subnet 172.31.77.0/24 --gateway 172.31.77.1 "$net" >/dev/null

if [ "$system" != runner ]; then
	docker build -q -t neopbx-proof-system --build-arg BASE="$system" - <<'EOF'
ARG BASE
FROM ${BASE}
ENV container=docker DEBIAN_FRONTEND=noninteractive
RUN apt-get -o Acquire::Retries=5 update -q \
	&& apt-get -o Acquire::Retries=5 install -y -q --no-install-recommends systemd systemd-sysv dbus \
		ca-certificates curl iproute2 logrotate procps nftables >/dev/null \
	&& rm -rf /var/lib/apt/lists/*
RUN systemctl mask getty@tty1.service console-getty.service systemd-firstboot.service >/dev/null 2>&1 || true
STOPSIGNAL SIGRTMIN+3
CMD ["/sbin/init"]
EOF
	docker run -d --name neopbx-proof-system --privileged --cgroupns=private \
		--tmpfs /run --tmpfs /run/lock --tmpfs /tmp -v "$repo:$repo:ro" neopbx-proof-system >/dev/null
	docker network connect "$net" neopbx-proof-system
	for _ in $(seq 1 60); do
		case "$(docker exec neopbx-proof-system systemctl is-system-running 2>/dev/null || true)" in running | degraded) break ;; esac
		sleep 1
	done
	docker exec neopbx-proof-system sh -c '. /etc/os-release && echo "$PRETTY_NAME"'
	args+=(-container neopbx-proof-system)
fi

export PROOF_NODE=$RUNNER_TEMP/proof-node
mkdir -p "$PROOF_NODE"
npm install --silent --no-audit --no-fund --prefix "$PROOF_NODE" playwright-core@1.64.1

# By hand, without the workflow's build
[ -x "$RUNNER_TEMP/proof" ] || (cd "$repo/neopbx-server" && go build -o "$RUNNER_TEMP/proof" ./cmd/proof)
"$RUNNER_TEMP/proof" -repo "$repo" -shots "$repo/shots" -network "$net" "${args[@]}" "$@"
