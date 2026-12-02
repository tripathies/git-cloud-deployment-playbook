# Enterprise GitHub Governance Standard

This directory is the organisation operating manual for repository access, branch governance, architecture review, secure CI/CD and auditable releases.

## Start here
1. [Operating model](operating-model.md) — principles, roles, risk tiers, evidence chain and two delivery streams.
2. [Repository structure](repository-structure.md) — folders and GitHub-reserved paths.
3. [Four-stage PR governance](four-stage-pr-governance.md) — self-check, AI guidance, CODEOWNERS and rulesets.
4. [File-by-file reference](file-by-file-reference.md) — accountable owner, contents and enforcement for key files.
5. [Organisation settings](organization-settings.md) — teams, roles, rulesets, environments, Actions, runners and security settings.
6. [RACI matrix](raci-matrix.md) — role accountability.
7. [Control matrix](control-matrix.md) — control objective, enforcement and evidence.
8. [Environment configuration](environment-configuration.md) — OIDC variables, federated trust and cloud RBAC.
9. [Reusable workflow pattern](reusable-workflow-pattern.md) — Caller YAML, master workflow and target-specific workflows.
10. [Private runner architecture](private-runner-architecture.md) — ephemeral Container Apps Job runners.
11. [Branch and release strategy](branch-and-release-strategy.md) — review, IaC plan/apply, promotion and rollback.
12. [Readiness checklist](organization-readiness-checklist.md) — adoption acceptance evidence.
13. [Implementation roadmap](implementation-roadmap.md) — pilot to portfolio rollout.
14. [Interview cheat sheet](interview-cheat-sheet.md) — concise answers and challenge questions.
15. [GEAR and ADR examples](adr-and-gear-examples.md) — manifest and architecture traceability.

## Four-stage PR funnel
PR template captures author evidence → Copilot instructions provide advisory review → CODEOWNERS routes specialist review → rulesets enforce merge conditions. Production approval is a separate release control.

## Governance boundary
Repository files provide conventions and workflow logic. Teams, repository permissions, rulesets, Environment reviewers, Actions allowlists and runner groups are GitHub settings. OIDC trust, RBAC/IAM, network policy and private DNS are cloud-side controls. A committed file does not configure these administrative settings.

## Adoption note
This repository is under a personal GitHub account. The active CODEOWNERS entry is the repository owner; organisation team handles and organisation-wide rulesets are illustrative until the standard is adopted by a GitHub organisation. Replace examples with approved teams, labels, service IDs, URLs and environment values. Test negative paths before declaring controls active.
