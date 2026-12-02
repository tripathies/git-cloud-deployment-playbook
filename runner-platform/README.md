# Azure Container Apps ephemeral GitHub runners

**Cost-first shared platform for the private repositories owned by tripathies.**

## Decision

Use one Azure Container Apps Workload Profiles v2 environment on the Consumption profile and one event-driven Container Apps Job per eligible private repository. Each job uses KEDA's GitHub runner scaler, GitHub App authentication, a unique repository-specific runner label and an ephemeral runner process that accepts one job.

The connected GitHub inventory was checked on 2026-12-02: 16 repositories total, 4 private and 12 public. The current private allowlist is:
- tripathies/rahulsite — pilot first
- tripathies/Stock
- tripathies/Cloudedrivepro
- tripathies/infrastructure-deployments

The repository tripathies/tripathies is currently public and is excluded. Public repositories remain on GitHub-hosted runners. Re-check visibility before onboarding.

## Cost-first design

- One shared Container Apps environment.
- Four repository-scoped Event Jobs; one per private repository.
- Min executions 0; max executions 1 per repository during pilot.
- 1 vCPU / 2 GiB per runner.
- Public GHCR image pinned by digest; no dedicated runner ACR.
- GitHub App private key stored as a Container Apps job secret. No Key Vault or private endpoint in the cost pilot.
- Container Apps environment log destination is none in the pilot; production can use an existing capped Log Analytics workspace.
- Docker builds remain on GitHub-hosted runners. Container Apps jobs do not support Docker-in-Docker.
- Azure deployment uses GitHub OIDC. The runner bootstrap has no broad Azure managed identity.

The Container Apps free grants are shared across the subscription and calendar month, not per repository. Event-job compute is billed at active rates while jobs execute. Other Azure resources can still incur charges.

## Architecture and trust boundaries

See [architecture.md](architecture.md), [repository-scope.md](repository-scope.md), [security.md](security.md), [orchestration.md](orchestration.md), [cost-controls.md](cost-controls.md), [operations-runbook.md](operations-runbook.md) and [REFERENCES.md](REFERENCES.md).

## Implementation files

| Path | Purpose |
|---|---|
| infra/main.bicep | Shared environment and one KEDA event job per configured repository |
| infra/deploy.sh | Secure local deployment wrapper; creates a temporary mode-0600 parameter file |
| container/Dockerfile | Non-secret runner image with pinned runner checksum and Azure CLI package |
| container/entrypoint.py | GitHub App JWT, installation token, registration token and ephemeral runner lifecycle |
| workflows/build-runner-image.yml | Reference build workflow; active workflow is .github/workflows/build-aca-runner-image.yml |
| workflows/runner-smoke-test.yml | Manual smoke-test template for the private pilot repository |
| docs/operations.md | Provisioning, security, cost and troubleshooting |
| docs/repository-onboarding.md | Private repository onboarding |

## Runner lifecycle

1. A trusted deployment workflow queues with the exact repository-specific label.
2. KEDA polls only that repository using GitHub App authentication and ETags.
3. Container Apps starts one Event Job execution.
4. Entrypoint generates a short-lived GitHub App JWT, installation token and runner registration token.
5. Runner registers with --ephemeral and accepts one job.
6. GitHub deregisters the runner after the job; ACA execution stops.

## Important boundaries

- Public repositories and fork-originated pull requests must never use this runner.
- Keep PR validation, tests, scans, Docker builds and image pushes on GitHub-hosted runners.
- The runner image must be public in GHCR for anonymous ACA pulls; publish no credentials in the image.
- Use a digest, not a mutable image tag.
- No Docker socket, privileged container, persistent volume or broad Azure identity.
- Protected GitHub Environments and repository/environment-specific Azure OIDC identities are required for deployments.

## Status

The Bicep, image Dockerfile, bootstrap code, build workflow and operational documentation are in this repository. Azure resources, GitHub App, App installation, secrets and federated credentials have not been created. Start with rahulsite only, validate the pilot, then add the other three private repositories.
