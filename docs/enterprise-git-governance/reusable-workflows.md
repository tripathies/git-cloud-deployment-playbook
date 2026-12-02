# Reusable Workflow Design

## Why
Centralize stable CI/CD logic in a platform-owned repository. Application repositories should contain thin caller workflows with only trigger, path filter, inputs and deployment environment. This reduces copy/paste drift.

## Suggested split
- platform-ci.yml: language build/test and artifact publication.
- terraform-plan.yml: trusted IaC plan.
- terraform-apply.yml: protected apply of reviewed plan.
- deploy-webapp.yml: package deployment.
- deploy-function.yml: function package deployment.
- deploy-container.yml: image build/push and workload update.

## Caller responsibilities
A caller should specify:
- trigger (pull_request, push or workflow_dispatch),
- paths and branch filters,
- workflow inputs (service, working directory, environment),
- minimal job permissions,
- immutable reference to the approved reusable workflow.

## Reusable workflow responsibilities
A reusable workflow declares workflow_call inputs and secrets, runs approved pinned actions, validates inputs, authenticates with cloud federation, produces evidence and enforces environment dependencies.

## Controls
- Pin cross-repository reusable workflows to a reviewed tag or commit SHA.
- Validate all workflow_call inputs; never accept arbitrary shell fragments.
- Do not grant id-token: write to jobs that do not need federation.
- Do not pass secrets: inherit across trust boundaries. Pass only named secrets.
- Keep production environment protection on the deployment job/resource.
- Use artifact attestations/provenance where supported.
- Test the reusable workflow in a sandbox before broad rollout.
