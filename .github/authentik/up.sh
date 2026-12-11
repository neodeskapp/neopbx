#!/bin/sh
# Starts and stops a real authentik for the step-up test, on 127.0.0.1.
#
#   .github/authentik/up.sh start <name>    # prints the issuer address
#   .github/authentik/up.sh env <name>      # the run's settings (port, secrets)
#   .github/authentik/up.sh env-file <name> # where they are, for AUTHENTIK_ENV
#   .github/authentik/up.sh stop <name>     # removes the containers and the folder
#
# <name> names the compose project (neopbx-<name>-authentik) and the folder
# ${RUNNER_TEMP:-${TMPDIR:-/tmp}}/neopbx-authentik-<name>. AK_TAG picks the
# image (default below). Every run makes its own passwords.
set -eu

AK_TAG="${AK_TAG:-2026.8.6}"
here="$(cd "$(dirname "$0")" && pwd)"
cmd="${1:-}"
name="${2:-}"
case "$name" in
'' | *[!a-z0-9-]*)
    echo "usage: up.sh start|env|env-file|stop <name of lower-case letters, digits, dashes>" >&2
    exit 2
    ;;
esac
dir="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/neopbx-authentik-$name"
project="neopbx-$name-authentik"

compose() {
    docker compose -p "$project" -f "$here/compose.yml" --env-file "$dir/env" "$@"
}

free_port() {
    python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])'
}

secret() {
    python3 -c 'import secrets; print(secrets.token_urlsafe(32))'
}

case "$cmd" in
start)
    mkdir -p "$dir"
    chmod 700 "$dir"
    port="$(free_port)"
    umask 077
    {
        echo "AK_TAG=$AK_TAG"
        echo "AK_PORT=$port"
        echo "AK_PG_PASS=$(secret)"
        echo "AK_SECRET_KEY=$(secret)$(secret)"
        echo "AK_USER_PASSWORD=$(secret)"
        echo "AK_CLIENT_SECRET=$(secret)"
        echo "AK_CLIENT_ID=neopbx-stepup"
        echo "AK_USERNAME=mira.novak"
        echo "AK_ISSUER=http://127.0.0.1:$port/application/o/neopbx/"
    } >"$dir/env"
    compose up -d --quiet-pull >"$dir/compose.log" 2>&1 || {
        tail -n 30 "$dir/compose.log" >&2
        exit 1
    }
    # The first start migrates the database and then applies the
    # blueprint: wait for the provider's discovery document
    issuer="http://127.0.0.1:$port/application/o/neopbx/"
    for _ in $(seq 1 240); do
        if curl -sf -o /dev/null "$issuer.well-known/openid-configuration"; then
            echo "$issuer"
            exit 0
        fi
        sleep 2
    done
    echo "up.sh: authentik did not answer for its provider in 8 minutes:" >&2
    compose logs --tail 40 >&2 || true
    exit 1
    ;;
env)
    cat "$dir/env"
    ;;
env-file)
    echo "$dir/env"
    ;;
stop)
    if [ -f "$dir/env" ]; then
        compose down -v --remove-orphans >/dev/null 2>&1 || true
    fi
    rm -rf "$dir"
    ;;
*)
    echo "usage: up.sh start|env|env-file|stop <name>" >&2
    exit 2
    ;;
esac
