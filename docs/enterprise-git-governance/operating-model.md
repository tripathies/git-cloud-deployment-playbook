# Enterprise Git Operating Model

## Purpose
Provide a consistent operating model to design, change, review, release and operate software and cloud infrastructure through Git. The model scales from one repository to a portfolio by separating repository conventions from controls enforced at organisation level.

## Principles
1. Version material assets: application source, IaC, pipeline definitions, policies, architecture decisions and runbooks.
2. No routine direct changes to protected branches; use short-lived branches and PRs.
3. Risk determines review depth; do not make Enterprise Architecture a bottleneck for routine UI changes.
4. Automate objective checks: formatting, tests, policy, dependencies and IaC validation.
5. Human accountability remains explicit: AI review is advisory.
6. Infrastructure and application delivery are separate streams.
7. Evidence follows each change from work item through deployment.
8. Use OIDC/workload federation and least privilege.

## Roles and accountability

| Role / team | Accountable for |
|---|---|
| Developer / feature team | Business behaviour and code quality |
| Application/domain owner | Application design and operational fit |
| Platform engineering | CI/CD templates, runner platform, repository baseline |
| Cloud operations | Cloud lifecycle, Terraform state, backup and drift |
| Cloud network/security | Firewall, routing, private DNS, private endpoints |
| Identity/security engineering | Federation, RBAC/IAM, managed identities and secrets |
| Enterprise Architecture / Design Authority | Standards, material decisions, exceptions |
| FinOps governance | Cost, tags, budgets and exceptions |
| DevOps release approver | Production release authorisation |
| Service owner / SRE | Health, support, SLOs and recovery |

## Four-stage PR funnel

| Stage | Mechanism | Evidence / result |
|---|---|---|
| 1. Developer self-check | PR template | Business purpose, GEAR/work item, risk, cost, tests, rollback |
| 2. AI-assisted review | Copilot instructions and path instructions | Suggested issues/fixes; author reviews output |
| 3. Risk-based human routing | CODEOWNERS | Correct domain owners review paths they own |
| 4. Enforced governance | Rulesets, required checks and required reviews | Merge blocked until requirements pass |

A PR template records declarations; Copilot gives advice; CODEOWNERS requests review; rulesets enforce merge conditions. Production approval is a separate release control.

## Risk tiers

| Tier | Examples | Review pattern |
|---|---|---|
| Low | Docs, isolated UI text, non-functional refactor | Domain owner + standard CI |
| Medium | App logic, API contract, non-sensitive data flow | Domain owner + relevant security/data owner |
| High | Production network, IAM, endpoints, database schema, CI/CD guardrail | Code Owners + platform/security/architecture + rollback |
| Critical | Regulated data boundary, residency decision, privileged access or resilience exception | Design Authority/control owners + formal risk acceptance |

## Two delivery streams

### Infrastructure / IaC
Source `infra/**`; PR checks are fmt, backend-free init, validate, policy scan and plan evidence. Trusted release uses remote state, OIDC plan identity, saved plan, protected apply approval and apply identity. Outputs are resource IDs/endpoints. Controls include state locking, concurrency, drift and recovery.

### Application / workload
Source `apps/**`; PR checks include clean install, lint, tests, build, SAST, dependency and secret checks. Release creates one immutable artifact/image, deploys staging, runs smoke tests, obtains approval and promotes the same artifact/digest. Targets include Web App, Function, Container Apps, AWS Lambda/ECS and GCP Cloud Run/Functions.

## Evidence chain
`Demand/work item → architecture intake/ADR → PR → commit SHA → CI run → plan/artifact digest → reviewers → release approval → deployment ID → health/monitoring → rollback/close-out`.

## Controls outside the repository
Teams, memberships, repository roles, rulesets, branch protection, environment approvers, Actions allowlists, runner groups, OIDC credentials and cloud RBAC/IAM are configured in GitHub/cloud settings. Committing files alone does not activate them.
