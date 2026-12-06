#!/usr/bin/env bash
# Install the pinned Linux amd64 tools used by the chart checks.
set -euo pipefail

bin=$(realpath -m "${1:?usage: tools.sh BIN_DIR}")
mkdir -p "$bin"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

download() {
    local url=$1 checksum=$2 file=$3
    curl -fsSL --retry 3 "$url" -o "$file"
    printf '%s  %s\n' "$checksum" "$file" | sha256sum --check
}

download https://get.helm.sh/helm-v4.3.2-linux-amd64.tar.gz \
    d1c0278d46beab79582d7e50f5b3dc206944ba8e577cde618513fd07daa53983 "$scratch/helm.tar.gz"
tar -xzf "$scratch/helm.tar.gz" -C "$scratch" linux-amd64/helm
install "$scratch/linux-amd64/helm" "$bin/helm"

download https://github.com/yannh/kubeconform/releases/download/v0.8.0/kubeconform-linux-amd64.tar.gz \
    9bc2bffbf71f261128533edaf912153948b7ff238f9a531ae6d34466ec287883 "$scratch/kubeconform.tar.gz"
tar -xzf "$scratch/kubeconform.tar.gz" -C "$scratch" kubeconform
install "$scratch/kubeconform" "$bin/kubeconform"

download https://github.com/kubernetes-sigs/kind/releases/download/v0.33.0/kind-linux-amd64 \
    aee6151561422756b764a4ae28e7f44cda5af5a9eead3cc9985112b1de8d8e0d "$scratch/kind"
install "$scratch/kind" "$bin/kind"

download https://dl.k8s.io/release/v1.37.3/bin/linux/amd64/kubectl \
    9a1b55af2795b25dd288dbef62387db9b5530087ab918d28c6ad067f2e3cb07c "$scratch/kubectl"
install "$scratch/kubectl" "$bin/kubectl"

schemas="$bin/../schemas"
mkdir -p "$schemas"
while read -r sha file; do
    download "https://raw.githubusercontent.com/yannh/kubernetes-json-schema/e62c03bd5a52fd34ff6ac28d083e2a300e0ae7c1/v1.37.3-standalone-strict/$file" \
        "$sha" "$schemas/$file"
done < "$(dirname "$0")/schemas.sha256"
