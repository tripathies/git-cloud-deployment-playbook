# Shared Azure Container Apps GitHub Actions runner platform

## Decision

Use one Azure Container Apps Workload Profiles v2 environment on the Consumption profile, with one event-driven Container Apps Job per eligible private repository. Each job uses KEDA's GitHub runner scaler, GitHub App authentication, a unique runner label and an ephemeral runner process that accepts one job.

The connected GitHub inventory currently has five private repositories:
- tripathies/Stock
- tripathies/Cloudedrivepro
- tripathies/rahulsite
- tripathies/tripathies
- tripathies/infrastructure-deployments

Only these private repositories are eligible for self-hosted execution. Public repositories stay on GitHub-hosted runners. Re-check visibility before onboarding; do not use self-hosted runners for public code or untrusted fork pull requests.

## Cost-first decisions

- One shared Container Apps environment, not one environment per repository.
- Five small event-driven jobs, one per configured private repository.
- Scale minimum executions to zero; start with maximum one execution per repository.
- Start at 1 vCPU / 2 GiB.
- Use a public GHCR runner image pinned by digest; no dedicated runner ACR.
- Store the GitHub App private key as an encrypted Container Apps job secret for the pilot; no Key Vault or private endpoint initially.
- Disable Container Apps log ingestion in the cost pilot; use an existing capped workspace for production operations.
- Keep Docker builds on GitHub-hosted runners. Container Apps jobs do not support Docker-in-Docker.
- Use GitHub OIDC for Azure deployment. The runner itself does not need a broad Azure managed identity.

Container Apps free grants are shared across the subscription and calendar month, not per repository. Event-job compute is billed at active rates while executions run. Logs, networking, registries and other services can still cost money.

## Read next

- [Architecture and trust boundaries](architecture.md)
- [Operations, security and cost runbook](docs/operations.md)
- [Repository onboarding](docs/repository-onboarding.md)
- [Bicep infrastructure](infra/README.md)

## Implementation files

| Path | Purpose |
|---|---|
| infra/main.bicep | One environment and one KEDA event job per configured private repository |
| infra/deploy.sh | Secure deployment wrapper; reads secret from environment and removes temporary parameters |
| container/Dockerfile | Pinned Actions runner image build |
| container/entrypoint.py | GitHub App token exchange and ephemeral runner lifecycle |
| workflows/build-runner-image.yml | Hosted build and GHCR publication |
| workflows/runner-smoke-test.yml | Manual pilot test workflow template |

## Deployment boundary

These are implementation templates, not deployed Azure resources. The operator must create the GitHub App, install it on selected private repositories, supply credentials securely, publish a verified runner image, and deploy the Bicep template.

Start with only rahulsite. Add the other four private repositories after queue detection, one-job execution, deregistration and scale-to-zero are proven.

## Non-goals

- Public repository self-hosted execution.
- Docker daemon access or privileged containers.
- One shared runner registration across unrelated repositories.
- GitHub Organization-level runners: the current owner is a personal account.
- A guarantee of zero Azure spend.
