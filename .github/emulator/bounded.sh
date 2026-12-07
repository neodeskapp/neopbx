#!/usr/bin/env bash
# Runs a test command on the Android emulator with bounded waits (#787).
#
#   bounded.sh <limit seconds> <command> [args ...]
#
# The command's output goes through as it comes. The command and all it
# started are stopped:
#
# - when it runs longer than <limit>: the run fails and says so;
# - when the tests on the device printed "All tests passed!" and the
#   command has not exited BOUNDED_GRACE seconds (120) later: flutter
#   drive at times never returns after a passed run. The run passes, with
#   a warning.
#
# Otherwise the command's own exit status is the script's.
set -uo pipefail

limit="${1:?bounded.sh <limit seconds> <command> [args ...]}"
shift
if ! [[ "$limit" =~ ^[0-9]+$ ]] || [ "$#" -eq 0 ]; then
    echo "bounded.sh <limit seconds> <command> [args ...]" >&2
    exit 2
fi
grace="${BOUNDED_GRACE:-120}"
out="$(mktemp)"
trap 'rm -f "$out"' EXIT

# Its own process group, so a stop reaches what the command started
setsid "$@" > >(tee "$out") 2>&1 &
pid=$!

stop() {
    kill -INT -- "-$pid" 2>/dev/null
    for _ in $(seq 1 20); do
        kill -0 "$pid" 2>/dev/null || break
        sleep 0.5
    done
    kill -KILL -- "-$pid" 2>/dev/null
    wait "$pid" 2>/dev/null
}

started=$SECONDS
passed_at=""
while kill -0 "$pid" 2>/dev/null; do
    if [ -z "$passed_at" ] && grep -q 'All tests passed!' "$out"; then
        passed_at=$SECONDS
    fi
    if [ -n "$passed_at" ] && [ $((SECONDS - passed_at)) -ge "$grace" ]; then
        echo "::warning::The tests passed, but '$1' had not exited ${grace} s later; stopped it."
        stop
        exit 0
    fi
    if [ $((SECONDS - started)) -ge "$limit" ]; then
        echo "::error::'$1' ran longer than ${limit} s; stopped it. The output above shows the step it was at."
        stop
        exit 1
    fi
    sleep 2
done
wait "$pid"
