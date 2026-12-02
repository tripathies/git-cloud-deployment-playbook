# Enterprise GitHub Governance Standard

## Purpose
A reusable organisation operating model for repository access, branch governance, architecture review, secure CI/CD and auditable releases.

## The four-stage PR funnel

| Stage | Control | Purpose |
|---|---|---|
| 1. Developer self-check | .github/PULL_REQUEST_TEMPLATE.md | Captures business purpose, risk, tests, cost, security, exceptions and rollback. |
| 2. AI-assisted review | .github/copilot-instructions.md and .github/instructions/ | Guides code assistants. Advisory only; it cannot approve or block merges. |
| 3. Risk-based routing | .github/CODEOWNERS | Requests specialist review based on changed paths. |
| 4. Enforced governance | Organisation/repository rulesets and required checks | Blocks merge until required reviews and checks pass. |

## File catalogue

| File | Owner | What it contains / why it exists |
|---|---|---|
| README.md | Repository owner | Purpose, architecture, quick start and links. |
| LICENSE | Legal / owner | Approved licensing terms. |
| .gitignore | Engineering | Excludes local secrets, Terraform state/plans, caches and build outputs. |
| SECURITY.md | Product Security | Private vulnerability reporting and response policy. |
| CONTRIBUTING.md | Platform engineering | Branch, commit, test, PR and release process. |
| .github/CODEOWNERS | Platform + domain leads | Folder-to-team review ownership. Must be enforced through rulesets. |
| .github/PULL_REQUEST_TEMPLATE.md | Platform / architecture | Change evidence, risk tier, security, cost, tests and rollback. |
| .github/copilot-instructions.md | Platform engineering | Repository-wide AI coding guidance. Advisory only. |
| .github/instructions/*.instructions.md | Code owners | Path-specific Terraform, app and workflow standards. |
| .github/ISSUE_TEMPLATE/config.yml | Repository maintainers | Blank issue policy and support/security links. |
| .github/ISSUE_TEMPLATE/architecture-intake.yml | Enterprise architecture | Structured design intake before material work starts. |
| .github/dependabot.yml | Platform / app teams | Automated dependency update PRs. |
| infra-pr-check.yml | Platform engineering | Safe, credential-free IaC PR validation. |
| infra-release.yml | Cloud platform / SRE | OIDC plan, saved plan, protected apply and state serialization. |
| app-webapp-release.yml | Web platform | Build once, staging validation, protected production release. |
| function-app-release.yml | Integration platform | Function package, OIDC and Azure Functions deployment. |
| container-image-release.yml | Container platform | Build, tag, push to ACR and deploy image digest. |
| organization-settings.md | GitHub org administrators | Teams, roles, rulesets, runners, environments and security features. |
| branch-and-release-strategy.md | Engineering leadership | Branch, PR, release, risk and rollback conventions. |
| 0000-adr-template.md | Architecture practice | Decision context, options, decision, consequences and evidence. |

## GitHub-reserved names vs organisation conventions

GitHub scans .github/workflows/ for Actions workflows. Filenames inside it are custom.
GitHub recognises .github/CODEOWNERS, .github/PULL_REQUEST_TEMPLATE.md,
.github/copilot-instructions.md, .github/instructions/ and
.github/ISSUE_TEMPLATE/. Their specific contents and subfile names are organisation-defined.
infra/, apps/, docs/adr/, gear-manifest.yaml and workflow names are conventions, not reserved names.

## Production adoption prerequisites

- Replace all YOUR-ORG placeholders with real GitHub teams.
- Create teams and grant least-privilege repository access.
- Configure main ruleset: PR required, code-owner review, required status checks,
  stale approval dismissal, resolved conversations and restricted bypass.
- Configure protected production Environment and designated release approvers.
- Configure cloud OIDC credentials and least-privilege roles by environment.
- Configure remote Terraform backend, environment tfvars and isolated state keys.
- Review SHA-pinned Actions and update pins through controlled dependency PRs.
- Enable secret scanning, push protection, dependency review and code scanning as supported.
- Pilot in a non-production repository and test approvals/rejections and emergency bypass.

See organization-settings.md and branch-and-release-strategy.md.
