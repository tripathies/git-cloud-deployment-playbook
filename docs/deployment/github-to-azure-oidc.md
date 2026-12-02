# GitHub Actions to Azure: OIDC trust and permissions

This is the cloud-side connection. GitHub Actions receives a short-lived OpenID Connect token. Microsoft Entra validates it against a federated credential on a user-assigned managed identity. Azure RBAC then authorizes specific operations.

Preferred pattern: GitHub Actions OIDC → Microsoft Entra user-assigned managed identity → Azure RBAC. Do not use a long-lived client secret, publish profile or storage access key for normal CI/CD.

## 1. Trust flow

1. A workflow starts in a specific repository, branch, tag or GitHub Environment.
2. The job requests an OIDC token using permissions: id-token: write.
3. azure/login exchanges that token with Microsoft Entra.
4. Entra checks issuer, audience and subject against the identity's federated credential.
5. Azure issues an access token for the identity.
6. Azure RBAC determines which resources the job can change.

id-token: write permits requesting a GitHub OIDC token; it does not grant Azure permissions by itself.

## 2. Prepare GitHub Environments first

In the repository, open Settings → Environments and create protected environments that match the workflows. Suggested names:

| Environment | Purpose | Protection |
|---|---|---|
| dev-plan | Terraform plan/read identity | No production approval; restricted branch if appropriate |
| dev | Development infrastructure apply | Team review / controlled branch |
| container-build | Build and push image to ACR | Trusted branches only |
| staging | Web App staging deployment | Staging checks |
| production | Web App / Function production release | Required reviewers; prevent self-review where available |
| aks-dev | AKS development deployment | Trusted branch |
| aks-prod | AKS production deployment | Required reviewers and main-only deployment |

Use the exact environment name in both the workflow environment property and the federated credential subject. The strings are case-sensitive.

## 3. Create a user-assigned managed identity

An Azure administrator creates a separate identity for each trust boundary. At minimum, separate plan from apply, image-build from runtime deployment, and production from non-production. One identity per application/environment is stronger isolation.

Example Azure CLI bootstrap (run by an administrator in the correct tenant and subscription):

    az login --tenant <TENANT_ID>
    az account set --subscription <SUBSCRIPTION_ID>

    az group create --name rg-github-identity-bootstrap --location centralindia

    az identity create \
      --resource-group rg-github-identity-bootstrap \
      --name id-gha-git-cloud-dev

    az identity show \
      --resource-group rg-github-identity-bootstrap \
      --name id-gha-git-cloud-dev \
      --query "{clientId:clientId,principalId:principalId,id:id}" \
      --output table

Record the clientId, principalId and resource ID in the approved identity inventory. The client ID is used by azure/login; the principal ID is used for Azure role assignments. These are identifiers, not secrets.

## 4. Add the federated credential

For an environment-scoped workflow, the GitHub subject is:

    repo:tripathies/git-cloud-deployment-playbook:environment:dev

The issuer and audience are:

    issuer:   https://token.actions.githubusercontent.com
    audience: api://AzureADTokenExchange

Create the trust:

    az identity federated-credential create \
      --name github-dev-environment \
      --identity-name id-gha-git-cloud-dev \
      --resource-group rg-github-identity-bootstrap \
      --issuer https://token.actions.githubusercontent.com \
      --subject repo:tripathies/git-cloud-deployment-playbook:environment:dev \
      --audiences api://AzureADTokenExchange

Subject matching matters. If the workflow job declares environment: dev, Entra expects the environment subject above. If it does not use a GitHub Environment, the subject is normally branch-based, for example repo:tripathies/git-cloud-deployment-playbook:ref:refs/heads/main. Configure the exact subject that GitHub issues. Do not create a broad wildcard trust unless your security architecture explicitly approves it.

Repeat with an identity and matching subject for each protected environment / role boundary.

## 5. Assign least-privilege Azure roles

Assign roles at the narrowest practical scope: resource, resource group, namespace or state container. The following is a design baseline; validate the precise operations required by the selected Terraform providers and Azure features.

| Identity purpose | Typical permission | Scope |
|---|---|---|
| Terraform plan | Reader plus Storage Blob Data Contributor for state/lock operations | Target resource read scope and state container |
| Terraform apply | Contributor | Target resource group; avoid subscription-wide Contributor unless justified |
| ACR image build | AcrPush, or the registry's supported repository-writer role for its permission mode | Target ACR |
| Web App / Function deployment | Website Contributor | Specific App Service / Function App |
| Container Apps deployment | Required Container App write permissions; ACR push permission for build identity | Target Container App / resource group and ACR |
| AKS deployment | Azure Kubernetes Service Cluster User Role plus Azure Kubernetes Service RBAC Writer | Cluster for user credentials; namespace scope for writes when Azure RBAC for Kubernetes is enabled |

The AKS kubelet / workload identity that pulls images needs read access to ACR (commonly AcrPull, or the equivalent repository-reader role in an ABAC-enabled registry). Do not give the GitHub deployment identity cluster-admin merely to make kubectl apply work.

Example role assignment (administrator privilege required):

    az role assignment create \
      --assignee-object-id <IDENTITY_PRINCIPAL_ID> \
      --assignee-principal-type ServicePrincipal \
      --role Contributor \
      --scope <TARGET_RESOURCE_GROUP_RESOURCE_ID>

For the Terraform backend, grant plan/apply identities the required data-plane permissions on the state container, normally Storage Blob Data Contributor when using Azure AD data-plane authentication. Control-plane Contributor alone is not a substitute for blob data access.

## 6. Configure GitHub Environment variables

In Settings → Environments → select environment → Environment variables, define non-secret values:

| Variable | Meaning |
|---|---|
| AZURE_CLIENT_ID | Federated identity client ID for this job |
| AZURE_PLAN_CLIENT_ID | Read/plan identity client ID |
| AZURE_APPLY_CLIENT_ID | Infrastructure apply identity client ID |
| AZURE_ACR_BUILD_CLIENT_ID | Identity that pushes images |
| AZURE_WORKLOAD_DEPLOY_CLIENT_ID | Identity that updates Container Apps |
| AZURE_WEBAPP_DEPLOY_CLIENT_ID | Web App deploy identity |
| AZURE_FUNCTION_DEPLOY_CLIENT_ID | Function App deploy identity |
| AZURE_AKS_DEPLOY_CLIENT_ID | AKS deployment identity |
| AZURE_TENANT_ID | Microsoft Entra tenant ID |
| AZURE_SUBSCRIPTION_ID | Target subscription ID |
| AZURE_LOCATION | Approved Azure region |
| AZURE_RESOURCE_GROUP | Workload resource group |
| ACR_NAME | Azure Container Registry resource name, not login server |
| ACR_LOGIN_SERVER | Example: contosoregistry.azurecr.io |
| TFSTATE_RESOURCE_GROUP | Resource group containing Terraform state storage |
| TFSTATE_STORAGE_ACCOUNT | State storage account name |
| TFSTATE_CONTAINER | Blob container name |
| TFSTATE_KEY | Unique state key for this environment |
| AKS_CLUSTER_NAME | Target AKS cluster |
| AKS_NAMESPACE | Kubernetes namespace, for example sample-app |
| AKS_DEPLOYMENT_NAME | Kubernetes Deployment name |
| AKS_CONTAINER_NAME | Container name inside the Deployment |

Set only variables required by workflows in a given Environment. Prefer environment-scoped variables over repository-wide values where dev and prod differ.

These values are IDs and configuration, not client secrets. Do not create AZURE_CLIENT_SECRET for an OIDC workflow. GitHub Environment approvers and branch restrictions are configured in GitHub Settings, not by YAML alone.

## 7. OIDC login pattern

Every job that calls Azure needs its own Azure login step and id-token: write permission:

    permissions:
      contents: read
      id-token: write

    steps:
      - uses: actions/checkout@v4

      - name: Azure login with OIDC
        uses: azure/login@v2
        with:
          client-id: <client-id-from-GitHub-Environment>
          tenant-id: <tenant-id-from-GitHub-Environment>
          subscription-id: <subscription-id-from-GitHub-Environment>

The repository workflows pin many actions to commit SHAs. Keep that supply-chain control when updating them; the short version above illustrates the authentication contract, not the repository's pinning standard.

## 8. Remote Terraform state bootstrap

The backend must exist before terraform init can use it. A privileged bootstrap administrator creates a dedicated Storage Account and blob container once per approved state boundary:

    az group create --name <STATE_RESOURCE_GROUP> --location <REGION>

    az storage account create \
      --name <GLOBALLY_UNIQUE_STORAGE_NAME> \
      --resource-group <STATE_RESOURCE_GROUP> \
      --location <REGION> \
      --sku Standard_LRS \
      --kind StorageV2 \
      --allow-blob-public-access false \
      --min-tls-version TLS1_2

    az storage container create \
      --name tfstate \
      --account-name <GLOBALLY_UNIQUE_STORAGE_NAME> \
      --auth-mode login

Enable the storage account's approved security baseline (secure transfer, public network access policy, private endpoint where required, logging/diagnostics, recovery/soft delete and encryption). Grant only GitHub plan/apply identities state-container data access. Configure use_oidc = true and use_azuread_auth = true in the backend; do not put storage account keys in GitHub.

## 9. Troubleshooting map

| Symptom | Likely cause |
|---|---|
| AADSTS no matching federated identity record | Issuer, audience, subject, repository case or Environment name mismatch |
| azure/login succeeds but Terraform gets 403 | RBAC role or scope missing; provider needs an operation not granted to identity |
| Terraform cannot read/write state | Backend not bootstrapped, wrong key/container, or missing Blob data-plane role |
| ACR push is denied | Build identity lacks push permission or registry uses a different permission mode |
| Container starts but image pull fails | AKS/Container Apps runtime identity lacks ACR pull rights |
| kubectl unauthorized | Missing Cluster User role, wrong kubelogin mode, or Kubernetes RBAC mapping |
| AKS API server timeout | Runner cannot reach API server; use a network-connected private runner for private clusters |
| Deployment gets 403 after Azure login | Azure authentication worked; target service RBAC is still missing |

Never solve a 403 by permanently assigning Owner or cluster-admin. Identify the denied operation and grant the narrow role at the required scope.


## 10. Environment-specific variables and matching federated subjects

Use environment-scoped variables so a development job cannot silently deploy to production. The workflow `environment:` determines the GitHub OIDC subject. For the shared image-build environment, the subject is:

    repo:tripathies/git-cloud-deployment-playbook:environment:container-build

For other jobs, create a federated credential with the exact environment name, for example `dev-plan`, `dev`, `prod-plan`, `prod`, `aks-dev`, `aks-prod`, `webapp-container-dev` or `webapp-container-prod`. The issuer, audience and subject must match the token presented by that workflow.

### Terraform release variables

Set these values in both the plan and apply Environment for each target (dev-plan + dev; prod-plan + prod). Keep target configuration identical across each pair. Only identity client ID and permissions should differ.

| Variable | Purpose |
|---|---|
| `AZURE_RESOURCE_GROUP_NAME` | Resource Group Terraform will create |
| `AZURE_LOCATION` | Approved Azure region |
| `AZURE_SUBSCRIPTION_ID` | Target subscription |
| `AZURE_TENANT_ID` | Microsoft Entra tenant |
| `ACR_NAME` | Globally unique registry name (5–50 alphanumeric characters) |
| `ACR_SKU` | Basic for learning dev; select an approved production SKU |
| `TF_VAR_TAGS` | Terraform `map(string)` encoded as a JSON object string |
| `TFSTATE_RESOURCE_GROUP` | Resource Group containing state Storage Account |
| `TFSTATE_STORAGE_ACCOUNT` | Existing state Storage Account |
| `TFSTATE_CONTAINER` | Existing blob container, for example `tfstate` |
| `TFSTATE_KEY` | Unique state blob key; separate key for each environment |

The plan identity needs target read access and required state blob data-plane permissions. The apply identity needs narrowly scoped resource write permissions plus state access. The Storage Account and container must exist before Terraform runs. The backend uses OIDC and Microsoft Entra data-plane authentication; see [Terraform azurerm backend](https://developer.hashicorp.com/terraform/language/backend/azurerm).

### Shared container-build Environment

The `container-build` Environment is used by the Container Apps, AKS and App Service custom-container examples. Set:

- `AZURE_ACR_BUILD_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`
- `ACR_NAME` (registry resource name)
- `ACR_LOGIN_SERVER` (for example `example.azurecr.io`)
- `ACR_IMAGE_NAME` (repository/image name, for example `sample-api`)

The identity requires push permission only on the target registry. Use `AcrPush` with classic RBAC registry permissions; use `Container Registry Repository Writer` with a suitable repository condition for an ABAC-enabled registry. The legacy `AcrPush` role is not honored for ABAC-enabled repository permissions. See [ACR ABAC repository permissions](https://learn.microsoft.com/en-us/azure/container-registry/container-registry-rbac-abac-repository-permissions).

### AKS target Environments

For `aks-dev` / `aks-prod`, set `AZURE_AKS_DEPLOY_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `AZURE_RESOURCE_GROUP`, `AKS_CLUSTER_NAME`, `AKS_NAMESPACE` and `AKS_DEPLOYMENT_NAME`. The deployment identity needs **Azure Kubernetes Service Cluster User Role** on the cluster to retrieve non-admin user credentials and namespace-scoped Kubernetes write access.

Do not automatically assign the built-in **Azure Kubernetes Service RBAC Writer** role without reviewing its permissions. Microsoft documents that it can read Secrets and run Pods as any ServiceAccount in the namespace; at cluster scope it spans namespaces. Prefer a custom role / Kubernetes Role with only the Deployment, ReplicaSet, Pod and Service operations required by the release. Never assign cluster-admin to make a deployment pass. See [Azure built-in container roles](https://learn.microsoft.com/en-us/azure/role-based-access-control/built-in-roles/containers).

The AKS kubelet identity needs image-pull permission. Use `AcrPull` when ACR uses classic RBAC registry permissions. When ACR uses `RBAC Registry + ABAC Repository Permissions`, use `Container Registry Repository Reader` with a suitable repository condition; `AcrPull` is not honored in that mode, and `az aks --attach-acr` does not configure the ABAC role. See [AKS–ACR integration](https://learn.microsoft.com/en-us/azure/aks/cluster-container-registry-integration).

### App Service custom-container target Environments

For `webapp-container-dev` / `webapp-container-prod`, set `AZURE_WEBAPP_CONTAINER_DEPLOY_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `AZURE_RESOURCE_GROUP`, `WEBAPP_NAME`, `WEBSITES_PORT` and `HEALTH_URL`. The GitHub identity configures/restarts the specific Linux Web App. The Web App's own managed identity separately needs ACR image-pull permission: `AcrPull` for classic RBAC registry permissions or `Container Registry Repository Reader` for ABAC repository permissions. The image-build identity, GitHub deploy identity and Web App runtime identity are three separate principals. See [App Service custom containers](https://learn.microsoft.com/en-us/azure/app-service/configure-custom-container).
