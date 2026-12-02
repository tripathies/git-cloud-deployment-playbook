# Operations, security and cost runbook

## Prerequisites

- Azure subscription and Microsoft.App resource provider registered.
- Azure CLI authenticated to the intended subscription.
- Permission to create the resource group, Container Apps environment and jobs.
- GitHub App installed on selected private repositories only.
- GitHub App ID, installation ID and PEM private key.
- Public GHCR runner image published and referenced by immutable digest. After the first successful push, change the GHCR package visibility to Public in GitHub Packages; otherwise an unauthenticated ACA pull fails. Never include credentials in the image.
- Runner image build requires an exact Actions Runner version, its verified SHA-256, and an exact Azure CLI apt package version for Ubuntu Noble. Terraform is installed by deployment workflows using a pinned setup action; AKS jobs install kubectl/kubelogin only when needed.

## GitHub App

Use a GitHub App, not a personal access token. Required repository permissions for KEDA's GitHub runner scaler are Actions read, Administration read/write and Metadata read. Install it only on private repositories that will use the platform. Disable webhooks. Keep App ID, installation ID and private key out of Git.

KEDA App authentication uses applicationID and installationID metadata plus the appKey authentication secret. The runner bootstrap uses the same App key to obtain a short-lived installation token and repository runner-registration token.

## Provisioning

\`\`\`bash
export AZURE_SUBSCRIPTION_ID="<subscription-id>"
export AZURE_RESOURCE_GROUP="rg-aca-gha-runners-dev"
export AZURE_LOCATION="centralindia"
export GITHUB_APP_ID="<app-id>"
export GITHUB_APP_INSTALLATION_ID="<installation-id>"
export GITHUB_APP_PRIVATE_KEY="$(cat /secure/path/github-app.private-key.pem)"
export RUNNER_IMAGE="ghcr.io/tripathies/aca-github-runner@sha256:<published-digest>"
export RUNNER_REPOSITORIES="rahulsite"
export RUNNER_MAX_EXECUTIONS_PER_REPOSITORY="1"

bash runner-platform/infra/deploy.sh
\`\`\`

The wrapper creates a temporary mode-0600 parameter file and removes it after deployment. Do not use shell tracing (set -x), paste keys into terminal history, or commit generated parameters. Start with only rahulsite. The current script pins the GitHub owner to tripathies; review that value before reuse for another account.

## Lifecycle

1. GitHub queues a job with its repository-specific custom label.
2. KEDA checks only that repository and label.
3. Container Apps starts an event-job execution.
4. Entrypoint creates a short-lived App JWT.
5. Entrypoint exchanges it for an installation token.
6. Entrypoint requests a repository runner-registration token.
7. Runner registers with --ephemeral, accepts one job and exits.
8. Container Apps execution completes and compute stops.

Never cache registration tokens or persist the workspace between executions.

## Cost controls

| Control | Pilot |
|---|---|
| Environments | One shared Workload Profiles v2 environment |
| Profile | Consumption only |
| Min executions | 0 |
| Max executions | 1 per repository |
| Parallelism | 1 |
| CPU / memory | 1 vCPU / 2 GiB |
| Timeout | 3,600 seconds |
| Retry | 0 |
| Poll interval | 30 seconds |
| Runner image | Public GHCR; no dedicated runner ACR |
| Key storage | ACA job secret; no Key Vault in pilot |
| Logs | Destination none in pilot; existing capped workspace for production |
| Network | No NAT/private endpoint unless required |

Container Apps Consumption monthly free grants per subscription: 180,000 vCPU-seconds, 360,000 GiB-seconds and 2 million HTTP requests. Jobs have no ingress and do not consume request grants. At 1 vCPU / 2 GiB, the CPU and memory grants each equal 50 hours if no other Consumption workload uses them. At 0.5 vCPU / 1 GiB, each equals 100 hours. These are theoretical ceilings, not dedicated allowances. Job compute is billed at active rates while executing.

Other cost-bearing items can include Log Analytics, Key Vault, ACR, private endpoints, NAT Gateway, VNet-related resources, egress and Dedicated workload profiles. Avoid these in the first cost pilot unless required.

Create Azure Cost Management budget alerts (for example 50%, 80%, 100%). Budgets are alerts, not hard spending caps. Review Cost Analysis by resource and meter, and check other workloads consuming the shared free grant.

## Security

- Private repositories only; public repos stay hosted.
- Repository-scoped GitHub App installation.
- Unique runner label per repository.
- Ephemeral runner, one job.
- Non-root container user.
- No Docker socket, privileged mode or broad Azure managed identity.
- GitHub OIDC for Azure deployment.
- Separate federated identity per repository and environment.
- Protected GitHub Environments for production.
- No fork PR execution on self-hosted runners.
- Pin image by digest and tool versions.
- Rotate App key and redeploy; revoke old key after validation.

## Logging

Pilot default is appLogsConfiguration destination none. This reduces ingestion charges but removes centralized console-log retention in Log Analytics. For production, attach an existing workspace, configure short retention and daily ingestion cap. Monitor job failures, KEDA scaler errors, GitHub API rate limits, queue wait, cold start, OIDC failures, RBAC denials and cost. Never log private keys, JWTs, installation tokens, runner registration tokens or OIDC tokens.

## Troubleshooting

| Symptom | Likely cause | Action |
|---|---|---|
| Job queued | Label mismatch | Match workflow label to Bicep label |
| No ACA execution | App installation/scaler auth | Check App ID, installation ID, key, permissions and repo selection |
| Runner registers, job waits | Repo URL or label mismatch | Check owner, repo and label env |
| Runner exits early | Runner version/dependency/token | Inspect execution result; rebuild pinned image |
| Azure login fails | OIDC permission or federated subject mismatch | Check id-token: write, issuer, audience and subject |
| Docker command fails | ACA jobs have no Docker daemon | Move build to hosted runner or remote builder |
| Private AKS unreachable | No VNet/private DNS path | Add VNet integration only when required |
| Costs exceed estimate | Shared grants consumed or ancillary resources | Inspect Cost Analysis by resource and meter |

## Rollback

1. Move deployment workflows back to ubuntu-latest.
2. Remove the ACA runner label from deployment jobs.
3. Delete per-repository Container Apps Jobs.
4. Remove the GitHub App installation where no longer needed.
5. Revoke the old App private key.
6. Delete the environment/resource group only after confirming no shared workload uses it.
7. Review Log Analytics, registry, network and Key Vault resources separately.
