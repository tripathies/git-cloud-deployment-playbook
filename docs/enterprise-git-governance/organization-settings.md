# GitHub Organisation Settings Runbook

This runbook covers controls that cannot be established by committing files.

## 1. Teams and accountability

Example teams (replace with real organisation names):
- `group-enterprise-architects` — cross-domain standards and exceptions.
- `platform-engineering` — repository baseline, reusable workflows and runners.
- `platform-secops` — CI/CD security and supply-chain controls.
- `domain-engineering-leads` — application changes and service ownership.
- `cloud-network-security` — firewall, routing, private DNS/endpoints.
- `identity-security` — federation, RBAC/IAM, managed identity and secrets.
- `cloud-operations` — IaC, state, backup and drift.
- `finops-governance` — cost, tags, budgets and exceptions.
- `ai-model-risk-reviewers` — prompts, model, evaluations and HITL.
- `devops-release-approvers` — independent production release approval.

Use IdP/SCIM membership where available. Grant access by team, not ad-hoc individuals.

## 2. Repository roles

| Role | Intended use |
|---|---|
| Read | Audit and consumers |
| Triage | Issue/project management, no code write |
| Write | Developers/reviewers contributing through PR |
| Maintain | Limited repository operations |
| Admin | Small named owner group, audited and break-glass controlled |

Separate GitHub repository administration from cloud production permissions.

## 3. Main branch ruleset

- Target default branch `main`.
- Require a pull request before merging.
- Require policy-appropriate approvals.
- Require Code Owner review for protected paths.
- Dismiss stale approvals after material changes.
- Require latest reviewable push approval where policy requires it.
- Require review conversations resolved and named CI/security/IaC checks.
- Restrict force push, branch deletion and bypass.
- Include administrators in enforcement where supported.
- Consider merge queue for busy repositories.

Use repository profiles (application, infrastructure, AI/data/regulated) so checks match the technology.

## 4. CODEOWNERS enforcement

1. Keep one authoritative `.github/CODEOWNERS` on the default branch.
2. Replace `@YOUR-ORG/team` with real visible teams.
3. Ensure teams have repository access and approval permissions.
4. Test path matches with representative PRs.
5. Enable **Require review from Code Owners** in ruleset/branch protection.
6. Add an owner for CODEOWNERS itself.
7. Re-test after team changes.

CODEOWNERS routes review; it does not itself block merge.

## 5. Protected environments

Create separate environments where trust boundaries differ: `dev-plan`, `dev`, `staging`, `prod-plan`, `production`.

For production:
- Require designated release approvers where plan/features support it.
- Enable prevent-self-review where available.
- Restrict deployment branches/tags.
- Store environment-specific variables/secrets.
- Bind OIDC subject to intended repository/environment.
- Separate plan/dev apply/production apply identities.
- Capture work item, PR, commit, artifact digest, plan summary and approval.

Environment protection is configured in GitHub Settings, not YAML. If reviewer/team support is unavailable, use an approved Azure DevOps approval gate. A personal user-owned repository has no organisation teams; team-based central governance requires an organisation.

## 6. Actions and runner governance

- Set default GITHUB_TOKEN permissions to read-only.
- Allow only approved Actions and reusable workflow sources.
- Pin third-party Actions to reviewed full commit SHAs.
- Restrict runner groups to approved repositories.
- Never expose privileged self-hosted runners to untrusted fork PRs.
- Use ephemeral runners for private-network jobs.
- Configure concurrency per Terraform state and production target.
- Set timeouts, artifact retention and log redaction.

## 7. Security capabilities

Enable where supported and approved: secret scanning, push protection, Dependabot alerts/updates, dependency review, code scanning, private vulnerability reporting and audit log monitoring.

## 8. Pilot and rollout

Pilot in a non-production repository. Test normal and high-risk PR routing, failed checks, stale approvals, production approval/rejection, emergency bypass and audit evidence. Verify unauthorised deployment is blocked before broad rollout.
