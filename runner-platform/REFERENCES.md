# References and version checks

Use official documentation as the source of truth. Re-check versions and feature support before production rollout.

## Azure Container Apps

- Microsoft Learn — [Deploy self-hosted CI/CD runners with Container Apps Jobs](https://learn.microsoft.com/en-us/azure/container-apps/tutorial-ci-cd-runners-jobs)
  - Event-driven Container Apps Jobs, GitHub runner scale rule, job settings and networking.
  - Explicit limitation: Container Apps and Jobs do not support running Docker inside the container.
- Microsoft Learn — [Container Apps billing](https://learn.microsoft.com/en-us/azure/container-apps/billing)
  - Consumption free grant: 180,000 vCPU-seconds, 360,000 GiB-seconds and 2 million requests per subscription/month.
  - The grant is shared across eligible Consumption workloads; jobs are billed at active rates while executing.
- Microsoft TechCommunity — [Building Secure, Ephemeral GitHub Actions Runners on Azure Container Apps](https://techcommunity.microsoft.com/blog/azureinfrastructureblog/building-secure-ephemeral-github-actions-runners-on-azure-container-apps/4569209)
  - November 1, 2026 reference pattern for GitHub App auth, KEDA, Key Vault, managed identity, OIDC and MCR bootstrap.
  - Community implementation article; validate all commands and API versions against Microsoft Learn and current product documentation.

## KEDA

- KEDA — [GitHub Runner scaler](https://keda.sh/docs/latest/scalers/github-runner/)
  - Supports repo/org/enterprise scope, repository filtering, labels, GitHub App authentication and ETags.
  - GitHub App repository permissions: Actions read, Administration read/write, Metadata read.
  - The scaler's API query cost increases with repository and queued workflow volume; use explicit repository filtering and ETags.

## GitHub Actions

- GitHub Docs — [Self-hosted runners reference](https://docs.github.com/en/actions/reference/runners/self-hosted-runners)
  - GitHub recommends ephemeral runners for autoscaling.
  - Ephemeral runners accept one job and are automatically deregistered.
  - Forward runner logs to external storage before ephemeral teardown.
  - Disabled auto-update requires a maintained runner software update process.
- GitHub Docs — [Self-hosted runners overview](https://docs.github.com/en/actions/concepts/runners/self-hosted-runners)
  - Self-hosted runner usage is free; compute and operations are paid by the runner owner.
  - Public repositories should not use self-hosted runners because untrusted code can compromise the host.
- GitHub Docs — [Container registry](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry)
  - Public container images can be pulled anonymously.
  - Use immutable digests and source labels.
- GitHub Docs — [GitHub Packages billing](https://docs.github.com/en/billing/concepts/product-billing/github-packages)
  - Public packages are free; current Container Registry image storage and bandwidth policy is documented there. Re-check before relying on it for long-term cost assumptions.

## Design assumptions to validate

- Current GitHub account inventory is a snapshot, not a continuously updated allowlist.
- Container Apps CLI extension and Key Vault secret-reference syntax can change; validate in a disposable resource group.
- The runner Dockerfile and bootstrap scripts are starter implementation files. Build, scan and execute them in a non-production pilot before use.
- The free compute grant may already be consumed by other apps in the subscription.
- Private networking, NAT, firewall, logging and Key Vault can create charges even when runner compute is inside the free grant.
