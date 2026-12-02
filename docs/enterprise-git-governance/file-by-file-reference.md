# Enterprise Git Repository — File-by-File Reference

This catalogue identifies the accountable owner, contents and enforcement point for each key file.

## GitHub governance files

| File | Owner | Contents | Use / enforcement |
|---|---|---|---|
| .github/CODEOWNERS | Platform + domain owners | Path-to-team map | Review routing; ruleset must require owner approval |
| .github/PULL_REQUEST_TEMPLATE.md | Platform / EA | Work item, GEAR ID, risk, cost, design/security evidence, tests, rollback | PR evidence card |
| .github/copilot-instructions.md | Platform engineering | Repository-wide architecture and secure engineering guidance | Advisory AI context |
| .github/instructions/terraform.instructions.md | Cloud platform | Root/module, backend, tagging, identity and validation standards | Terraform path guidance |
| .github/instructions/application.instructions.md | App owner | Runtime, tests, validation, authorization, logging and health | Application path guidance |
| .github/instructions/workflows.instructions.md | Platform security | Least privilege, OIDC, SHA pinning, environment and artifact rules | Workflow path guidance |
| .github/ISSUE_TEMPLATE/config.yml | Maintainers | Blank issue policy and security reporting link | Issue UI configuration |
| .github/ISSUE_TEMPLATE/gear-stage-gate-intake.yml | Enterprise Architecture | Business, GEAR reuse, build-vs-buy, data, risk, cost and resilience | Demand intake form |
| .github/dependabot.yml | Platform/app | Ecosystems, directories, cadence and PR limits | Dependency PR automation |

## GitHub Actions files

| File | Owner | Contents | Use |
|---|---|---|---|
| .github/workflows/infra-pr-check.yml | Platform | Credential-free Terraform fmt/init/validate | Safe PR validation |
| .github/workflows/infra-release.yml | Cloud platform | Trusted plan, saved plan and protected apply | Terraform release example |
| .github/workflows/app-webapp-release.yml | Web platform | Build, stage, health test and slot promotion | Web App example |
| .github/workflows/function-app-release.yml | Integration platform | Function package and deployment | Function App example |
| .github/workflows/container-image-release.yml | Container platform | Docker build, ACR push, immutable digest and deploy | Container example |
| .github/workflows/_master-template.yml | Platform | workflow_call contract, typed inputs and dispatch | Reusable workflow entry point |
| .github/workflows/reusable-terraform.yml | Cloud platform | Remote init, plan artifact and protected exact-plan apply | Called Terraform workflow |
| .github/workflows/reusable-containerapp.yml | Container platform | Image build/push, digest record and Container App deploy | Called Container Apps workflow |
| .github/workflows/reusable-webapp.yml | Web platform | Build/package, staging slot, smoke test and swap | Called Web App workflow |
| .github/workflows/reusable-function.yml | Integration platform | Function package and deploy | Called Function workflow |
| examples/github-actions/callers/*.yml.example | App/infra teams | Minimal path-triggered callers and inputs | Study-only examples, not active workflows |

GitHub Actions workflows are discovered only in the root .github/workflows/ folder. Reusable workflow files must be directly in that folder. Files in examples/ are not automatically run.

## Infrastructure and application files

| Path / file | Owner | Contents | Purpose |
|---|---|---|---|
| infra/bootstrap/terraform-state/ | Cloud operations | State storage, access, network and bootstrap | Backend prerequisites |
| infra/modules/<module>/ | Module owner | Resource definitions, typed inputs and outputs | Reusable child modules |
| infra/environments/<env>/backend.tf | Cloud operations | Remote backend declaration | State location and lock |
| infra/environments/<env>/main.tf | Environment owner | Provider and module composition | Root configuration |
| variables.tf / outputs.tf | Module/environment owner | Typed inputs and outputs | Explicit contracts |
| *.tfvars.example | Environment owner | Non-secret values | Safe sample configuration |
| .terraform.lock.hcl | Cloud platform | Provider selections/checksums | Reproducible provider installs |
| apps/<service>/ | App owner | Source, tests, package/runtime manifests and Dockerfile | Workload source |
| apps/prompts/ | AI/model risk | Versioned prompt-as-code | Prompt governance |
| apim/ | API platform | API specs and gateway policies | API lifecycle |
| evals/ | AI quality/model risk | Golden data and evaluation gates | Model quality evidence |
| policies/ | Security/platform | Policy-as-code | Automated guardrails |
| gear-manifest.yaml | Product/platform | Asset ID, owner, domain, cost, environment and data class | Service catalogue link |
| docs/adr/ | Enterprise Architecture | Context, options, decision and consequences | Decision history |
| docs/runbooks/ | SRE/service owner | Deploy, diagnose, restore and rollback | Operational readiness |
| examples/terraform/azure/dev/ | Cloud platform | Small AzureRM root and backend example | IaC learning lab |

## Root-level files

| File | Owner | Contents |
|---|---|---|
| README.md | Repository owner | Purpose, diagrams, structure, onboarding and references |
| LICENSE | Legal / owner | Approved licence and notices |
| .gitignore | Engineering | State, plans, secrets, caches and build output exclusions |
| .editorconfig | Platform | Editor encoding, line endings and indentation |
| CONTRIBUTING.md | Platform | Branch, commit, tests, PR and release process |
| SECURITY.md | Product Security | Private vulnerability reporting and response route |
| gear-manifest.yaml.example | Product/platform | Example service/asset metadata, not a real asset registration |

## Organisation documentation

| File | Owner | Contents |
|---|---|---|
| operating-model.md | Platform / EA | Principles, roles, risk tiers and evidence chain |
| repository-structure.md | Platform | Folder purpose and GitHub-reserved paths |
| four-stage-pr-governance.md | EA | Self-check, AI guidance, routing and enforced controls |
| file-by-file-reference.md | Platform | This catalogue |
| organization-settings.md | GitHub admins | Teams, roles, rulesets, environments, Actions and runners |
| raci-matrix.md | Engineering leadership | Responsible/accountable/consulted/informed role model |
| control-matrix.md | Platform risk/security | Control, enforcement, evidence and owner |
| environment-configuration.md | Cloud identity/platform | OIDC trust, GitHub variables and cloud RBAC |
| reusable-workflow-pattern.md | Platform | Caller YAML, master workflow and target-specific flow |
| private-runner-architecture.md | Platform security | Ephemeral private runner design |
| branch-and-release-strategy.md | Engineering leadership | Branch, reviews, release, promotion and rollback |
| organization-readiness-checklist.md | Org admins/security | Pilot acceptance evidence |
| implementation-roadmap.md | Platform owner | Pilot to portfolio rollout |
| interview-cheat-sheet.md | Learner | Concise answers and technical questions |
| adr-and-gear-examples.md | EA | Manifest and ADR traceability |

## Enforcement hierarchy
- PR template = author declaration.
- Copilot instructions = advisory guidance.
- CODEOWNERS = review routing.
- Ruleset = merge enforcement.
- Protected Environment = deployment gate.
- Cloud RBAC/IAM = resource permission boundary.
- Audit and monitoring = operational evidence.
