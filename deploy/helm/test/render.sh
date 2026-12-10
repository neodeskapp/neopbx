#!/usr/bin/env bash
# Lint and check rendered manifests against the pinned Kubernetes schemas.
set -euo pipefail

schemas=${1:?usage: render.sh SCHEMAS_DIR}
chart=deploy/helm/neopbx
test_dir=deploy/helm/test

check() {
    helm lint --strict "$chart" "$@"
    helm template neopbx "$chart" "$@" |
        kubeconform -strict -summary -kubernetes-version 1.37.3 \
            -schema-location "$schemas/{{ .ResourceKind }}{{ .KindSuffix }}.json"
}
check
check -f "$test_dir/ingress.yaml"
check -f "$test_dir/acme.yaml"

want=$(docker/asterisk/ref.sh --image)
got=$(helm template neopbx "$chart" --show-only templates/statefulset.yaml |
    sed -n 's/^ *image: "\(.*\/neopbx-asterisk:[^"]*\)"/\1/p')
if [[ $got != "$want" ]]; then
    echo "The chart uses Asterisk image $got. Set its default to $want." >&2
    exit 1
fi

# The RTP range leaves out 10080, which browsers never send to (#1201): the
# old default moves above it, any other range that holds it is refused
rtp_start() {
    helm template neopbx "$chart" --show-only templates/statefulset.yaml "$@" |
        grep -A1 'name: NEOPBX_RTP_PORT_START' | sed -n 's/^ *value: "\(.*\)"/\1/p'
}
if [[ $(rtp_start) != 10082 || $(rtp_start --set sip.rtpStart=10000 --set sip.rtpEnd=10999) != 10082 ]]; then
    echo "The default RTP range, or the old one, does not start at 10082." >&2
    exit 1
fi
if out=$(helm template neopbx "$chart" --set sip.rtpStart=10000 --set sip.rtpEnd=12000 2>&1) ||
    ! grep -q 'Browsers never send to port 10080' <<<"$out"; then
    echo "The chart takes an RTP range that holds 10080: $out" >&2
    exit 1
fi

go test "$test_dir/settings_test.go"
