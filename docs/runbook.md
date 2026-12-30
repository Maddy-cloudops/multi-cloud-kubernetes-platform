# Operations runbook

Run these checks solely against your named local lab or a verified personal cloud sandbox. Replace the context as appropriate; never use a production context.

## Verify deployment and readiness

```bash
kubectl --context kind-platform-lab -n platform-demo get deploy,pods,svc,pdb -o wide
kubectl --context kind-platform-lab -n platform-demo rollout status deployment/platform-demo --timeout=120s
bash scripts/smoke.sh
```

Expected: two available replicas, startup/readiness/liveness checks passing, ClusterIP service and disruption budget. The smoke script port-forwards to localhost and verifies HTTP endpoints. One pod supplies metrics through port-forwarding; a production collector would scrape every replica.

## Troubleshoot

| Symptom | First checks |
|---|---|
| ImagePullBackOff | For kind, rebuild and load `platform-demo:local` into the named cluster; for cloud, verify image tag/registry permissions and node connectivity. |
| Pending Pods | Check node readiness, events, allocatable capacity and Pod Security admission. |
| CrashLoopBackOff | Inspect previous logs and ensure correct port, startup probe and container security context. |
| API timeout | Verify kubeconfig context and administrator public egress CIDR; for private API use your approved network path. |
| No HPA metrics | Confirm Metrics API before enabling optional HPA. |
| Cloud quota error | Review quotas/region and permitted sizes; do not repeatedly apply without reviewing the plan. |

Commands:

```bash
kubectl --context kind-platform-lab -n platform-demo get events --sort-by=.lastTimestamp
kubectl --context kind-platform-lab -n platform-demo describe deployment platform-demo
kubectl --context kind-platform-lab -n platform-demo logs -l app.kubernetes.io/name=platform-demo --tail=100
```

## Safe local resilience demo

Only on the disposable kind cluster, delete one lab pod to demonstrate controller reconciliation. First identify pods:

```bash
kubectl --context kind-platform-lab -n platform-demo get pods
kubectl --context kind-platform-lab -n platform-demo delete pod YOUR_LAB_POD_NAME
kubectl --context kind-platform-lab -n platform-demo rollout status deployment/platform-demo
bash scripts/smoke.sh
```

Record before/after timestamps, readiness and smoke results. This demonstrates recovery behavior, not 99.99% uptime or a production SLO. Direct pod deletion is not prevented by a PDB; planned node drains use voluntary eviction.

## Rollback

For a controlled image update, set the reviewed image using versioned tags in the lab manifest. Reapply, check rollout and smoke. If a new rollout fails:

```bash
kubectl --context kind-platform-lab -n platform-demo rollout history deployment/platform-demo
kubectl --context kind-platform-lab -n platform-demo rollout undo deployment/platform-demo
kubectl --context kind-platform-lab -n platform-demo rollout status deployment/platform-demo
```

With GitOps, revert the bad Git commit as the authoritative rollback; imperative undo alone would be reconciled away.

## Cost and shutdown

Local teardown: `kind delete cluster --name platform-lab`. For cloud teardown, follow the saved destruction-plan procedure in [cloud setup](cloud-setup.md), review the result and check billing/remaining resources.
