# Multi-Cloud Kubernetes Infrastructure Platform

**Author:** Maddy K. · Senior DevOps / Platform Engineering / SRE

A reproducible engineering lab for provisioning managed Kubernetes foundations on AWS, Azure and GCP with Terraform and deploying the same secured container workload on each platform. It demonstrates a consistent delivery contract across independent cloud stacks—not a claim of production deployments, cross-cloud failover, or achieved SLAs.

![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?logo=terraform&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-platform-326CE5?logo=kubernetes&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-EKS-232F3E)
![Azure](https://img.shields.io/badge/Azure-AKS-0078D4)
![GCP](https://img.shields.io/badge/GCP-GKE-4285F4)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI-2088FF?logo=githubactions&logoColor=white)

## Architecture

```mermaid
flowchart LR
  DEV["Engineer / Git repository"] --> CI["GitHub Actions<br/>unit tests · Terraform validate · kind smoke"]
  DEV --> IAC["Terraform<br/>independent state per cloud"]
  IAC --> AWS
  IAC --> AZ
  IAC --> GCP

  subgraph AWS["AWS · EKS"]
    AV["VPC · 2 AZs<br/>private worker subnets"]
    AE["Managed EKS cluster<br/>restricted API endpoint"]
    AV --> AE
  end
  subgraph AZ["Azure · AKS"]
    AN["VNet · private node subnet<br/>user-assigned identity"]
    AK["Managed AKS cluster<br/>restricted API endpoint"]
    AN --> AK
  end
  subgraph GCP["Google Cloud · GKE"]
    GV["Custom VPC · private nodes<br/>Cloud NAT"]
    GK["Managed GKE cluster<br/>restricted API endpoint"]
    GV --> GK
  end
  CI --> LOCAL["Local kind cluster<br/>no cloud account required"]
  WORK["Portable container + Kubernetes manifests<br/>non-root · probes · resources · PDB"]
  WORK --> LOCAL
  WORK --> AE
  WORK --> AK
  WORK --> GK
```

The three cloud environments are independent. The local path validates workload behavior without creating billable cloud infrastructure. Cloud creation is optional and always manual.

## What this project demonstrates

| Engineering concern | Implementation |
|---|---|
| Infrastructure as Code | Three reusable provider-native modules; independent example roots, input validation, consistent names and outputs |
| Network foundation | AWS VPC across two zones; Azure VNet with overlay networking; GCP custom VPC and secondary ranges |
| Secure administration | Explicit IPv4 administrator CIDR allowlists; private workers; cloud-managed identities |
| Workload reliability | Two replicas, startup/readiness/liveness probes, rolling updates, topology spread, disruption budget |
| Workload security | Restricted Pod Security namespace, non-root container, read-only root filesystem, no token mount, dropped capabilities |
| Delivery assurance | Unit tests, provider-schema validation and local kind smoke tests in GitHub Actions |
| Operations | Health/ready endpoints, Prometheus-format metrics, rollback and cleanup runbooks |
| Cost awareness | Bounded node counts; no automatic cloud apply; documented lab trade-offs |

## Repository layout

```text
.github/workflows/ci.yml     CI checks (no cloud credentials)
app/                         Python HTTP service and Dockerfile
infra/
  modules/
    aws-eks/                 VPC, IAM, EKS, managed node group
    azure-aks/               Resource group, VNet, identity, AKS
    gcp-gke/                 VPC, Cloud NAT, identity, GKE
  examples/
    aws/                     AWS root configuration
    azure/                   Azure root configuration
    gcp/                     GCP root configuration
k8s/
  base/                      Shared workload, Service, namespace, PDB
  overlays/local/            Local kind deployment
  optional/                  HPA and ingress NetworkPolicy (opt-in)
  kind-config.yaml           One control plane, two workers
scripts/                     Local up/down, smoke test, cloud manifest renderer
tests/                       Dependency-free HTTP integration tests
docs/                        Cloud setup, design decisions, runbook, interview notes
```

## Quick start: local first (no cloud bill)

Install [Docker](https://docs.docker.com/get-docker/), [kind](https://kind.sigs.k8s.io/docs/user/quick-start/) and [kubectl](https://kubernetes.io/docs/tasks/tools/). Docker must be running. The kind lab has three nodes; if your computer has limited memory, edit the configuration to remove one worker. It downloads images and uses local CPU, memory and storage.

From this repository's root with Bash (Git Bash or WSL on Windows):

```bash
bash scripts/local-up.sh
bash scripts/smoke.sh
```

The first script creates a **named local cluster**, builds the image, loads it into kind, applies the Kustomize overlay and waits for the rollout. Smoke checks verify the service, health, readiness, metrics and a 404 response.

Alternatively, enter the equivalent commands one at a time in PowerShell or your terminal:

```bash
kind create cluster --name platform-lab --config k8s/kind-config.yaml --wait 180s
docker build -t platform-demo:local app
kind load docker-image platform-demo:local --name platform-lab
kubectl --context kind-platform-lab apply -k k8s/overlays/local
kubectl --context kind-platform-lab -n platform-demo rollout status deployment/platform-demo --timeout=180s
kubectl --context kind-platform-lab -n platform-demo get pods -o wide
kubectl --context kind-platform-lab -n platform-demo port-forward --address 127.0.0.1 svc/platform-demo 8080:8080
```

While port-forwarding is running, open http://localhost:8080 in your browser.

| Endpoint | Expected response |
|---|---|
| / | JSON containing service, environment and status |
| /healthz | Healthy status |
| /readyz | Ready status |
| /metrics | Prometheus-format per-replica request counter and uptime |
| /not-found | HTTP 404 |

Stop port-forward with Ctrl+C. Remove the local lab when finished:

```bash
bash scripts/local-down.sh
# Or:
kind delete cluster --name platform-lab
```

## Test the app without Docker or Kubernetes

Requires Python 3.10+.

```bash
python -m unittest discover -s tests -p 'test_*.py' -v
```

## Cloud deployment (optional; billable)

Do not run Terraform apply just to upload this repository. GitHub CI performs schema checks only; it never provisions infrastructure. For a real cloud demo, prepare one isolated sandbox account at a time, set a budget alert, review plan and pricing, and destroy the resources immediately after testing. See the [cloud setup guide](docs/cloud-setup.md) for sign-in, prerequisites, plan, credentials, image publication and cleanup.

```bash
# Example: validation without credentials or a remote state backend.
cd infra/examples/aws
terraform init -backend=false
terraform validate
```

Use the equivalent `azure` or `gcp` example directory to validate other stacks. Provider downloads require internet access. When creating real resources, initialize normally and review a saved plan before a manual apply. Do not publish Terraform state, plans, tfvars, access keys or kubeconfig.

## Design decisions and operational depth

- [Architecture and trade-offs](docs/architecture.md)
- [Cloud setup and teardown](docs/cloud-setup.md)
- [Operations runbook](docs/runbook.md)
- [Interview walkthrough and evidence checklist](docs/interview.md)
- [Verification status](docs/verification.md)
- [GitHub upload guide](docs/github-upload.md)

## CI and verification

GitHub Actions runs on pushes and pull requests, with a manually triggered option. The workflow checks app tests, Terraform provider validation for each stack, and a locally isolated Kubernetes deployment/smoke test. It does not receive cloud credentials or run Terraform apply.

The initial package was checked using the included application tests and static repository checks. Terraform provider validation, Docker builds, kind execution and real cloud provisioning require their respective tools or cloud environment and are not represented as already completed. Use the Actions tab to see current results before presenting this work.

**Production boundary:** This is an educational portfolio lab. For enterprise deployment, add governed encrypted remote state, reviewed provider locks and image digests, private control-plane connectivity, workload identity for each service, centralized telemetry, network-policy enforcement, zone-resilient node pools, lifecycle/backup standards, cost controls and formal security review. Never reuse production credentials or data in this lab.
