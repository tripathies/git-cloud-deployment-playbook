# Enterprise Git Governance Implementation Roadmap

## Phase 1 — Repository baseline
Confirm service purpose, owner, data classification and default branch. Add README, CONTRIBUTING, SECURITY, CODEOWNERS, PR template, Copilot instructions, path instructions and architecture intake form.
**Exit evidence:** named owners, standard reviewed, sample PR completed.

## Phase 2 — Actual GitHub controls
Create teams and least-privilege repository roles. Configure main ruleset for PR, approvals, CODEOWNER review, required checks, conversation resolution and restricted bypass. Configure protected environments and release approvers.
**Exit evidence:** test PR is blocked when approvals/checks are missing; production deployment waits for approval.

## Phase 3 — CI and reusable workflows
Add path-filtered callers and reusable workflow contract. Separate IaC and app workflows. Pin third-party Actions to reviewed SHAs, define timeouts/concurrency/retention, add secret/dependency/code/IaC policy scans.
**Exit evidence:** failing CI blocks merge; successful flow produces verifiable evidence.

## Phase 4 — Cloud identity and state
Bootstrap remote state. Configure environment-specific OIDC federation and least-privilege identities. Separate plan/apply roles where practical. Configure private runner only if target resources require private network reachability.
**Exit evidence:** no static cloud credential; state lock tested; identity permissions reviewed.

## Phase 5 — Release and recovery
IaC: trusted plan → protected approval → exact-plan apply → verification. App: build once → staging → smoke test → release approval → promote same artifact. Container: scan, commit-SHA tag, immutable digest and rollback.
**Exit evidence:** release trace links work item, PR, commit, artifact, approver and deployment; rollback drill passed.

## Phase 6 — Scale to the organisation
Maintain platform-owned reusable workflows. Version and review shared templates. Apply organisation rulesets by repository profile. Automate onboarding only after pilot stabilises.
**Exit evidence:** new repositories onboard without copy/paste pipeline drift.

## Operating KPIs
- Percentage of repositories on approved ruleset profile.
- Percentage with valid CODEOWNERS and named service owner.
- Percentage of cloud workflows using OIDC.
- Critical/high vulnerabilities past SLA.
- Change failure rate and rollback frequency.
- PR lead time and review wait time.
- Drift detection and remediation age.
- Exception count, age and expiry compliance.
