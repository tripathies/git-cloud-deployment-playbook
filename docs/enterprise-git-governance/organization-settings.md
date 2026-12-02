# GitHub Organisation Setup Runbook

## Teams and accountability
Example teams; replace with approved organisation names:
- platform-engineering — reusable workflows, runners and repository standard.
- cloud-operations — cloud operations, state and incident response.
- cloud-networking — VNet, routing, DNS, firewall and private access.
- identity-security — IAM, federation and privileged access.
- security-engineering — secure SDLC, vulnerabilities and policy.
- enterprise-architecture — architecture decisions and standards.
- application-engineering — app code and service ownership.
- devops-release-approvers — designated production reviewers.
- finops-governance — cost reviews and exceptions.

Use IdP/SCIM-managed membership where available. Grant access via teams, not ad-hoc individual grants.

## Repository roles
Read: audit and consumers. Triage: issue management. Write: developers. Maintain: repository operations. Admin: small named owner group. Keep Admin restricted and document break-glass access.

## Main branch ruleset
Target default branch main. Recommended baseline:
- Require PR before merge.
- Require two approvals for high-impact repositories (risk-based policy).
- Require Code Owner review.
- Dismiss stale approvals after material new commits.
- Require latest reviewable push approval where policy needs it.
- Require all conversations resolved.
- Require named CI/security/IaC status checks.
- Restrict force pushes and branch deletion.
- Restrict bypass to a small audited group; include admins where supported.
- Consider merge queue for high-volume repositories.

Define standard profiles (application, infrastructure, regulated/critical); avoid forcing irrelevant checks on every repository.

## CODEOWNERS enforcement
1. Keep one authoritative .github/CODEOWNERS on default branch.
2. Replace example team handles.
3. Ensure reviewer teams have repository access; approvers need suitable write-level permissions.
4. Test path matching with sample PRs.
5. Enable Require review from Code Owners in ruleset/branch protection.
6. Protect CODEOWNERS and workflow files with platform/security owners.
CODEOWNERS routes review; it does not itself enforce merge blocking.

## Protected environments
Create dev, staging, prod-plan and production environments where needed.
For production:
- Require designated release approver team/individuals (subject to GitHub plan support).
- Enable prevent-self-review when available.
- Restrict deployment branches/tags to approved refs.
- Use environment-scoped variables and secrets.
- Set OIDC subject/federation to the intended environment.
- Separate plan, dev apply and production apply identities.
- Capture release/change record and deployment evidence.
Environment checks are configured in GitHub Settings, not by YAML alone. If required reviewer controls are unavailable on the repository plan, use an approved Azure DevOps approval gate.

## Actions and runner governance
- Default GITHUB_TOKEN permissions to read-only.
- Allow approved Actions and reusable workflow sources.
- Pin third-party Actions to full commit SHAs.
- Restrict self-hosted runner groups to approved repositories.
- Never expose privileged self-hosted runners to untrusted fork code.
- Use ephemeral runners for sensitive private-network jobs.
- Set workflow concurrency, timeouts and artifact retention.

## Security capabilities
Enable as available and approved: secret scanning, push protection, Dependabot alerts/updates, dependency review, code scanning, private vulnerability reporting and audit log monitoring.

## Rollout
Pilot in one non-production repository; test normal and high-risk PRs, failed checks, stale approvals, production approve/reject, emergency bypass and audit evidence. Fix friction, publish standard, roll out by repository profile.
