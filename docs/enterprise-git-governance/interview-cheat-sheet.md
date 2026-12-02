# Enterprise Git and CI/CD — Interview Cheat Sheet

## 20-second architecture answer
"I use GitHub as the source of truth for application code, IaC, policies and pipeline definitions. Developers use short-lived branches and PRs. The PR template captures business, risk, cost, tests and rollback evidence; Copilot guidance is advisory; CODEOWNERS routes changes to accountable teams; rulesets enforce required checks and approvals. Infrastructure and application use separate delivery streams. Workflows authenticate using OIDC, Terraform uses remote state, and immutable artifacts are promoted to protected environments after approval."

## Four-stage governance
Self-check = PR template. AI guidance = Copilot instructions. Human routing = CODEOWNERS. Enforcement = rulesets and required checks.

## Caller YAML
name → on → branches → paths → jobs → uses → secrets → with.
Change deploy_type, working_dir, environment and target values. The reusable workflow declares workflow_call and calls specialised target flows.

## IaC vs application
- IaC: Terraform/Bicep; fmt, validate, policy and plan; saved plan and remote state; approved apply.
- App: lint, test, build, scan; package/image digest; staging smoke test; approved promotion.

## OIDC
"GitHub requests a short-lived OIDC token. The cloud validates issuer, subject and audience against a federated credential. The workflow receives a cloud token limited by Azure RBAC, AWS IAM or GCP IAM. No long-lived static cloud secret is required."

## Private runner
"When hosted runners cannot reach private endpoints, use a private VNet-connected self-hosted runner. For elastic execution, Azure Container Apps Jobs can run ephemeral GitHub runners triggered by queued jobs. A GitHub App issues short-lived registration tokens; Key Vault stores the private key; managed identity retrieves it; the runner registers with --ephemeral. Logs are exported before teardown. GitHub OIDC is separately used for Azure access."

Do not claim scale-to-zero makes the entire platform free or that creating a Container Apps Job automatically configures GitHub App registration and KEDA scaling.

## Common challenge questions
1. Why is CODEOWNERS insufficient by itself?
2. How does Environment approval differ from PR approval?
3. Why remote Terraform state and locking?
4. Why does OIDC not replace cloud RBAC?
5. Why protect Terraform plan artifacts?
6. Why separate IaC and app trust boundaries?
7. Why promote the same image digest?
8. What happens if approval is rejected?
9. When is a private runner needed?
10. How do you trace a PR to production?
