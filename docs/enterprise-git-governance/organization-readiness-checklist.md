# Organisation Readiness Checklist

Mark a control complete only after configuration exists and its test evidence is recorded.

## Identity and team ownership
- [ ] Organisation owner/admin group is small, named and audited.
- [ ] Platform, application, security, architecture, network, identity, FinOps and release teams are defined.
- [ ] Team membership is reviewed and managed through the identity provider/SCIM where available.
- [ ] Repository access is assigned via teams and follows least privilege.
- [ ] Repository Admin is separate from cloud Owner and production approver.
- [ ] Break-glass access is documented, time-bound and monitored.

## Repository and branch governance
- [ ] Default branch and repository owner are documented.
- [ ] CODEOWNERS is on the default branch; every handle resolves and has sufficient access.
- [ ] Main ruleset requires PRs and blocks routine direct pushes.
- [ ] Ruleset requires Code Owner review for protected paths.
- [ ] Required approval count matches repository risk profile.
- [ ] Stale approvals are dismissed after material changes.
- [ ] Review conversations must be resolved.
- [ ] Required status checks are stable and tested.
- [ ] Force pushes and branch deletion are restricted.
- [ ] Bypass is restricted to an audited break-glass group.
- [ ] CODEOWNERS and workflow files have protected ownership.

## Architecture intake and decisions
- [ ] Intake form captures business problem, sponsor, owner and work item.
- [ ] Existing GEAR/platform capability and reuse have been checked.
- [ ] Build-vs-buy and approved M365 Copilot / Copilot Studio options are assessed where relevant.
- [ ] Data classification, residency, retention and regulatory constraints are recorded.
- [ ] Risk tier, dependencies, data flows and network boundaries are recorded.
- [ ] Cost estimate, budget owner and support owner are identified.
- [ ] Material decisions have accepted ADRs and exceptions have an ID/owner/expiry.
- [ ] Issue labels and ARB routing/project automation are configured if required.

## Secure CI/CD
- [ ] Default GITHUB_TOKEN permissions are read-only; jobs elevate only when necessary.
- [ ] Actions are approved and third-party actions are pinned to reviewed full SHAs.
- [ ] Reusable workflows are versioned and owned by Platform Engineering.
- [ ] Fork PRs cannot access cloud credentials or privileged runners.
- [ ] OIDC federation is configured per repository/environment with exact issuer, subject and audience.
- [ ] Cloud roles are least-privileged and separated by plan, build, deploy and runtime need.
- [ ] Terraform PR validation has no privileged deployment identity.
- [ ] Plan artifacts are restricted, short-lived and tied to the reviewed commit.
- [ ] Apply uses the approved plan; state operations are serialized.
- [ ] Application builds once; the same artifact/image digest is promoted.
- [ ] Artifact retention and log redaction are defined.
- [ ] Dependency, secret, code and IaC policy scans run.

## Cloud and infrastructure
- [ ] Remote Terraform backend is private, access-controlled and encrypted.
- [ ] State keys are isolated by environment and root stack.
- [ ] Locking, concurrency and backup/restore are tested.
- [ ] Backend bootstrap owner and recovery process are documented.
- [ ] Private endpoint DNS, routing, egress and runner reachability are tested.
- [ ] Required tags, diagnostics, encryption, backup and lifecycle controls are checked.
- [ ] Drift detection reports but never auto-applies changes.

## Production release
- [ ] Production Environment has designated independent release approvers where supported.
- [ ] Prevent-self-review and allowed-branch restrictions are enabled where available.
- [ ] An approved external gate exists if GitHub plan/features do not meet policy.
- [ ] Release evidence includes work item, PR, commit, artifact digest and approver.
- [ ] Smoke tests and service health checks are defined.
- [ ] Rollback/recovery is tested.
- [ ] Monitoring owner and incident escalation are defined.

## Security, audit and operations
- [ ] Secret scanning and push protection are enabled where available.
- [ ] Dependabot alerts and dependency review are enabled.
- [ ] Code scanning and IaC policy scanning are enabled.
- [ ] SECURITY.md contains the real private reporting route and response SLA.
- [ ] Audit log retention and review owner are defined.
- [ ] Ephemeral runner logs are exported before deletion.
- [ ] Vulnerability severity, remediation SLA and exception expiry are defined.
- [ ] Emergency bypass is tested and retrospectively reviewed.

## Pilot acceptance tests
- [ ] Low-risk application PR routes to its domain owner.
- [ ] High-risk network/identity/production PR routes to specialist owners.
- [ ] Code Owner approval is actually enforced by the ruleset.
- [ ] Missing required check blocks merge.
- [ ] Material new commit dismisses stale approval where configured.
- [ ] Production deployment pauses for approval and records the approver.
- [ ] Rejected approval prevents production deployment.
- [ ] Unauthorised cloud identity cannot modify protected resources.
- [ ] Unapproved repository cannot use the sensitive runner group.
- [ ] Evidence traces demand → PR → commit → artifact/plan → approver → deployment.
- [ ] Rollback drill is completed and recorded.

## Sign-off
- Repository owner:
- Platform owner:
- Security owner:
- Architecture owner:
- Service owner:
- Approved repository profile:
- Exception IDs and expiry dates:
- Evidence location:
