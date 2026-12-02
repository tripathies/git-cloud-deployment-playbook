# Enterprise GitHub Governance Standard

This directory is the organisation operating manual for repository access, branch governance, architecture review, secure CI/CD and auditable release.

## Start here
1. [Operating model](operating-model.md) — principles, roles, risk tiers, evidence chain and two delivery streams.
2. [Repository structure](repository-structure.md) — every major folder and GitHub-reserved path.
3. [Four-stage PR governance](four-stage-pr-governance.md) — self-check, AI guidance, CODEOWNERS and enforced rulesets.
4. [File-by-file reference](file-by-file-reference.md) — owner, contents, use and enforcement for each key file.
5. [Organisation settings](organization-settings.md) — teams, roles, rulesets, environments, Actions, runners and security settings.
6. [RACI matrix](raci-matrix.md) — accountability across engineering, platform, security, architecture, FinOps and release.
7. [Control matrix](control-matrix.md) — control objective, repo artifact, enforcement and evidence.
8. [Reusable workflow pattern](reusable-workflow-pattern.md) — Caller YAML, master workflow, inputs and secrets.
9. [Private runner architecture](private-runner-architecture.md) — ephemeral Container Apps Job runner for private resources.
10. [Branch and release strategy](branch-and-release-strategy.md) — review, IaC plan/apply, promotion and rollback.
11. [Readiness checklist](organization-readiness-checklist.md) — implementation acceptance evidence.
12. [Implementation roadmap](implementation-roadmap.md) — pilot and organisation rollout.
13. [Interview cheat sheet](interview-cheat-sheet.md) — concise technical answers and challenge questions.
14. [GEAR and ADR examples](adr-and-gear-examples.md) — manifest and architecture decision traceability.

## Four-stage PR funnel
PR template captures the author's evidence → Copilot instructions provide advisory review → CODEOWNERS routes specialist review → rulesets enforce merge conditions. Production approval is a separate release control.

## Governance boundary
Repository files provide conventions and workflow logic. Teams, repository permissions, rulesets, Environment reviewers, Actions allowlists and runner groups are GitHub settings. OIDC trust, RBAC/IAM, network policy and private DNS are cloud-side controls. A committed file does not configure these administrative settings.

## Required organisational adaptation
Replace illustrative team names, labels, service IDs, URLs, environment values and cloud identities. Test the ruleset, approval and permission negative paths before declaring the control implemented. The current repository is under a personal account; organisation team handles and org-wide rulesets are examples until this playbook is adopted by a GitHub organisation.
