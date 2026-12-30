#!/usr/bin/env bash
# Render an overlay without touching a Kubernetes cluster. Review the generated manifests.
set -euo pipefail
cd "$(dirname "$0")/.."
environment="${1:-}"
image="${2:-}"
case "$environment" in aws|azure|gcp) ;; *) echo "Usage: $0 aws|azure|gcp registry.example.com/project/image:tag"; exit 1 ;; esac
if [[ ! "$image" =~ ^[a-zA-Z0-9][a-zA-Z0-9./:_@-]+$ ]] || [[ "$image" != */* ]] || [[ "$image" == *:latest ]] || [[ ! "$image" =~ :[a-zA-Z0-9._-]+$ ]]; then
  echo "Supply a registry-qualified image with a non-latest tag or digest."
  exit 1
fi
command -v kubectl >/dev/null || { echo "Install kubectl first"; exit 1; }
# Use a temporary overlay within this repository so relative Kustomize bases resolve.
work=$(mktemp -d k8s/overlays/.render-XXXXXX)
trap 'rm -rf "$work"' EXIT
cat > "$work/kustomization.yaml" <<YAML
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - ../../base
patches:
  - target:
      kind: Deployment
      name: platform-demo
    patch: |-
      - op: replace
        path: /spec/template/spec/containers/0/image
        value: "$image"
      - op: replace
        path: /spec/template/spec/containers/0/env/0/value
        value: "$environment"
YAML
kubectl kustomize "$work"
