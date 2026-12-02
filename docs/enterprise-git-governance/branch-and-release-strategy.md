# Branch, Pull Request and Release Strategy

## Branch model
Use short-lived branches:
- feature/<work-item>-description
- fix/<work-item>-description
- hotfix/<incident-id>-description
Protect main; prohibit routine direct pushes.

## Pull request lifecycle
1. Create branch from current main.
2. Make focused changes and run local checks.
3. Complete PR template.
4. Run CI without privileged deployment credentials.
5. Route review through CODEOWNERS.
6. Resolve review threads and obtain required approvals.
7. Merge via approved squash/rebase strategy; record resulting SHA.

## Risk tiers
Low: docs/UI text; standard domain review and CI.
Medium: app behaviour/API/data flow; domain plus relevant security/data owner.
High: production IAM/network/database/CI guardrails; platform/security/architecture review and tested rollback.
Critical: regulated boundary or major resilience/residency exception; design authority and documented risk acceptance.

## Separate IaC and app delivery
- infra/** triggers IaC validation and plan.
- app/** triggers application tests/build.
- Infrastructure apply and application deployment remain separate.
- Applications consume versioned artifacts/images; do not rebuild independently per environment.
- Provision dependencies before deploying workloads.

## Terraform release
1. PR: fmt, backend-free init, validate, static checks; no apply.
2. Trusted plan run: low-privilege OIDC identity and correct remote backend.
3. Save plan as protected, short-retention artifact; expose only redacted summary.
4. Obtain environment approval.
5. Apply exact saved plan from same run/commit with apply identity.
6. Verify deployed resource health, outputs, policy and monitoring.

Plan files can contain sensitive values. Protect artifact access and never commit state or plan files.

## Application release
1. PR: lint, test, build and security scan.
2. Merge: produce one immutable artifact/image.
3. Stage: deploy and run smoke/integration tests.
4. Production: require release approval and promote the same artifact/digest.
5. Verify health and telemetry.
6. Roll back to known-good artifact/image or previous slot/revision.

## Concurrency
Use Terraform backend state locking plus a concurrency group per state. Do not cancel an active apply. Protect production deployments from overlapping releases. Use backward-compatible schema migrations where possible.
