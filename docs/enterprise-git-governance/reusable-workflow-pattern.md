# Reusable GitHub Actions: Caller YAML and Master Template

## Memory sequence

**name → on → branches → paths → jobs → uses → secrets → with**

| Section | Question |
|---|---|
| name | What workflow is this? |
| on | Which event triggers it? |
| branches | Which branch is in scope? |
| paths | Which changed files matter? |
| jobs | Which job executes? |
| uses | Which reusable workflow is called? |
| secrets | Are any actual sensitive values required by the target? |
| with | Which typed parameters select the deployment? |

## Caller example

    name: Deploy portal Web App
    on:
      push:
        branches: [main]
        paths: ["apps/portal-webapp/**"]
    permissions:
      contents: read
      id-token: write
    jobs:
      deploy:
        uses: ./.github/workflows/_master-template.yml
        with:
          deploy_type: webapp
          working_dir: apps/portal-webapp
          environment: production
          azure_rg: rg-portal-prod
          app_name: webapp-portal-prod

The Azure OIDC templates do not use a stored client secret. Azure client ID, tenant ID and subscription ID are identifiers supplied through GitHub Environment Variables. The runner requests a short-lived OIDC token at runtime. A true application password or third-party credential, if unavoidable, is passed explicitly as a named secret.

## Four values to learn

| Target | paths | deploy_type | working_dir | Target inputs |
|---|---|---|---|---|
| Azure IaC | infra/environments/dev/**, infra/modules/** | terraform | infra/environments/dev | Backend and environment |
| Container App | apps/mcp-rag-server/** | containerapp | apps/mcp-rag-server | azure_rg, app_name, acr_name |
| Web App | apps/portal-webapp/** | webapp | apps/portal-webapp | azure_rg, app_name |
| Function | apps/doc-chunker-func/** | functionapp | apps/doc-chunker-func | azure_rg, app_name |

For Terraform use dev or prod as the environment input because the example root folders and tfvars are named dev/prod. For workload release, use the GitHub Environment name such as staging or production.

## Master reusable workflow

The master file is .github/workflows/_master-template.yml. It declares on: workflow_call, typed inputs and validates deploy_type, working_dir and environment. It dispatches to reusable-terraform.yml, reusable-containerapp.yml, reusable-webapp.yml and reusable-function.yml.

Keep specialised workflows separate. Terraform state/apply, Web App package/slot, Function ZIP layout and container build/push/revision have different controls. A single enormous conditional YAML hides those differences.

All reusable workflow files must be directly under .github/workflows/. Files under examples/github-actions/callers/ are study examples only; GitHub does not auto-run them.

## Safe lifecycle

**Pull request:** credential-free validation and required checks.  
**Trusted IaC release:** environment-specific OIDC plan identity, remote state and saved plan.  
**Production apply:** protected environment approval, separate apply identity and exact saved plan from trusted run.  
**Application release:** build once, stage and validate, approve, then promote the same artifact or image digest.

Do not assume a plan produced from an untrusted PR can safely be applied after merge without validating commit identity, state freshness, artifact provenance and approval timing.

## Azure Environment Variables

| Environment | Required client ID variable | Other variables |
|---|---|---|
| dev-plan / prod-plan | AZURE_PLAN_CLIENT_ID | AZURE_TENANT_ID, AZURE_SUBSCRIPTION_ID |
| dev / prod | AZURE_APPLY_CLIENT_ID | AZURE_TENANT_ID, AZURE_SUBSCRIPTION_ID |
| container-build | AZURE_ACR_BUILD_CLIENT_ID | AZURE_TENANT_ID, AZURE_SUBSCRIPTION_ID |
| target Container App environment | AZURE_WORKLOAD_DEPLOY_CLIENT_ID | Tenant and subscription IDs |
| staging / production Web App | AZURE_WEBAPP_DEPLOY_CLIENT_ID | Tenant/subscription; STAGING_HEALTH_URL in staging |
| production Function App | AZURE_FUNCTION_DEPLOY_CLIENT_ID | Tenant and subscription IDs |

See environment-configuration.md for federated credential subject, RBAC boundaries and GitHub Environment setup.

## Target-specific responsibilities
- Terraform: fmt, init, validate, policy scan, remote plan, approval, exact-plan apply, state concurrency and manual drift check.
- Container App: build/scan, commit-SHA tag, push to ACR, record digest, deploy digest, verify revision and rollback.
- Web App: clean install, test, build, package, staging slot, smoke test, approval and slot swap.
- Function App: runtime-specific build, ZIP/package layout, deploy, then verify trigger, storage, identity and networking.

OIDC trust does not grant resource access on its own. Entra validates issuer, subject and audience; Azure RBAC grants resource access. Terraform backend state permissions are separate from resource deployment permissions.
