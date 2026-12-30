# Architecture decisions

## ADR-001: independent provider stacks instead of a universal abstraction

**Decision:** Each cloud has a native Terraform module and root, with shared conventions (name prefix, approved API CIDRs, bounded worker count, network/cluster outputs). Kubernetes is the portable layer. 
**Reason:** Providers differ in networking, identity, autoscaling and lifecycle. Keeping state and failure domains separate limits unintended cross-cloud changes.
**Consequences:** No central service mesh, global traffic manager or cross-cloud failover is implemented. A production design would need a documented placement and failover strategy.

## Network allocation

| Cloud | VPC/VNet | Node subnet | Pod/service addressing |
|---|---|---|---|
| AWS | 10.10.0.0/16 | 10.10.10.0/24 and 10.10.11.0/24; public 10.10.0.0/24 and 10.10.1.0/24 | EKS native VPC CNI / cluster-assigned service CIDR |
| Azure | 10.20.0.0/16 | 10.20.1.0/24 | Overlay pods 10.244.0.0/16; services 10.2.0.0/16 |
| GCP | Custom VPC | 10.30.1.0/24 | Secondary pods 10.31.0.0/16; services 10.32.0.0/20 |

These are lab allocations; they are not advertised or peered between clouds. Review all network ranges against your own existing addresses before integration.

## ADR-002: private worker nodes with restricted admin access

Each stack creates non-public worker nodes and deliberately permits the public Kubernetes API endpoint only to explicit approved IPv4 ranges. AWS also enables its private API endpoint; GCP creates private nodes and Cloud NAT. AKS uses a standard load balancer for outbound access.

**Trade-off:** A restricted public administration endpoint is easier for a lab; production should use private connectivity, a secure access path, centralized identity and auditable RBAC. The AWS single NAT gateway is a deliberate non-HA choice. AKS free management tier and zonal GKE are cost-oriented lab choices, not enterprise SLAs.

## ADR-003: production-inspired workload, no public ingress

The demonstration service uses a Deployment with two replicas, rolling update strategy, probes, CPU/memory budgets, soft topology spread and a PDB. It uses an unprivileged UID, read-only file system, no service account token and restricted Pod Security. ClusterIP plus local port-forward demonstrates health without provisioning a public load balancer.

**Trade-off:** A PDB only protects voluntary disruptions, and two replicas do not prove cross-zone availability. No external traffic, service mesh or multi-cloud failover is represented. Optional HPA requires a working metrics API; optional ingress policy requires a NetworkPolicy-capable CNI, and must be adapted to the monitoring/ingress design.

## ADR-004: validate early; deploy manually

GitHub Actions runs app tests, Terraform schema validation and a kind smoke job. It has read-only repository permissions and no cloud keys. Terraform apply is an explicit separate operation in a disposable account. GitHub Actions version tags and container image tags are convenient for a lab; pin reviewed full commit SHAs and image digests in a regulated production environment.

## ADR-005: least-privilege direction, not complete hardening

- AWS: separate cloud roles for EKS control plane and managed nodes; CNI policy attached to node role for lab simplicity. Production: use a dedicated CNI workload identity, explicit EKS access entries and restricted admin RBAC.
- Azure: user-assigned cluster identity with Network Contributor scoped to the node subnet; workload identity issuer enabled. Production: Entra-integrated Azure RBAC, disable local accounts, use private API access and reviewed workload federated identities.
- GCP: custom service account with minimum GKE node role; Workload Identity Federation configured. Production: review project-level IAM, retention, node/registry privileges and private administration.
- Terraform state is local in the lab; team environments require encrypted remote state with locking, separate account boundaries, secret management and protected CI execution.
