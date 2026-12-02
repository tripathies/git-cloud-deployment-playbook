# Organisation Readiness Checklist

Use this checklist for a pilot repository, then repeat it against each repository profile. Mark a control complete only when configuration and test evidence exist.

## 1. Identity and team ownership
- [ ] Organisation owner/admin group is small, named and audited.
- [ ] Platform, application, security, architecture, network, identity, FinOps and release teams are defined.
- [ ] Team membership is managed through the corporate identity provider/SCIM where available.
- [ ] Repository access is assigned via teams and follows least privilege.
- [ ] Repository Admin is separate from cloud subscription Owner and production approver.
- [ ] Break-glass access is documented, time-bound and monitored.

## 2. Repository and branch governance
- [ ] Default branch and repository owner are documented.
- [ ] CODEOWNERS exists on default branch; every handle resolves and has suitable repo access.
- [ ] Ruleset requires PR before merge and blocks routine direct push.
- [ ] Ruleset requires Code Owner review for protected paths.
- [ ] Required approval count matches repository risk profile.
- [ ] Stale approvals are dismissed after material diff changes.
- [ ] All review conversations must be resolved.
- [ ] Required status checks are named, stable and tested.
- [ ] Force-push and branch deletion are restricted.
- [ ] Bypass is restricted to an audited break-glass group.
- [ ] CODEOWNERS and workflow files have protected ownership.

## 3. Architecture intake and decision records
- [ ] Issue form captures business problem, sponsor, owner and work item.
- [ ] Existing GEAR/platform capability and reuse have been checked.
- [ ] Build-vs-buy and approved M365 Copilot / Copilot Studio options are assessed where relevant.
- [ ] Data classification, residency, retention and regulatory constraints are recorded.
- [ ] Risk tier, dependencies, integration and network boundaries are recorded.
- [ ] Cost estimate, budget owner and support owner are identified.
- [ ] Material decision has accepted ADR and exception record where needed.
- [ ] Issue labels, triage owners and ARB project automation are configured if required.

## 4. Secure CI/CD
- [ ] Default GITHUB_TOKEN permissions are read-only; jobs elevate only when required.
- [ ] Actions are allowlisted/approved and third-party actions pinned to reviewed full SHAs.
- [ ] Reusable workflows are versioned and owned by Platform Engineering.
- [ ] Fork PRs cannot access cloud credentials or privileged self-hosted runners.
- [ ] OIDC federation is configured per repository/environment with exact issuer, subject and audience.
- [ ] Cloud roles are least-privileged and separated by plan, build, deploy and runtime need.
- [ ] Terraform PR validation has no privileged deployment credential.
- [ ] Plan artifact is protected, short-lived and linked to the reviewed commit.
- [ ] Apply uses the exact approved plan; state operations are serialized.
- [ ] App builds once; same artifact/image digest is promoted across stages.
- [ ] Artifact retention, log retention and redaction are defined.
- [ ] Dependency, secret, code and IaC policy scans run.

## 5. Cloud and infrastructure
- [ ] Remote Terraform backend is private, access-controlled and encrypted.
- [ ] State key is isolated by environment and root stack.
- [ ] Locking/concurrency and backup/restore are tested.
- [ ] Backend bootstrap ownership and recovery process are documented.
- [ ] Private endpoint DNS, routing, egress and runner reachability are tested.
- [ ] Resource tags, diagnostics, encryption, backup and lifecycle requirements are checked.
- [ ] Drift detection reports but does not automatically apply changes.

## 6. Production release
- [ ] Production Environment has designated independent release approvers where supported.
- [ ] Prevent-self-review and allowed-branch restrictions are enabled where available.
- [ ] External approval gate exists if GitHub feature/plan is insufficient.
- [ ] Release evidence includes work item, PR, commit SHA, artifact/image digest and approver.
- [ ] Smoke tests and service health checks are defined.
- [ ] Rollback / recovery procedure is tested.
- [ ] Monitoring owner, alert route and incident escalation are defined.

## 7. Security, audit and operations
- [ ] Secret scanning and push protection are enabled where available.
- [ ] Dependabot alerts and dependency review are enabled.
- [ ] Code scanning and IaC policy scanning are enabled.
- [ ] SECURITY.md contains the real private reporting route and response SLA.
- [ ] Organisation/repository audit log retention and review owner are defined.
- [ ] Ephemeral runner logs are exported before runner deletion.
- [ ] Vulnerability severity, remediation SLA and exception expiry are defined.
- [ ] Emergency bypass is tested and retrospectively reviewed.

## 8. Pilot acceptance tests
- [ ] Normal low-risk application PR routes only to the domain owner.
- [ ] High-risk network/identity/production PR routes to specialist owners.
- [ ] CODEOWNER approval is actually required by the ruleset.
- [ ] Missing required check blocks merge.
- [ ] New commit dismisses stale approval where configured.
- [ ] Production deployment pauses for approval and records the approver.
- [ ] Rejected approval prevents production deployment.
- [ ] Unauthorised cloud identity cannot modify protected resources.
- [ ] Runner from an unapproved repository cannot join the sensitive runner group.
- [ ] Audit evidence traces demand → PR → commit → artifact/plan → approver → deployment.
- [ ] Rollback drill completed and recorded.

## Sign-off
- Repository owner:
- Platform owner:
- Security owner:
- Architecture owner:
- Service owner:
- Approved repository profile:
- Exception IDs and expiry dates:
- Evidence location:
