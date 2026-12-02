# Git-to-Cloud Deployment Playbook

**Enterprise Git governance · Infrastructure as Code · Reusable CI/CD · Controlled releases**

A practical study and interview playbook for an organisation-ready Git operating model and cloud delivery to Azure, AWS and GCP. It follows the Enterprise Git / IaC / Design Authority material in the source study document: repository structure, Caller YAML, reusable master workflow, four-stage PR funnel and ephemeral private runners.

> **Learning first. Production only after configuration.** Examples are templates. Replace team handles, cloud identities, environment values, paths, policies and deployment targets before running them.

## Shared ephemeral GitHub runner platform\n\nA cost-first Azure Container Apps runner platform is documented and templated under [runner-platform/](runner-platform/README.md). It targets all five currently private `tripathies` repositories with one shared Consumption environment and one event-driven job per repository. Public repositories remain on GitHub-hosted runners. The pilot starts with `rahulsite` only.\n\n## Developer-to-Azure deployment path

The playbook documents the full route from a developer workstation to Azure:

1. [VS Code to GitHub](docs/deployment/vscode-to-github.md) — sign in, clone, branch, commit, push and open a PR.
2. [GitHub to Azure OIDC](docs/deployment/github-to-azure-oidc.md) — create Entra federated identities, assign Azure RBAC, bootstrap Terraform state and configure GitHub Environments.
3. [Azure delivery paths](docs/deployment/azure-delivery-paths.md) — infrastructure release and target selection for Container Apps, source/package Web Apps, custom-container Web Apps, Functions and AKS.
4. [AKS runbook](docs/deployment/aks-runbook.md) — cluster prerequisites, ACR pull identity, kubelogin, namespace-scoped deployment and rollback.

![VS Code to GitHub to Azure delivery](diagrams/vscode-github-azure-delivery.svg)

The starter Terraform roots in `infra/environments/dev` and `infra/environments/prod` provision a Resource Group and ACR. They are deliberately not complete landing zones. The reusable AKS release workflow and manual entry point are `.github/workflows/reusable-aks.yml` and `.github/workflows/aks-release.yml`. The custom-container Web App path is in `.github/workflows/reusable-webapp-container.yml` and `.github/workflows/webapp-container-release.yml`.

## Azure Container Apps ephemeral runner platform

The cost-first implementation blueprint covers all currently private repositories under the personal GitHub account, with one repository-scoped ACA Event Job per repository. Public repositories remain on GitHub-hosted runners.

- [Runner platform overview](runner-platform/README.md)
- [Architecture and trust flows](runner-platform/architecture.md)
- [Repository scope and allowlist](runner-platform/repository-scope.md)
- [Security baseline](runner-platform/security.md)
- [KEDA orchestration](runner-platform/orchestration.md)
- [Cost controls](runner-platform/cost-controls.md)
- [Operations runbook](runner-platform/operations-runbook.md)

![Azure Container Apps ephemeral runner platform](runner-platform/diagrams/aca-runner-platform.svg)

The pilot starts with rahulsite only. Four repository-specific jobs are planned because this account is personal rather than a GitHub Organization. Keep image builds on GitHub-hosted runners: Azure Container Apps Jobs do not support Docker-in-Docker.

## Enterprise operating model

![Enterprise Git operating model](diagrams/enterprise-git-operating-model.svg)

The four governance stages are:

1. **Developer self-check** — PR template captures business context, GEAR/work item, risk, FinOps impact, evidence and rollback.
2. **AI-assisted review** — repository and path-specific Copilot instructions guide checks against architecture standards. Advisory only.
3. **Risk-based human routing** — CODEOWNERS maps protected paths to accountable owners.
4. **Organisation-enforced controls** — rulesets, required checks, required reviews, restricted bypass and protected environments enforce policy.

## Two independent delivery streams

![Infrastructure and application delivery streams](diagrams/two-stream-delivery.svg)

| Stream | Source | PR checks | Release | Destination |
|---|---|---|---|---|
| Infrastructure / IaC | `infra/**` | fmt, validate, policy scan, plan review | Protected apply of reviewed plan | Cloud foundation and platform resources |
| Application / workload | `apps/**` | lint, test, build, SAST/dependency checks | Promote the same artifact/image after approval | Web App, Function, Container App, Lambda, Cloud Run |

The streams share Git governance, identity, evidence and release controls. They do not need one monolithic deployment job.

## Enterprise repository structure

![Enterprise repository structure](diagrams/enterprise-repository-structure.svg)

```text
enterprise-platform/
├── .github/
│   ├── workflows/                 # All GitHub Actions YAML lives here
│   ├── ISSUE_TEMPLATE/             # Architecture / demand intake forms
│   ├── CODEOWNERS                  # Path-based review ownership
│   ├── copilot-instructions.md     # Repository-wide AI guidance
│   ├── instructions/               # Path-specific AI guidance
│   └── PULL_REQUEST_TEMPLATE.md    # Change evidence card
├── infra/
│   ├── bootstrap/                  # State and identity bootstrap
│   ├── modules/                    # Reusable IaC modules
│   └── environments/\n│       ├── dev/                    # Resource Group + ACR starter root\n│       └── prod/                   # Production-shaped Resource Group + ACR root
├── apps/
│   ├── mcp-rag-server/             # Container workload example
│   ├── portal-webapp/              # Web App example
│   ├── doc-chunker-func/           # Function App example
│   └── prompts/                    # Versioned prompts, if AI is in scope
├── apim/                           # API definitions and policies, if used
├── evals/                          # Golden datasets and evaluation gates
├── policies/                       # Policy-as-code guardrails
├── docs/                            # Architecture, ADRs and runbooks
├── diagrams/
├── examples/
├── gear-manifest.yaml.example
├── CONTRIBUTING.md
├── SECURITY.md
└── README.md
```

Optional folders such as `apim/`, `evals/` and `apps/prompts/` apply when those capabilities exist; do not create empty folders just to match a picture.

## The four governance files

| File / control | Purpose | Limitation |
|---|---|---|
| `.github/PULL_REQUEST_TEMPLATE.md` | Captures business, risk, cost, tests, architecture evidence, exceptions and rollback | Does not validate declarations |
| `.github/copilot-instructions.md` | Gives Copilot repository-wide guardrails | Does not block merges |
| `.github/CODEOWNERS` | Routes reviews to accountable teams | Requires a ruleset/branch rule to make review mandatory |
| GitHub Organization Rulesets | Enforces PR, review, status-check, branch and bypass policy | Configured in GitHub settings, not by committing YAML |

Also use `.github/ISSUE_TEMPLATE/gear-stage-gate-intake.yml` to capture architecture/build-vs-buy demand before implementation.

## GitHub-reserved paths vs organisation conventions

| Path | GitHub behaviour | Naming rule |
|---|---|---|
| `.github/workflows/` | Actions workflow discovery | Folder fixed; YAML filenames custom |
| `.github/ISSUE_TEMPLATE/` | Issue forms/templates discovery | Folder fixed; form filenames custom |
| `.github/CODEOWNERS` | Recognised ownership file | Exact uppercase filename, no extension |
| `.github/copilot-instructions.md` | Repository-wide Copilot instructions | Exact filename |
| `.github/instructions/` | Path-specific Copilot instructions | Folder fixed; file names and `applyTo` custom |
| `.github/PULL_REQUEST_TEMPLATE.md` | Recognised PR template | Exact name used in this standard |
| `.github/dependabot.yml` | Dependabot configuration | Exact path |
| `gear-manifest.yaml`, `infra/`, `apps/`, `apim/`, `evals/` | Organisation conventions | Organisation-defined |

## Reusable workflow pattern to remember

**name → on → branches → paths → jobs → uses → secrets → with**

A small Caller YAML selects the trigger and changed path, then passes:
- `deploy_type`: `terraform`, `containerapp`, `webapp`, `functionapp`
- `working_dir`: Terraform root or application source path
- `environment`: `dev`, `staging`, `production`
- `azure_rg`, `app_name`, `acr_name`: where the target needs them

The called workflow declares `on: workflow_call`. See [Caller and master workflow pattern](docs/enterprise-git-governance/reusable-workflow-pattern.md).

## Read the playbook

1. [Enterprise Git operating model](docs/enterprise-git-governance/operating-model.md)
2. [Repository structure and naming](docs/enterprise-git-governance/repository-structure.md)
3. [Four-stage PR governance funnel](docs/enterprise-git-governance/four-stage-pr-governance.md)
4. [File-by-file reference](docs/enterprise-git-governance/file-by-file-reference.md)
5. [Organisation settings runbook](docs/enterprise-git-governance/organization-settings.md)
6. [Reusable workflow pattern](docs/enterprise-git-governance/reusable-workflow-pattern.md)
7. [Private runner architecture](docs/enterprise-git-governance/private-runner-architecture.md)
8. [Branch and release strategy](docs/enterprise-git-governance/branch-and-release-strategy.md)
9. [Interview cheat sheet](docs/enterprise-git-governance/interview-cheat-sheet.md)
10. [Implementation roadmap](docs/enterprise-git-governance/implementation-roadmap.md)

## Organisation-level configuration is separate from repository files

Teams, repository roles, organisation rulesets, branch protection, environment approvers, Actions allowlists, runner groups, OIDC federation and cloud RBAC/IAM must be configured in GitHub and cloud settings.

**Personal-account limitation:** this repository is under a personal GitHub account. Example `@YOUR-ORG/team` CODEOWNERS handles and organisation-wide rulesets are templates. Team-based central governance requires an organisation-owned repository and real teams.

## Optional advanced pattern: ephemeral private runners

![Ephemeral private runner architecture](diagrams/ephemeral-private-runner.svg)

For private PaaS endpoints, private ACR/state or internal APIs, a hosted runner may lack network reachability. The source study describes Azure Container Apps Jobs with KEDA, a custom runner image, GitHub App registration token, `--ephemeral`, Key Vault and private VNet access. This is advanced, not mandatory for every repository. See [Microsoft Learn](https://learn.microsoft.com/en-us/azure/container-apps/tutorial-ci-cd-runners-jobs) and [GitHub ephemeral runner guidance](https://docs.github.com/en/actions/reference/runners/self-hosted-runners).

Scale-to-zero reduces idle runner compute; it does not make Key Vault, networking, logs, image storage, egress or active jobs free.

## Safe-use rules

- Never commit credentials, GitHub App private keys, Terraform state, plan files, secret tfvars, publish profiles or customer data.
- Prefer OIDC/workload federation and short-lived credentials.
- Separate plan and apply identities; use least privilege.
- Never expose privileged credentials to untrusted fork pull requests.
- Build once and promote the same artifact/image digest.
- Treat plan files as sensitive artifacts.
- Validate templates in a sandbox; examples can create billable resources.

## Official references

- [GitHub reusable workflows](https://docs.github.com/en/actions/how-tos/reuse-automations/reuse-workflows)
- [GitHub workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)
- [GitHub CODEOWNERS](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners)
- [GitHub rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)
- [GitHub ephemeral runners](https://docs.github.com/en/actions/reference/runners/self-hosted-runners)
- [Azure Container Apps Jobs for CI/CD runners](https://learn.microsoft.com/en-us/azure/container-apps/tutorial-ci-cd-runners-jobs)
- [Azure OIDC from GitHub Actions](https://learn.microsoft.com/en-us/azure/developer/github/connect-from-azure-openid-connect)

**Learning motto:** Govern the repository. Review the change. Reuse the workflow. Federate the identity. Approve the release. Verify the deployment.
