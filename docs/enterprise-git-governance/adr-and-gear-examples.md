# GEAR Manifest and Architecture Decision Records

## GEAR / service manifest

gear-manifest.yaml is an organisation-defined convention, not a GitHub-reserved filename. It links the repository to the enterprise service or asset catalogue. Start from gear-manifest.yaml.example and adapt it to the approved schema.

Recommended fields:
- GEAR Asset ID / service ID.
- Business domain and product owner.
- Technical owner and support team.
- Cost centre and environment.
- Data classification, residency and retention.
- Criticality, RTO/RPO and support hours.
- Repository, deployment model, ADR directory and recovery runbook.

Do not invent production asset IDs or data classifications.

## Architecture Decision Records

Store one ADR per material decision under docs/adr/, for example:
- 0001-private-networking-strategy.md
- 0002-terraform-state-layout.md
- 0003-workload-identity-federation.md
- 0004-container-runtime-selection.md
- 0005-reusable-workflow-standard.md

Each ADR states context, options, decision, consequences, security/data/FinOps impact, operational owner, evidence, rollback and approvers. The starting template is docs/adr/0000-adr-template.md.

## Traceability chain
1. Issue form captures business demand, reuse/build-vs-buy and constraints.
2. Design Authority reviews material decisions and exceptions.
3. Accepted decision receives an ADR and asset registration.
4. Manifest links the repository to owner, classification, cost and runbooks.
5. PR and deployment records reference work item, GEAR ID and ADR.

This connects business demand to approved architecture, implementation and production operation.
