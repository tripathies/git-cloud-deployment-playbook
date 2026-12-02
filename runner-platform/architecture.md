# Architecture and design decisions

## Objective

Provide on-demand, disposable Linux GitHub Actions runners for trusted deployment jobs across the private repositories in the tripathies personal account, with minimum always-on Azure cost.

## End-to-end flow

1. A trusted deployment workflow in a private repository queues a job with the aca-azure-deploy runner label.
2. KEDA's GitHub runner scaler queries only that repository using GitHub App authentication.
3. When a matching job is queued, KEDA starts an Azure Container Apps Event Job execution.
4. The runner container uses its user-assigned managed identity to read the GitHub App PEM from Key Vault.
5. Bootstrap creates a short-lived GitHub App JWT, exchanges it for an installation token and requests a short-lived repository runner registration token.
6. The runner registers against its fixed repository URL with --ephemeral, accepts one job and exits.
7. The deployment workflow independently requests a GitHub OIDC token and exchanges it with Microsoft Entra for short-lived Azure credentials.
8. Azure RBAC and, where applicable, Kubernetes RBAC restrict the deployment.
9. The ephemeral runner is deregistered and the Container Apps execution ends.

## Two separate trust flows

KEDA uses the GitHub App key to inspect queued jobs. The container uses the same GitHub App key to obtain a repository registration token. Both references should resolve from the same Key Vault secret. The private key is never stored in the repository, image, workflow or command-line argument.

The deployment job's GitHub OIDC token is exchanged through a federated credential. The Azure deployment identity is separate from the Container Apps bootstrap identity. The bootstrap identity reads the runner key; it does not receive subscription Contributor.

## Build and deploy split

| Stage | Runner | Reason |
|---|---|---|
| Pull-request validation | GitHub-hosted | Safe default for untrusted code |
| Unit tests, lint, SAST, dependency scan | GitHub-hosted | No Azure network needed |
| Docker build, SBOM, image scan, ACR push | GitHub-hosted | ACA Jobs do not support Docker-in-Docker |
| Terraform plan/apply | ACA where Azure/private-state access requires it | Azure identity and possible private network |
| Deploy an existing image digest | ACA | No local Docker daemon needed |
| Function package deployment | ACA where useful | Azure OIDC and target reachability |
| Private AKS deployment | ACA with VNet access | Private cluster API reachability |

Build once and deploy by immutable digest, not mutable latest tags.

## Network design

### Cost-first pilot

- Consumption Container Apps Environment.
- No customer-managed VNet unless private target access is required.
- Outbound HTTPS to GitHub and required download endpoints.
- Reuse an approved Log Analytics workspace where practical.
- Do not add NAT Gateway, Azure Firewall, private endpoints or private DNS zones solely for the pilot.

### Private-network phase

If private AKS, private state or private application endpoints are required:
- Use a dedicated delegated subnet for the Container Apps Environment.
- Add only necessary private endpoints and private DNS zones.
- Plan outbound internet egress explicitly. A private endpoint does not provide outbound internet access for GitHub.
- Price NAT Gateway / Azure Firewall before deployment; these can cost more than runner compute.
- Keep the runner subnet separate from application subnets.
- Test DNS, GitHub HTTPS, Key Vault and target connectivity from a real job.

## Personal account constraint

tripathies is a personal GitHub account. Use four repository-scoped jobs. Organization runner groups and a shared organization runner pool require repositories to be owned by a GitHub Organization. Repository migration is a governance decision, not a prerequisite.

## Non-goals

No always-on runner VM, no Kubernetes cluster to host runners, no public-repository execution, no Docker-in-Docker, no broad personal access token, and no single privileged identity for all tasks.
