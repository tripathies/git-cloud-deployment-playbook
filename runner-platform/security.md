# Security baseline

## Principal separation

| Principal | Purpose | Minimum intended access |
|---|---|---|
| GitHub App | KEDA queue inspection and runner registration | Repository Actions read, Administration read/write, Metadata read; installed only on selected private repos |
| ACA bootstrap UAMI | Runner reads bootstrap secret | Key Vault Secrets User on required vault/secret; no subscription Contributor |
| Registry identity | Pull image if private registry used | AcrPull or applicable repository-reader role only |
| GitHub OIDC plan identity | Terraform plan | Target read access plus required state blob access |
| GitHub OIDC apply identity | Terraform apply | Narrow resource write scope plus state access |
| GitHub OIDC workload identity | Application / AKS deployment | Resource-specific deploy permission and namespace-scoped Kubernetes access |
| Runtime identity | Deployed application | Only its own downstream data-plane permissions |

Never give the runner bootstrap UAMI Owner, User Access Administrator or broad subscription Contributor.

## GitHub App

Create a dedicated App such as tripathies-aca-ephemeral-runners:
- Install only on rahulsite, Stock, Cloudedrivepro and infrastructure-deployments.
- Repository permissions: Actions Read, Administration Read and write, Metadata Read.
- Disable webhooks if polling is the only mechanism.
- App ID and installation ID are non-secret configuration.
- Store the PEM private key in Key Vault.
- Rotate keys with an overlap window: add replacement, update references, verify queue detection and registration, then revoke old key.
- Do not use a permanent PAT as the scaler credential.
- Never install this app on public repositories.

KEDA's GitHub runner scaler documentation specifies GitHub App authentication and these repository permissions. Validate against the selected KEDA / Container Apps runtime version.

## Key Vault and managed identity

- Use a user-assigned managed identity on each job (or shared UAMI for the initial pilot).
- Grant Key Vault Secrets User only at the required vault/secret scope.
- Use Container Apps Key Vault secret references; never put PEM material in Terraform state, CLI arguments, repository variables or GitHub secrets.
- Restrict vault networking according to policy; private endpoint and DNS are a separate costed phase.
- Never print environment variables, PEM content, JWTs, installation tokens or registration tokens.

The GitHub App private key is a control-plane secret, not the Azure deployment credential.

## Ephemeral runner controls

- Register with --ephemeral --unattended.
- One job per runner.
- --disableupdate is allowed only when the runner version is updated through a controlled image/bootstrap process. Monitor GitHub's runner update support window and deprecation notices.
- No Docker socket, privileged mode or persistent writable volume.
- Run as non-root.
- Do not share workspaces between executions.
- Set hard execution timeout and zero automatic retries for the pilot.
- Forward diagnostic logs externally before execution teardown.
- Keep runner labels explicit and unique to deployment jobs.

## Workflow trust

- Pull-request jobs, especially fork PRs, remain on GitHub-hosted runners.
- ACA labels are only for trusted deployment jobs on protected branches or manual workflow_dispatch.
- Production uses protected GitHub Environments and approval.
- Minimal workflow permissions: contents: read; id-token: write only on Azure deployment job.
- Pin third-party Actions to reviewed full commit SHAs.
- Protect workflow, runner-platform and IaC paths with CODEOWNERS / required review.
- Do not expose the GitHub App PEM to workflow steps. It is needed only during runner bootstrap.

## Azure OIDC

Use a separate Azure deployment identity. Configure issuer, audience and exact subject. For GitHub Environment the subject is:

    repo:OWNER/REPOSITORY:environment:ENVIRONMENT_NAME

Separate dev and prod identities where practical. Scope Azure RBAC to the target resource group/resource. For AKS use non-admin credentials and least-privilege Kubernetes RBAC. Do not use cluster-admin as a deployment shortcut.

## Residual risk

A self-hosted runner executes workflow code with the permissions and network access of its job. Ephemeral containers reduce persistence between jobs but do not protect secrets from malicious code in the current job. Workflow review, branch protection, environment approvals and narrow RBAC are mandatory controls.
