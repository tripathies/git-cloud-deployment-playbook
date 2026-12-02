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
| secrets | Which named credentials are passed? |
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
          acr_name: ""
        secrets: inherit

This is a learning shape. Prefer explicit named secrets when possible rather than inheriting every caller-visible secret. For Azure OIDC, client, tenant and subscription IDs are identifiers; store them as variables where policy permits. The runtime OIDC token is short-lived and is not a stored client secret.

## Four values to learn

| Target | paths | deploy_type | working_dir | Target inputs |
|---|---|---|---|---|
| Azure IaC | infra/** | terraform | infra/environments/dev | backend and environment |
| Container App | apps/mcp-rag-server/** | containerapp | apps/mcp-rag-server | azure_rg, app_name, acr_name |
| Web App | apps/portal-webapp/** | webapp | apps/portal-webapp | azure_rg, app_name |
| Function | apps/doc-chunker-func/** | functionapp | apps/doc-chunker-func | azure_rg, app_name |

## Master reusable workflow

The master file is .github/workflows/_master-template.yml. It declares on: workflow_call, typed inputs and a defined secret contract. It validates deploy_type, working_dir and environment, then routes to specialised reusable workflows:
- reusable-terraform.yml
- reusable-containerapp.yml
- reusable-webapp.yml
- reusable-function.yml

Keep specialised workflows separate. Terraform state/apply, Web App package/slot, Function ZIP layout and container build/push/revision have different controls. A single enormous conditional YAML hides those differences and is harder to review.

GitHub reusable workflow YAML files must be directly under .github/workflows/; nested subdirectories are not supported for reusable workflow discovery.

## Safe lifecycle

**Pull request:** credential-free validation and required checks.  
**Trusted release plan:** environment-specific OIDC plan identity and remote state.  
**Production apply:** a protected environment, designated approvers and separate apply identity; apply the exact saved plan from the trusted run.  
**Application release:** build once, stage and validate, approve, then promote the same artifact or image digest.

Do not assume a plan created from an untrusted PR can safely be applied after merge without validating commit, artifact provenance, state freshness and approval timing.

## Target-specific responsibilities

- Terraform: fmt, init, validate, policy scan, remote plan, approval, exact-plan apply, state concurrency and drift check.
- Container App: build/scan, commit-SHA tag, push to ACR, record digest, deploy digest, verify revision and rollback.
- Web App: clean install, test, build, package, staging slot, smoke test, approval and slot swap or same-package promotion.
- Function App: runtime-specific build, ZIP/package layout, deploy, then verify trigger, storage, identity and networking.

## OIDC trust

The cloud federated credential must match the GitHub issuer, subject and audience. The OIDC identity is still constrained by Azure RBAC, AWS IAM or GCP IAM. Backend state access may require permissions separate from resource deployment permissions.
