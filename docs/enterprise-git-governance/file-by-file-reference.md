# Enterprise Git Repository — File-by-File Reference

| File / path | Owner | What goes inside | How it is used / enforced |
|---|---|---|---|
| `README.md` | Repo owner | Purpose, diagrams, structure, onboarding, standards and references | First entry point |
| `LICENSE` | Legal / owner | Approved licence and third-party notices | Defines reuse rights |
| `.gitignore` | Engineering | State, plans, local secrets, caches, build output | Excludes local/sensitive artifacts |
| `SECURITY.md` | Product Security | Private vulnerability reporting, supported versions and response SLA | Safe disclosure route |
| `CONTRIBUTING.md` | Platform | Branch, commit, tests, PR and release rules | Contributor operating guide |
| `.github/CODEOWNERS` | Platform + domain owners | Path-to-team mapping | Review routing; ruleset must require owner approval |
| `.github/PULL_REQUEST_TEMPLATE.md` | Platform / EA | Business, GEAR/work item, risk, cost, tests, security, rollback | PR evidence card |
| `.github/copilot-instructions.md` | Platform | Repository-wide AI coding guidance | Advisory only |
| `.github/instructions/terraform.instructions.md` | Cloud platform | Terraform root/module, backend, tags, identity and validation standards | Path-aware AI guidance |
| `.github/instructions/application.instructions.md` | App owner | Runtime, testing, input validation, authorization, logging and health checks | Path-aware AI guidance |
| `.github/instructions/workflows.instructions.md` | Platform security | Permissions, OIDC, pinning, environment and artifact rules | Path-aware AI guidance |
| `.github/ISSUE_TEMPLATE/config.yml` | Maintainers | Blank issue policy and support/security links | Issue UI configuration |
| `.github/ISSUE_TEMPLATE/gear-stage-gate-intake.yml` | EA / Design Authority | Business, GEAR reuse, build-vs-buy, data, risk, cost, alternatives and resilience | Structured demand intake |
| `.github/dependabot.yml` | Platform/app | Ecosystems, directories, cadence and PR limits | Dependency update PRs |
| `.github/workflows/_master-template.yml` | Platform | Reusable workflow contract, typed inputs, secret contract and dispatch | Shared workflow entry point |
| `01-infra-terraform.yml` | Cloud platform | IaC trigger/path and reusable workflow call | IaC PR/release pipeline |
| `02-deploy-containerapp.yml` | Container platform | Image source, ACR, target app and environment | Container release caller |
| `03-deploy-webapp.yml` | Web platform | App path, build/package and Web App target | Web release caller |
| `04-deploy-function.yml` | Integration platform | Function source/runtime/package and Function target | Function release caller |
| `drift-detect.yml` | Cloud operations | Schedule, state scope and Terraform plan | Detects drift; must not auto-apply |
| `infra/bootstrap/terraform-state/` | Cloud operations | State storage, access and bootstrap | Creates backend prerequisites |
| `infra/modules/<module>/` | Module owner | Resource definitions, typed inputs and outputs | Reusable IaC |
| `infra/environments/<env>/backend.tf` | Cloud operations | Remote state backend | State location/locking |
| `infra/environments/<env>/main.tf` | Environment owner | Provider setup and module composition | Environment root |
| `*.tfvars.example` | Environment owner | Non-secret values | Safe config example |
| `.terraform.lock.hcl` | Cloud platform | Provider selections/checksums | Provider reproducibility |
| `apps/<service>/` | App owner | Source, tests, package config, Dockerfile/runtime manifests | Independently buildable workload |
| `apps/prompts/` | AI/model risk | Versioned prompt-as-code | Prompt governance |
| `apim/` | API platform | API specs and policies | API lifecycle |
| `evals/` | AI quality/model risk | Golden data and evaluation gates | Model/prompt quality evidence |
| `policies/` | Security/platform | Policy-as-code | Automated guardrails |
| `gear-manifest.yaml` | Product/platform | Asset ID, owner, domain, cost, environment, data class | Service catalogue linkage |
| `docs/adr/` | EA | Context, alternatives, decision and consequences | Architecture decision trail |
| `docs/runbooks/` | SRE/service owner | Deploy, diagnose, restore and rollback | Operational instructions |
| `docs/enterprise-git-governance/` | Platform / EA | Organisation standard, settings, release and interview guides | Governance operating manual |

GitHub discovers Actions workflows only in the root `.github/workflows/` directory. Reusable workflow files also live directly there; nested workflow subdirectories are not supported.

A file is not necessarily an enforcement mechanism: PR template = declaration; Copilot = guidance; CODEOWNERS = routing; ruleset = merge enforcement; environment approval = deployment gate; cloud RBAC/IAM = cloud permission boundary.
