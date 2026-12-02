# Security baseline

## Principals and trust boundaries

| Principal | Purpose | Minimum intended access |
|---|---|---|
| GitHub App | KEDA queue inspection and runner registration | Repository Actions read, Administration read/write, Metadata read; installed only on four private repositories |
| ACA job secret | Holds GitHub App PEM for KEDA and bootstrap | Secret is available only to the configured scaler and runner job; rotate and redeploy |
| GitHub OIDC deployment identity | Workflow authentication to Azure | Separate per repository and environment; least-privilege RBAC |
| Workload managed identity | Deployed application access | Only application-specific data-plane permissions |

The cost-first pilot deliberately does not assign a broad Azure managed identity to the runner. The workflow's GitHub OIDC token is exchanged for a separate Azure deployment identity only when a deployment job requires Azure access.

## GitHub App

Create a dedicated App:
- Install only on rahulsite, Stock, Cloudedrivepro and infrastructure-deployments.
- Repository permissions: Actions Read, Administration Read and write, Metadata Read.
- Disable webhooks if polling is the only mechanism.
- App ID and installation ID are non-secret configuration.
- Store the PEM private key as a Container Apps job secret.
- Rotate by deploying the replacement secret, verifying scaler polling and registration, then revoking the old key.
- Do not use a permanent PAT.
- Never install this App on public repositories.

KEDA's GitHub runner scaler documents GitHub App authentication and these repository permissions. Validate against the current KEDA runtime used by Container Apps.

## Secret storage

Pilot: use a Container Apps job secret named github-app-private-key. It is supplied through a secure deployment parameter, stored by the Container Apps control plane and referenced by both KEDA auth and the runner bootstrap. Never put it in Terraform state, CLI history, repository variables, workflow logs or the image.

Optional production upgrade: move the PEM to Key Vault and use a user-assigned managed identity plus Container Apps Key Vault secret references. This adds Key Vault operations and possibly private networking costs. Do it when policy requires central secret lifecycle/audit, not by default for a cost pilot.

## Ephemeral runner controls

- Register with --ephemeral --unattended.
- One job per runner.
- --disableupdate only with a controlled runner image update process and monitoring of GitHub's supported runner versions.
- No Docker socket, privileged mode or persistent writable volume.
- Run as non-root.
- No workspace sharing between executions.
- Hard execution timeout; zero automatic retries during pilot.
- Do not print environment variables, PEM, JWTs, installation tokens or registration tokens.
- Use unique labels per repository.

## Workflow trust

- Pull-request jobs, especially fork PRs, remain on GitHub-hosted runners.
- ACA labels only for trusted deployment jobs on protected branches or manual workflow_dispatch.
- Production uses protected GitHub Environments and approvals.
- Minimal permissions: contents: read; id-token: write only on Azure deployment job.
- Pin third-party Actions to reviewed full commit SHAs.
- Protect workflow, runner-platform and IaC paths with CODEOWNERS and required review.
- The GitHub App PEM must never be exposed to workflow steps; it is used only during runner bootstrap.

## Azure OIDC

Use separate Azure deployment identities per repository/environment where practical. Configure exact issuer, audience and subject. For a GitHub Environment the subject is:

    repo:OWNER/REPOSITORY:environment:ENVIRONMENT_NAME

Scope Azure RBAC to the target resource group/resource. For AKS use non-admin credentials and least-privilege Kubernetes RBAC. Do not use cluster-admin as a shortcut.

## Residual risk

An ephemeral runner executes arbitrary workflow code with the permissions and network access of that job. Ephemeral lifecycle reduces persistence between jobs; it does not protect credentials from malicious code within the current job. Branch protection, workflow review, Environment approvals and narrow RBAC are mandatory.
