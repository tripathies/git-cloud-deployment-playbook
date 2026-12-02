# Enterprise Git Governance — Control and Evidence Matrix

This matrix separates the control objective, repository artifact, administrative enforcement and evidence. A document or template is not proof that a control is enabled.

| Control objective | Repository artifact | Enforcement / configuration | Evidence to retain | Control owner |
|---|---|---|---|---|
| Trace every change to approved demand | PR template, GEAR intake form, manifest | Required PR template process / issue workflow | Work item, GEAR ID, PR link | Product owner / EA |
| Protect branch integrity | CODEOWNERS, workflow files | Main ruleset: PR required, no routine direct push, restricted bypass | Ruleset export, branch audit | GitHub org admin |
| Route specialist reviews | CODEOWNERS | Require Code Owner review in ruleset | PR review requests and approvals | Platform / domain owners |
| Verify code quality | CI workflows | Required status checks in ruleset | Workflow run, test report | Engineering |
| Protect CI/CD definitions | CODEOWNERS, workflow instructions | Ruleset ownership review + Actions policy | Workflow diff approvals, audit log | Platform security |
| Govern dependencies | dependabot.yml | Dependabot alerts/updates, dependency review | Alert and PR records | Platform / app team |
| Prevent secret leakage | SECURITY.md, .gitignore, workflows | Secret scanning, push protection, least-privilege token | Scan results, blocked push events | Product Security |
| Federate cloud identity | Workflow OIDC settings | Entra federated credential / AWS IAM OIDC / GCP WIF | Trust policy, role policy, sign-in log | Identity security |
| Restrict infrastructure changes | Terraform instructions and workflows | Plan review, policy scan, protected apply environment, state lock | Saved plan summary, approval and apply run | Cloud platform |
| Protect state | backend config examples and docs | Private storage, RBAC/IAM, locking, backup | Access policy, lock test, restore test | Cloud operations |
| Approve production release | Workflow environment references | Protected GitHub Environment or approved external gate | Approver, environment deployment record | Release governance |
| Deploy immutable artifact | Application workflows | Build once, artifact retention, image digest | Commit SHA, artifact digest, deployment ID | App / platform |
| Detect drift | drift workflow template | Schedule, notification and remediation process | Plan report, issue / remediation record | Cloud operations |
| Private runner isolation | Runner architecture docs | Runner groups, VNet, ephemeral runner, managed identity | Runner logs, subnet/egress rules, lifecycle evidence | Platform security |
| Architecture decisions | ADR template, intake form | Design authority process and exception register | Accepted ADR, approver, expiry | Enterprise architecture |
| AI/model risk (if applicable) | prompts, evals, Copilot instructions | Model risk review, evaluation gate, HITL control | Evaluation report, prompt version, approval | AI governance |
| FinOps governance | manifest, PR template | Tag policy, budget alerts, cost estimate review | Cost delta, budget and exception record | FinOps |

## Enforcement hierarchy

1. **Guidance:** README, Copilot instructions, standards and examples.
2. **Workflow automation:** tests, scanners, policy-as-code, plan and deployment jobs.
3. **GitHub enforcement:** branch rulesets, required checks, required review, Environment protection and Actions policy.
4. **Cloud enforcement:** OIDC trust, IAM/RBAC, network policy, private endpoints and resource policy.
5. **Operational evidence:** audit logs, alerts, deployment history, incident and rollback records.

## Evidence quality

Every control should have:
- A named owner and approved policy reference.
- A defined scope (which repos, branches, environments and workloads).
- A test proving the control works, including a negative test where possible.
- Evidence location and retention period.
- Exception owner, expiry and compensating controls.
