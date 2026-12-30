# Interview walkthrough

Use this as a learning checklist, not a script claiming production work.

## 60-second summary

"This portfolio lab explores a consistent Kubernetes deployment contract across AWS EKS, Azure AKS and GCP GKE. I separated provider-specific networks and identity into reusable Terraform modules and isolated each root's state. The same container deploys using Kustomize; two replicas, health probes, a disruption budget, non-root settings and metrics demonstrate the workload side. CI validates the Terraform stacks without provisioning cloud resources and smoke-tests a local kind cluster."

Only say you deployed a cloud stack or passed a particular CI check once you have actually run it successfully.

## Questions worth practicing

1. **Why independent state?** Discuss isolation, cloud-specific provider failures, team ownership, and drift. Compare with a single root that combines all providers.
2. **How do you secure the control plane?** Explain API CIDR allowlists, private workers, IAM identities; contrast lab design with production private connectivity and federated RBAC.
3. **How do you reduce blast radius?** Discuss network boundaries, module ownership, least privilege, separate accounts and manual plan approval.
4. **How does workload portability work?** Provider-native provisioning differs; Kubernetes manifests and container contract stay common. Registry identity and networking still differ.
5. **What protects reliability?** Readiness gates traffic, liveness restarts unhealthy pods, startup allows initialization, rolling updates reduce disruption, topology spread attempts placement across nodes and PDB governs voluntary evictions.
6. **How would you implement real autoscaling?** Distinguish HPA from node autoscaling, metrics dependency, requests, policy and limits. Neither optional HPA nor a cluster autoscaler is proven deployed by the package alone.
7. **What would change for production?** Private endpoints, zone-resilient egress, encrypted locked state, reviewed provider/action/image pins, workload identity, full observability, managed secrets, backups, security scans, change control, SLOs and cost allocation.
8. **How do you know it works?** Show actual unit and CI logs, local pod readiness, smoke responses, and when available documented cloud plan/apply evidence. Do not manufacture metrics or claim a cloud deployment that was never performed.

## Evidence checklist (fill in after running)

- [ ] GitHub Actions: unit tests
- [ ] GitHub Actions: provider validation AWS/Azure/GCP
- [ ] GitHub Actions: kind deployment and smoke job
- [ ] Local: screenshot/terminal output of two ready replicas, health endpoint, metrics
- [ ] Local: resilience exercise notes and actual recovery duration
- [ ] Optional cloud: reviewed plan and successful sandbox apply/destroy; record provider, date, observed result and costs without exposing IDs/secrets

Suggested résumé/portfolio wording after real local execution: **Multi-Cloud Kubernetes Infrastructure Lab — reusable Terraform modules for EKS, AKS and GKE, portable Kubernetes workload and CI-driven validation with local kind smoke tests.** Update the wording to match checks actually completed.
