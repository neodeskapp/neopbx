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

go test "$test_dir/settings_test.go"
