# Azure Container Apps ephemeral GitHub runners

Cost-first, repository-scoped runner platform for private repositories owned by tripathies.

## Decision

- One Azure Container Apps Event Job per private repository.
- KEDA GitHub runner scaler with a dedicated GitHub App; no permanent PAT.
- Repository scope because tripathies is a personal GitHub account, not a GitHub Organization.
- One shared Container Apps Environment, one non-secret runner image, one Key Vault and one bootstrap identity.
- Each runner registers with --ephemeral, accepts one job and is discarded.
- GitHub-hosted runners handle PR validation, tests, scans, Docker builds and image pushes.
- ACA runners are reserved for trusted Azure deployment jobs.
- Never use these runners for public repositories or fork-originated code.

## Current repository scope

GitHub inventory checked 2026-12-02: 16 repositories under tripathies; 4 private and 12 public. Initial allowlist:

| Repository | Visibility | ACA job |
|---|---|---|
| tripathies/rahulsite | Private | aca-gha-rahulsite |
| tripathies/Stock | Private | aca-gha-stock |
| tripathies/Cloudedrivepro | Private | aca-gha-cloudedrivepro |
| tripathies/infrastructure-deployments | Private | aca-gha-infra-deployments |

All public repositories remain on GitHub-hosted runners. Never install the runner GitHub App on a public repository. Refresh this allowlist before adding repositories.

## Why four jobs?

Runner registration is repository-scoped for a personal account. A runner must register against the same repository whose queue caused its job execution. KEDA can inspect multiple repositories, but a fixed runner URL cannot dynamically retarget itself to another repository. Create four ACA Event Jobs, each with one repository queue rule and one fixed owner/repo URL.

A shared organization-level runner pool is a future option only after moving repositories to a GitHub Organization and deliberately changing runner scope and runner groups. Do not migrate repositories solely to reduce the number of jobs.

## Platform topology

- Resource group: rg-gha-aca-runners-dev
- Container Apps Environment: cae-gha-runners-dev
- User-assigned identity: id-gha-aca-bootstrap
- Key Vault secret: github-runner-app-private-key
- Runner image: public, non-secret bootstrap image in GHCR; no dedicated ACR for the cost-first pilot
- Runner label: aca-azure-deploy
- KEDA polling: 60 seconds, ETags enabled
- Max executions: 1 per repository job
- CPU / memory: 1 vCPU / 2 GiB
- Timeout: 60 minutes initially
- Retry: 0 initially

## Contents

- architecture.md — trust boundaries and end-to-end design
- repository-scope.md — private repository allowlist and personal-account constraints
- security.md — GitHub App, Key Vault, managed identity, OIDC and workflow security
- orchestration.md — KEDA and Container Apps job settings
- cost-controls.md — free-grant arithmetic, budgets and cost guardrails
- operations-runbook.md — setup, validation, failure handling, rotation and rollback
- REFERENCES.md — authoritative Microsoft, KEDA and GitHub sources and assumptions
- container/ — non-secret runner image and ephemeral bootstrap
- scripts/create-repo-jobs.sh — creates one Event Job per allowlisted private repository
- examples/aca-runner-private-repo.yml.example — workflow example, not active in this public repository
- diagrams/aca-runner-platform.svg — architecture diagram

## Critical platform limitation

Azure Container Apps Jobs do not support Docker-in-Docker. Do not put docker build, Docker socket mounts or privileged mode into an ACA runner workflow. Build container images on GitHub-hosted runners (or a separate managed remote build service), publish an immutable image digest, then deploy that digest from the ACA runner.

## Implementation order

1. Confirm subscription, region and existing Log Analytics workspace.
2. Create the GitHub App and install it on the four private repositories only.
3. Store its private key in Key Vault and grant the bootstrap identity secret-read access.
4. Publish the non-secret bootstrap image to a public GHCR package, after reviewing package visibility and terms.
5. Create one shared Container Apps Environment and one Event Job for rahulsite.
6. Prove one non-destructive pilot, then create the other three jobs.
7. Add the runner label only to trusted deployment jobs in private repositories.
8. Measure cost and queue-to-ready latency before increasing CPU, timeout or concurrency.

This is a blueprint and starter kit. It does not create Azure resources, GitHub Apps, secrets or federated credentials automatically. Follow operations-runbook.md before provisioning.
