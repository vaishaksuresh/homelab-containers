#!/usr/bin/env bash
# Install the Kroxylicious operator (Apache-2.0) from its pinned GitHub release, verifying the
# manifest checksum before applying. Creates namespace kroxylicious-operator, 5 CRDs, RBAC and
# the operator Deployment. Then apply the proxy resources in this folder.
set -euo pipefail
VERSION=0.26.0
SHA256=0ced756cdb8a0ae3f81be1ccb3bde0d9d267dc73f8c0efbc9ba8ed47e3af2b6d
URL="https://github.com/kroxylicious/kroxylicious/releases/download/v${VERSION}/kroxylicious-operator-${VERSION}-install.yaml"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
curl -fsSL "$URL" -o "$tmp/install.yaml"
echo "$SHA256  $tmp/install.yaml" | shasum -a 256 -c -
kubectl apply -f "$tmp/install.yaml"
kubectl -n kroxylicious-operator rollout status deploy/kroxylicious-operator --timeout=180s
