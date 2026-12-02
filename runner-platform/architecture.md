# Shared runner architecture and trust boundaries

## Current account model

The owner tripathies is a personal GitHub account. Use repository-level runners, not organization-level runner groups. Current private repositories eligible for opt-in are Stock, Cloudedrivepro, rahulsite, tripathies and infrastructure-deployments. Public repositories remain on GitHub-hosted runners only.

## Architecture

\`\`\`mermaid
flowchart TB
  subgraph GH["GitHub personal account: tripathies"]
    R1["Private: rahulsite"]
    R2["Private: Stock"]
    R3["Private: Cloudedrivepro"]
    R4["Private: tripathies"]
    R5["Private: infrastructure-deployments"]
    PUB["Public repositories"]
    APP["GitHub App installed on selected private repos"]
  end
  subgraph ACA["One Azure Container Apps Consumption environment"]
    K1["KEDA + Event Job: rahulsite"]
    K2["KEDA + Event Job: Stock"]
    K3["KEDA + Event Job: Cloudedrivepro"]
    K4["KEDA + Event Job: tripathies"]
    K5["KEDA + Event Job: infrastructure-deployments"]
    IMG["Pinned public GHCR runner image"]
  end
  subgraph AZ["Azure deployment targets"]
    OIDC["GitHub OIDC → Entra identity"]
    TF["Terraform / Azure infrastructure"]
    W["Container Apps / Web Apps / Functions"]
    AKS["AKS / Kubernetes"]
  end
  R1 --> K1
  R2 --> K2
  R3 --> K3
  R4 --> K4
  R5 --> K5
  APP --> K1
  APP --> K2
  APP --> K3
  APP --> K4
  APP --> K5
  IMG --> K1
  IMG --> K2
  IMG --> K3
  IMG --> K4
  IMG --> K5
  PUB -->|GitHub-hosted runners only| PUB
  K1 --> OIDC
  K2 --> OIDC
  K3 --> OIDC
  K4 --> OIDC
  K5 --> OIDC
  OIDC --> TF
  OIDC --> W
  OIDC --> AKS
\`\`\`

## Why one event job per repository

KEDA's GitHub runner scaler supports a list of repositories, but a single runner process still needs to know which repository it must register against. A multi-repository job therefore needs an additional broker to identify the queued repository and pass it safely to the runner. That adds another service, credential boundary, queue race and failure mode.

For five private repositories, use five small event jobs in one shared environment. Each job has one repository in its KEDA metadata, a unique label (aca-rahulsite, aca-stock, etc.), and the same immutable runner image. This is simpler and safer than building a dispatcher.

## Build and deploy separation

Azure Container Apps jobs do not support Docker-in-Docker. Keep Docker build, image scanning and ACR push on GitHub-hosted runners. Publish an immutable image digest. Use the ACA runner only to deploy that digest or deploy packages.

| Workload | Runner |
|---|---|
| PR checks, tests, scans | GitHub-hosted |
| Docker build and push | GitHub-hosted |
| Terraform plan/apply | ACA when Azure/private access justifies it |
| Deploy existing image to ACA/Web App | ACA |
| Function package deployment | ACA where required |
| Private AKS deployment | ACA with VNet integration when required |

## Identities

| Principal | Purpose | Access |
|---|---|---|
| GitHub App | KEDA queue polling and runner registration | Installed only on selected private repos; Actions read, Administration read/write, Metadata read |
| ACA runner job | Executes one GitHub job | GitHub App key only; no broad Azure identity |
| GitHub OIDC deployment identity | Workflow authentication to Azure | Separate per repository and environment; least-privilege RBAC |
| Workload managed identity | Application runtime access | Only application dependencies |

The GitHub App and Azure deployment identity are separate principals and separate trust flows. The GitHub App private key is stored as an ACA job secret in the cost-first pilot. A Key Vault-backed secret flow can be added later if governance requires it, but adds service and possible networking costs.

## Scale policy

- Event trigger, min executions 0.
- Max executions 1 per repo during pilot.
- Parallelism 1; completion count 1.
- Retry limit 0.
- Polling interval 30 seconds.
- Replica timeout 3,600 seconds initially.
- Ephemeral runner accepts one job and exits.
- Increase concurrency only after queue latency, GitHub API rate limits, Azure quotas and costs have been measured.

Five jobs at max one each permit up to five concurrent runner containers. A per-job limit is not a platform-wide limit.

## Cost posture

Omit a permanent VM, dedicated runner ACR, Key Vault, private endpoint, NAT Gateway, VNet and Log Analytics workspace in the initial cost pilot. Use public GHCR and the Container Apps job secret. Set appLogsConfiguration destination to none for the pilot. For production, use an existing capped Log Analytics workspace and introduce private networking only when an actual workload requires it.

Azure Container Apps free grants are shared across the subscription. They are not per job or repository. Jobs are billed at active rates while executing. Supporting services can still incur charges.

## Security rules

- Private repositories only; public repos stay hosted.
- Never run fork PR code on this self-hosted runner.
- Use unique repo labels and protected Environments.
- Do not mount Docker sockets or use privileged containers.
- Do not grant a broad Azure managed identity to the runner.
- Use OIDC only in the deployment job.
- Pin the runner image by digest and tool versions.
- Rotate the GitHub App key.
- Use least-privilege Azure RBAC and namespace-scoped AKS permissions.
