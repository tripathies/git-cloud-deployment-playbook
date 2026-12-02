# Enterprise Git Governance — RACI Matrix

R = Responsible (does the work); A = Accountable (owns the outcome); C = Consulted; I = Informed. Assign named people and teams in the organisation's service catalogue. One accountable owner per decision wherever practical.

| Activity / control | Developer / squad | Application owner | Platform engineering | Cloud operations | Security / identity | Enterprise architecture | FinOps | Release approver |
|---|---|---|---|---|---|---|---|---|
| Business demand and work item | R | A | I | I | C | C | C | I |
| GEAR reuse / build-vs-buy | C | R | C | I | C | A | C | I |
| ADR and target architecture | C | R | C | C | C | A | C | I |
| Application source and tests | R | A | C | I | C | I | I | I |
| Reusable CI/CD workflow | C | C | A/R | C | C | C | I | I |
| Terraform module standards | C | C | A/R | R | C | C | C | I |
| Production network / private endpoint | I | C | R | R | A | C | I | I |
| OIDC federation and cloud IAM | I | I | R | C | A | C | I | I |
| CODEOWNERS path map | C | R | A/R | C | C | C | I | I |
| Organisation ruleset baseline | I | C | R | I | C | A | I | I |
| Terraform plan review | C | C | R | A | C | C | C | I |
| Terraform production apply authorisation | I | C | R | R | C | I | I | A |
| Application staging verification | R | A | C | C | C | I | I | I |
| Production application release | I | A | R | C | C | I | I | A |
| Vulnerability triage | R | C | C | C | A | I | I | I |
| Cost estimate / budget exception | C | R | C | C | I | C | A | I |
| Incident response and rollback | R | A | R | R | C | I | I | I |
| Architecture exception acceptance | C | R | C | C | C | A | C | I |

## Separation-of-duties rules

- A pull request author should not be the only approver of a material production change.
- A production release approver should be independent of the person requesting/triggering release where policy requires it.
- Repository Admin, cloud Owner and production release approver are distinct privileges; do not assign them by default to the same broad developer group.
- Security and architecture are consulted according to risk, not automatically added to every low-risk UI change.
- Emergency bypass requires a defined incident/change ID, named authoriser, reason, time-bound access and retrospective review.

## Tailoring

For a small team, one person may fulfil multiple roles. Record the combined role and compensating control. For regulated or critical services, preserve independent review and evidence.
