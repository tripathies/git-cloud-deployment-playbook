# Organisation Readiness Checklist

## Identity and team ownership
- [ ] Organisation owner/admin group is small and named.
- [ ] Platform, security, architecture, app, network and release teams exist.
- [ ] Team membership is reviewed and preferably IdP/SCIM managed.
- [ ] Repository access follows least privilege.

## Repository governance
- [ ] Default branch is protected by an active ruleset.
- [ ] PR required; direct pushes restricted.
- [ ] CODEOWNERS file exists and team handles resolve.
- [ ] Code Owner review is required by ruleset.
- [ ] Required status checks are stable and named.
- [ ] Stale approvals dismissed after material changes.
- [ ] Conversations must be resolved.
- [ ] Bypass is restricted and audited.

## Secure CI/CD
- [ ] GITHUB_TOKEN defaults to least privilege.
- [ ] Actions are approved and pinned to reviewed SHAs.
- [ ] Fork PRs cannot access cloud credentials or privileged runners.
- [ ] OIDC federation is configured separately by environment.
- [ ] Plan and apply roles are distinct where practical.
- [ ] Terraform remote state is encrypted, access-controlled and backed up.
- [ ] Concurrency prevents simultaneous state mutation.
- [ ] Build once; promote same artifact/digest.

## Production controls
- [ ] Production Environment has designated release approvers.
- [ ] Prevent-self-review and branch restrictions are enabled where supported.
- [ ] Release evidence includes change ticket, commit and artifact identity.
- [ ] Rollback procedure is tested.
- [ ] Monitoring owner and escalation path are defined.

## Security and audit
- [ ] Secret scanning and push protection enabled where available.
- [ ] Dependabot and dependency review enabled.
- [ ] Code scanning and IaC policy scanning run.
- [ ] SECURITY.md has real private reporting channel and response SLA.
- [ ] Audit log retention and review ownership defined.
- [ ] Emergency bypass is tested and documented.

## Pilot evidence
- [ ] Normal application PR tested.
- [ ] High-risk infrastructure PR routes to correct owners.
- [ ] Required check failure blocks merge.
- [ ] Production approval and rejection tested.
- [ ] Unauthorized deployment attempt is blocked.
- [ ] Audit evidence can trace PR → commit → artifact → approver → deployment.
