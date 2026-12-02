# Cost model and guardrails

## Azure Container Apps Consumption free grant

Per subscription and calendar month, Consumption includes:
- 180,000 vCPU-seconds
- 360,000 GiB-seconds
- 2 million HTTP requests (not applicable to an Event Job without ingress)

The grant is shared across eligible Consumption workloads in the subscription, not reserved for the runner. Event Job executions are billed at active rates while running.

## Initial compute arithmetic

At 1 vCPU and 2 GiB:
- CPU grant: 180,000 / 3,600 = 50 vCPU-hours.
- Memory grant: 360,000 / 2 / 3,600 = 50 hours at 2 GiB.
- The theoretical allowance is 50 runner-hours per month if no other eligible Consumption workload uses the grant.

Examples before other workloads and cold-start overhead:
- 30 jobs × 10 minutes = 5 hours.
- 100 jobs × 15 minutes = 25 hours.
- 200 jobs × 15 minutes = 50 hours.

The actual free capacity is lower if other Container Apps workloads consume the shared grant. Include image pull and bootstrap time in measured execution duration.

## Cost-first decisions

1. Pilot one repository, one execution maximum, 1 vCPU / 2 GiB and 60-minute timeout.
2. Use a public, non-secret GHCR runner image. After first push, set package visibility to Public so ACA can pull anonymously. No dedicated ACR is required for the runner.
3. Store GitHub App PEM as an ACA job secret in the pilot; no Key Vault/private endpoint by default.
4. Set Container Apps environment log destination to none for pilot. Production can use an existing capped Log Analytics workspace with short retention.
5. Do not add NAT Gateway, Azure Firewall, private endpoints or private DNS zones unless private target access requires them.
6. One shared Container Apps Environment; four repo-specific Event Jobs.
7. Maximum one execution per repository job; four maximum concurrent jobs if all are enabled.
8. Timeout 60 minutes; retry 0.
9. Keep CI and Docker image builds on GitHub-hosted runners.
10. Delete pilot resources if measured value does not justify the platform.

## Charges outside the free compute grant

Potential charges include Log Analytics ingestion/retention, Key Vault operations if enabled, ACR if a private runner image is later chosen, Private Endpoint, Private DNS, NAT Gateway, Firewall, outbound data transfer and compute above the shared grant.

## Budget and alerts

Create a Cost Management budget for the runner resource group where supported and a subscription budget for shared Container Apps usage. Use low alert thresholds (for example 50%, 80%, 100%). Budgets notify; they do not automatically stop jobs.

Monitor failed executions, bootstrap failures, KEDA auth errors, GitHub API rate limits, execution count, duration near timeout, CPU/GiB-seconds, optional log ingestion and queue-to-runner-ready p50/p95.

Tags: workload=github-runner, environment=dev, owner=platform, cost_center=engineering, managed_by=iac.

## Monthly review

Record executions per repository, total active compute, free grant consumed by other workloads, optional logs, network charges, queue latency, job duration and failed/orphaned runner count. The target is low incremental cost, not a promise of zero Azure bill.
