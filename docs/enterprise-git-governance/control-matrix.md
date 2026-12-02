# Enterprise Git Governance — Control and Evidence Matrix

This matrix separates the control objective, repository artifact, administrative enforcement and evidence. A document or template is not proof that a control is enabled.

| Control objective | Repository artifact | Enforcement / configuration | Evidence to retain | Owner |
|---|---|---|---|---|
| Trace changes to approved demand | PR template, GEAR intake form, manifest | PR process / demand workflow | Work item, GEAR ID, PR link | Product owner / EA |
| Protect branch integrity | CODEOWNERS, workflows | Main ruleset: PR required, no routine direct push, restricted bypass | Ruleset export, branch audit | GitHub org admin |
| Route specialist reviews | CODEOWNERS | Require Code Owner review in ruleset | Review requests and approvals | Platform / domain owners |
| Verify code quality | CI workflows | Required status checks in ruleset | Workflow run and test report | Engineering |
| Protect CI/CD definitions | CODEOWNERS and workflow instructions | Ownership review + Actions policy | Workflow approvals and audit log | Platform security |
| Govern dependencies | dependabot.yml | Dependabot alerts/updates and dependency review | Alert and PR records | Platform / app team |
| Prevent secret leakage | SECURITY.md, .gitignore, workflows | Secret scanning, push protection, least privilege | Scan results and blocked push events | Product Security |
| Federate cloud identity | Workflow OIDC configuration | Entra federated credential / AWS IAM OIDC / GCP WIF | Trust policy, role policy, sign-in logs | Identity security |
| Restrict infrastructure changes | Terraform instructions and workflows | Plan review, policy scan, protected apply, state lock | Saved plan summary, approval and apply run | Cloud platform |
| Protect Terraform state | Backend examples and runbook | Private storage, access control, locking and backup | Access policy, lock test and restore test | Cloud operations |
| Approve production release | Workflow environment references | Protected GitHub Environment or approved external gate | Approver and deployment record | Release governance |
| Deploy immutable artifact | App workflows | Build once, artifact retention and image digest | Commit SHA, digest and deployment ID | App / platform |
| Detect drift | Drift workflow template | Schedule, notification and remediation | Plan report and remediation record | Cloud operations |
| Isolate private runners | Runner architecture docs | Runner groups, VNet, ephemeral runner and managed identity | Runner logs and subnet/egress rules | Platform security |
| Govern architecture decisions | ADR template and intake form | Design Authority process and exception register | Accepted ADR, approver and expiry | Enterprise architecture |
| Govern AI/model risk (if applicable) | prompts, evals, Copilot guidance | Model risk review, evaluation gate and HITL | Evaluation report, prompt version and approval | AI governance |
| Govern cost | Manifest and PR template | Tag policy, budget alert and cost review | Cost delta, budget and exception record | FinOps |

## Enforcement hierarchy
1. Guidance: README, Copilot instructions, standards and examples.
2. Workflow automation: tests, scanners, policy-as-code, plan and deployment jobs.
3. GitHub enforcement: rulesets, reviews, required checks, Environment protection and Actions policy.
4. Cloud enforcement: OIDC trust, IAM/RBAC, network policy, private endpoints and resource policy.
5. Operational evidence: audit logs, alerts, deployment history, incident and rollback records.

Every control should have a named owner, scope, negative test, evidence location, retention period and exception expiry.
