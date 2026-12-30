#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for tool in docker kind kubectl; do command -v "$tool" >/dev/null || { echo "Install $tool first."; exit 1; }; done
docker info >/dev/null
cluster=platform-lab
if ! kind get clusters | grep -Fxq "$cluster"; then
  kind create cluster --name "$cluster" --config k8s/kind-config.yaml --wait 180s
fi
docker build -t platform-demo:local app
kind load docker-image platform-demo:local --name "$cluster"
kubectl --context "kind-$cluster" apply -k k8s/overlays/local
kubectl --context "kind-$cluster" -n platform-demo rollout restart deployment/platform-demo
kubectl --context "kind-$cluster" -n platform-demo rollout status deployment/platform-demo --timeout=180s
kubectl --context "kind-$cluster" -n platform-demo get pods -o wide
echo "Run scripts/smoke.sh to exercise the service, or port-forward the Service on localhost:8080."
