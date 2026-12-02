# Architecture and design decisions

## Objective

Provide on-demand, disposable Linux GitHub Actions runners for trusted deployment jobs across all currently private repositories in the tripathies personal account, with minimum always-on Azure cost.

## Current scope

The account inventory was checked on 2026-12-02: 16 repositories, four private and 12 public. Initial private allowlist:
- rahulsite
- Stock
- Cloudedrivepro
- infrastructure-deployments

The repository tripathies/tripathies is public and excluded. Public repositories must remain on GitHub-hosted runners. Re-check visibility before onboarding.

## End-to-end flow

1. A trusted deployment workflow in a private repository queues a job with its unique runner label.
2. KEDA's GitHub runner scaler queries only that repository using GitHub App authentication.
3. A matching job starts its repository-specific Azure Container Apps Event Job execution.
4. The job reads the GitHub App PEM from its Container Apps secret reference.
5. Bootstrap creates a short-lived GitHub App JWT, exchanges it for an installation token and requests a short-lived repository runner registration token.
6. Runner registers against its fixed repository URL with --ephemeral, accepts one job and exits.
7. The deployment workflow independently requests a GitHub OIDC token and exchanges it with Microsoft Entra for short-lived Azure credentials.
8. Azure RBAC and, where applicable, Kubernetes RBAC restrict the deployment.
9. The ephemeral runner is deregistered and the Container Apps execution ends.

## Architecture

\`\`\`mermaid
flowchart TB
  subgraph GH["GitHub personal account: tripathies"]
    R1["Private: rahulsite"]
    R2["Private: Stock"]
    R3["Private: Cloudedrivepro"]
    R4["Private: infrastructure-deployments"]
    PUB["Public repositories"]
    APP["GitHub App: selected private repos only"]
  end
  subgraph ACA["One Azure Container Apps Consumption environment"]
    J1["KEDA + Event Job: gha-rahulsite"]
    J2["KEDA + Event Job: gha-stock"]
    J3["KEDA + Event Job: gha-cloudedrivepro"]
    J4["KEDA + Event Job: gha-infrastructure-deployments"]
    IMG["Public GHCR runner image pinned by digest"]
    SEC["Container Apps job secret: GitHub App PEM"]
  end
  subgraph AZ["Azure deployment targets"]
    OIDC["GitHub OIDC → Entra federated identity"]
    TF["Terraform / Azure infrastructure"]
    APPHOST["Container Apps / Web Apps / Functions"]
    AKS["AKS / Kubernetes"]
  end
  R1 --> J1
  R2 --> J2
  R3 --> J3
  R4 --> J4
  APP --> J1
  APP --> J2
  APP --> J3
  APP --> J4
  SEC --> J1
  SEC --> J2
  SEC --> J3
  SEC --> J4
  IMG --> J1
  IMG --> J2
  IMG --> J3
  IMG --> J4
  PUB -->|Hosted runners only| PUB
  J1 --> OIDC
  J2 --> OIDC
  J3 --> OIDC
  J4 --> OIDC
  OIDC --> TF
  OIDC --> APPHOST
  OIDC --> AKS
\`\`\`

## Why one job per repository

KEDA's scaler can inspect repository queues, but a runner bootstrap has a fixed repository URL when it registers. A multi-repository scaler would need a separate dispatcher to identify which repository caused the execution and pass the target to the runner. That adds another service, credentials, queue races and failure modes.

Four small event jobs in one shared environment are simpler. Each job has one repository in KEDA metadata, one unique runner label, and a fixed repository URL. They share the same image and GitHub App installation.

## Two separate trust flows

KEDA uses the GitHub App key to inspect queued jobs. The runner bootstrap uses the same key to obtain an installation token and repository registration token. In the cost-first pilot, the PEM is stored as a Container Apps job secret. It is not stored in the image or workflow.

The deployment job's GitHub OIDC token is exchanged through a federated credential. The Azure deployment identity is separate from the GitHub App. The runner bootstrap does not receive a broad Azure managed identity.

Optional security upgrade: use Key Vault plus a user-assigned managed identity to retrieve the PEM where central secret audit/rotation is required. This adds service and potentially network costs.

## Build and deploy split

| Stage | Runner | Reason |
|---|---|---|
| Pull-request validation | GitHub-hosted | Safe default for untrusted code |
| Unit tests, lint, SAST, dependency scan | GitHub-hosted | No Azure network needed |
| Docker build, SBOM, image scan, ACR push | GitHub-hosted | ACA Jobs do not support Docker-in-Docker |
| Terraform plan/apply | ACA where Azure/private-state access justifies it | Azure identity and possible private network |
| Deploy an existing image digest | ACA | No local Docker daemon needed |
| Function package deployment | ACA where useful | Azure OIDC and target reachability |
| Private AKS deployment | ACA with VNet access when required | Private cluster API reachability |

Build once and deploy by immutable digest, not mutable latest tags.

## Network design

### Cost-first pilot
- Consumption Container Apps Environment.
- No customer-managed VNet unless private target access is required.
- Outbound HTTPS to GitHub and required download endpoints.
- Log destination none initially; use an existing capped Log Analytics workspace for production operations.
- No NAT Gateway, Azure Firewall, private endpoints or private DNS zones solely for the pilot.

### Private-network phase
If private AKS, private state or private application endpoints are required:
- Use a dedicated delegated subnet for the Container Apps Environment.
- Add only necessary private endpoints and private DNS zones.
- Plan outbound internet egress explicitly. A private endpoint does not provide outbound internet access for GitHub.
- Price NAT Gateway / Azure Firewall before deployment; these can cost more than runner compute.
- Keep the runner subnet separate from application subnets.
- Test DNS, GitHub HTTPS and target connectivity from a real job.

## Non-goals

No always-on runner VM, no Kubernetes cluster to host runners, no public-repository execution, no Docker-in-Docker, no permanent PAT, no broad personal access token and no single privileged identity for all tasks.
