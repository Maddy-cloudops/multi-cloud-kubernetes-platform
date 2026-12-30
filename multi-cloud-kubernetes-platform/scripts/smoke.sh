#!/usr/bin/env bash
set -euo pipefail
cluster=platform-lab
port="${PORT:-18080}"
kubectl --context "kind-$cluster" -n platform-demo port-forward --address 127.0.0.1 svc/platform-demo "$port:8080" > /dev/null 2>&1 &
pf=$!
trap 'kill "$pf" 2>/dev/null || true' EXIT
for attempt in $(seq 1 25); do
  if curl --fail --silent "http://127.0.0.1:$port/healthz" >/dev/null; then break; fi
  if [ "$attempt" -eq 25 ]; then echo "Service did not become reachable"; exit 1; fi
  sleep 1
done
for path in / /healthz /readyz /metrics; do
  echo "GET $path"
  curl --fail --show-error --silent "http://127.0.0.1:$port$path"
  printf '\n'
done
code=$(curl --silent --output /dev/null --write-out '%{http_code}' "http://127.0.0.1:$port/not-found")
test "$code" = 404
echo "Smoke checks passed."
