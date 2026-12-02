# Environment Configuration and Cloud Identity

The reusable workflows use GitHub Actions OIDC. They do not require a stored Azure client secret. Client IDs, tenant IDs and subscription IDs are identifiers, so configure them as GitHub Environment Variables rather than passwords.

## 1. GitHub Environments used by the templates

Create the environment names below and add protection to each environment according to its trust boundary:

- dev-plan and prod-plan — Terraform plan identities.
- dev and prod — Terraform apply identities.
- container-build — ACR image-push identity.
- staging — Web App staging deployment and health-check configuration.
- production — production Web App slot promotion, Function deployment or Container App deployment.

The reusable Terraform workflow derives the plan environment as <environment>-plan and the apply environment as <environment>. Protected reviewers, allowed branches and prevent-self-review are set in GitHub Settings, not in YAML.

## 2. Environment variables used by the workflows

| Variable | Environment | Purpose |
|---|---|---|
| AZURE_TENANT_ID | Each Azure environment | Entra tenant identifier |
| AZURE_SUBSCRIPTION_ID | Each Azure environment | Target subscription identifier |
| AZURE_PLAN_CLIENT_ID | dev-plan / prod-plan | Federated identity for Terraform planning |
| AZURE_APPLY_CLIENT_ID | dev / prod | Federated identity for Terraform apply |
| AZURE_ACR_BUILD_CLIENT_ID | container-build | Federated identity permitted to push to ACR |
| AZURE_WORKLOAD_DEPLOY_CLIENT_ID | Container App target environment | Federated identity to update the target Container App |
| AZURE_WEBAPP_DEPLOY_CLIENT_ID | staging / production | Federated identity for Web App slot deployment / promotion |
| AZURE_FUNCTION_DEPLOY_CLIENT_ID | production | Federated identity for Function package deployment |
| STAGING_HEALTH_URL | staging | URL used by the staging smoke test |

Environment-scoped variables with the same name can differ between dev and production. Set only the values needed in that environment. All variables should be owned by the platform/cloud identity team and reviewed as part of environment onboarding.

## 3. Azure federated credential

For each identity, configure a federated credential with:
- Issuer: https://token.actions.githubusercontent.com
- Audience: api://AzureADTokenExchange
- Subject: the exact repository and GitHub Environment or branch identity used by the workflow.

An environment-based subject normally follows this pattern:
repo:OWNER/REPOSITORY:environment:ENVIRONMENT_NAME

A branch-based subject normally follows:
repo:OWNER/REPOSITORY:ref:refs/heads/main

Use the exact subject for the calling repository and environment. Do not use a broad wildcard trust unless the organisation's identity policy explicitly permits it. The runtime OIDC token is short-lived and is not stored as a GitHub secret.

## 4. Permission separation

| Identity | Minimum practical scope |
|---|---|
| Terraform plan | Read resource metadata needed for planning; state read/write and locking permissions required by the backend |
| Terraform apply | State permissions plus only the resource write permissions required by the root stack |
| ACR build | Push to the intended ACR registry/repository; no broad subscription Owner |
| Container deployment | Update the target Container App and read required registry metadata |
| Web App deployment | Deploy to the specific App Service and staging slot |
| Function deployment | Deploy to the specific Function App and required deployment resource |
| Runtime managed identity | Access only the data/services required by the running workload |

Terraform Azure Blob state access is separate from resource deployment RBAC. Do not grant Owner or User Access Administrator unless the stack genuinely manages role assignments; scope that permission tightly.

## 5. Variables vs secrets

- Client ID, tenant ID, subscription ID, resource group, app name and registry name are identifiers/configuration, not passwords. Prefer GitHub Variables.
- Private keys, passwords, tokens and actual credentials belong in an approved secret manager such as Key Vault; avoid long-lived CI client secrets.
- Never log OIDC tokens or access tokens.
- Protect environment settings with an owner, change process and periodic access review.

## 6. Terraform backend prerequisites

Before a workflow can run, provision the Azure Storage Account and blob container through a separate bootstrap process. Configure network restrictions, RBAC, state locking and recovery. The Terraform example contains backend.hcl.example. Copy it to backend.hcl at deployment time and supply the correct account/container/key values. Never commit Terraform state or plan files.
