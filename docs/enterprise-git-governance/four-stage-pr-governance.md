# Four-Stage PR Governance Funnel

## Stage 1 — Developer self-check
**Artifact:** `.github/PULL_REQUEST_TEMPLATE.md`

Capture:
- Business initiative, GEAR Asset ID and Jira/Azure Boards work item.
- What changed and why; change type.
- Risk tier: Low / Medium / High / Critical.
- Data classification, residency and retention impact.
- Monthly cost delta and assumptions (Terraform plan / Infracost where used).
- Security/design evidence: private endpoints, managed identity, encryption/CMK where required, ingress/egress, authorization and secret handling.
- AI evaluation evidence where prompts/models/RAG change: golden set, grounding, latency, safety and citations using approved organisation thresholds.
- Rollback, release strategy, monitoring owner and exceptions with ID/approver/expiry.

The template captures declarations; CI and reviewers must validate material claims.

## Stage 2 — AI-assisted architecture review
**Artifacts:** `.github/copilot-instructions.md` and `.github/instructions/*.instructions.md`

- Terraform: remote state, module/root separation, tags, managed identity, private networking where policy requires, diagnostics and no hard-coded secrets.
- Apps: server-side validation, authorization at resource boundaries, tests and safe logging.
- Workflows: OIDC, least-privilege token permissions, immutable artifacts, protected environments and pinned Actions.
- Prompts/evals: prompt-as-code, versioned golden datasets, bounded tools and human approval for state-mutating actions where applicable.

AI output is advisory. Never treat it as a security certification or required approval.

## Stage 3 — Risk-based human routing
**Artifact:** `.github/CODEOWNERS`

```text
# Ordinary application changes
* @YOUR-ORG/domain-engineering-leads

# Governance guardrails
/.github/ @YOUR-ORG/group-enterprise-architects @YOUR-ORG/platform-secops
/gear-manifest.yaml @YOUR-ORG/group-enterprise-architects

# Network / production infrastructure
/infra/modules/networking/ @YOUR-ORG/cloud-network-security @YOUR-ORG/group-enterprise-architects
/infra/environments/prod/ @YOUR-ORG/group-enterprise-architects @YOUR-ORG/finops-governance
/apim/ @YOUR-ORG/group-enterprise-architects

# AI model-risk boundaries
/apps/prompts/ @YOUR-ORG/ai-model-risk-reviewers
/evals/ @YOUR-ORG/ai-model-risk-reviewers @YOUR-ORG/domain-leads
```

GitHub reads matching rules in order; the last matching rule wins. Teams must be visible and have suitable repo permissions. Enable **Require review from Code Owners** in branch protection/rulesets to make review mandatory. Protect the CODEOWNERS file itself. Do not route ordinary UI changes to the enterprise architecture team.

## Stage 4 — Organisation-enforced controls
**Artifact:** GitHub Organisation Rulesets and repository settings.

Baseline:
- Protect the default branch; require PRs.
- Require appropriate approvals and Code Owner review for protected paths.
- Dismiss stale approvals after material changes.
- Require review conversations resolved and named status checks.
- Restrict force push, branch deletion and bypass.
- Protect production environments with release approvers and branch restrictions.

Rulesets are administrative settings; no repository YAML file creates them.

## Architecture intake before code
**Artifact:** `.github/ISSUE_TEMPLATE/gear-stage-gate-intake.yml`

Ask:
1. What business problem, users and measurable outcome?
2. Has GEAR/platform catalogue been checked for existing API, MCP, RAG or shared services?
3. Can M365 Copilot/Copilot Studio or an approved platform meet the need (build vs buy)?
4. What data classification, residency, retention and regulatory boundaries apply, including EU/Swiss PII where relevant?
5. Which identities, data stores, APIs and network boundaries are involved?
6. What is monthly cost and accountable owner?
7. What risk tier, HITL control, rollback and operational owner apply?

Issue submission does not automatically create ARB routing unless labels, project automation and routing rules are configured.
