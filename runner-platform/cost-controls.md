# Cost model and guardrails

## Azure Container Apps Consumption free grant

Per subscription and calendar month, Consumption includes:
- 180,000 vCPU-seconds
- 360,000 GiB-seconds
- 2 million HTTP requests (not applicable to an Event Job without ingress)

The free grant is shared across eligible Consumption workloads in the subscription, not reserved for the runner. Event Job executions are billed at active rates while running.

## Initial compute arithmetic

At 1 vCPU and 2 GiB:
- CPU grant: 180,000 / 3,600 = 50 vCPU-hours.
- Memory grant: 360,000 / 2 / 3,600 = 50 hours at 2 GiB.
- The theoretical allowance is therefore 50 runner-hours per month, assuming no other eligible Consumption workloads use the grant.

Examples before other workloads and cold-start overhead:
- 30 jobs × 10 minutes = 5 hours.
- 100 jobs × 15 minutes = 25 hours.
- 200 jobs × 15 minutes = 50 hours.

The runner's actual free capacity is lower if other Container Apps workloads consume the same grant. Include bootstrap time and image pull time in measured execution duration.

## Cost-first decisions

1. Pilot one repository, one execution maximum, 1 vCPU / 2 GiB and 60-minute timeout.
2. Use a public, non-secret GHCR bootstrap image to avoid a dedicated ACR for the runner. Verify package visibility and current GitHub Packages terms. The image must contain no keys or tenant-specific configuration.
3. Reuse an approved Log Analytics workspace where possible. Review ingestion and retention costs.
4. Do not add NAT Gateway, Azure Firewall, private endpoints or private DNS zones for the pilot unless private target access requires them.
5. Share one Container Apps Environment and Key Vault.
6. Maximum one execution per repository job.
7. Timeout 60 minutes; retry 0.
8. Keep CI and Docker image builds on GitHub-hosted runners.
9. Delete pilot resources if measured value does not justify the platform.

## Charges outside the free compute grant

Potential charges include Log Analytics ingestion/retention, Key Vault operations, ACR if a private runner image is later chosen, Private Endpoint, Private DNS, NAT Gateway, Firewall, outbound data transfer and any compute above the shared grant.

## Budget and alerts

Create a Cost Management budget at the runner resource group where supported and a subscription budget for the shared Container Apps subscription. Start with low alert thresholds in the subscription billing currency. Budgets notify; they do not automatically stop jobs.

Monitor failed executions, bootstrap failures, KEDA authentication errors, GitHub API rate limits, execution count, duration near timeout, Key Vault authorization failures, CPU/GiB-seconds, Log Analytics ingestion and queue-to-runner-ready p50/p95.

Tags: workload=github-runner, environment=dev, owner=platform, cost_center=engineering, managed_by=iac.

## Monthly review

Record executions per repo, total active compute, free grant consumed by other workloads, logs, Key Vault operations, network charges, queue latency, job duration and failed/orphaned runner count. The target is low incremental cost, not a promise of zero Azure bill.
