# KEDA and Container Apps orchestration

## One job per private repository

| ACA Job | owner | runnerScope | repos | Runner URL |
|---|---|---|---|---|
| aca-gha-rahulsite | tripathies | repo | rahulsite | https://github.com/tripathies/rahulsite |
| aca-gha-stock | tripathies | repo | Stock | https://github.com/tripathies/Stock |
| aca-gha-cloudedrivepro | tripathies | repo | Cloudedrivepro | https://github.com/tripathies/Cloudedrivepro |
| aca-gha-infra-deployments | tripathies | repo | infrastructure-deployments | https://github.com/tripathies/infrastructure-deployments |

## Initial settings

| Setting | Value |
|---|---:|
| Trigger | Event |
| Scale rule | github-runner |
| Polling interval | 60 seconds |
| Minimum executions | 0 |
| Maximum executions | 1 per repo job |
| Target queue length | 1 |
| ETags | true |
| CPU / memory | 1 vCPU / 2 GiB |
| Completion count | 1 |
| Parallelism | 1 |
| Retry limit | 0 |
| Replica timeout | 3600 seconds |
| Runner label | aca-azure-deploy |
| Runner scope | repo |

## KEDA scaler metadata

- githubAPIURL=https://api.github.com
- owner=tripathies
- runnerScope=repo
- repos=<one repository name>
- labels=aca-azure-deploy
- targetWorkflowQueueLength=1
- enableEtags=true
- applicationID=<GitHub App ID>
- installationID=<GitHub App installation ID>

Authentication maps appKey to the Container Apps secret containing the Key Vault reference. The runner container receives the same secret through a secret-reference environment variable.

## Lifecycle

1. A trusted workflow queues a job with labels self-hosted, linux, x64 and aca-azure-deploy.
2. KEDA queries only that repository's queue using GitHub App auth.
3. A matching queued job triggers one ACA execution.
4. The container retrieves the GitHub App PEM using its UAMI.
5. Bootstrap generates an installation token and runner registration token.
6. Runner registers with --ephemeral and accepts one job.
7. GitHub deregisters the runner after the job.
8. ACA execution completes; no persistent workspace remains.

## Concurrency boundary

Each of the four jobs has maxExecutions=1. The platform can therefore run up to four deployments concurrently, one per repository. This is not a global account-wide concurrency limit. Start with only rahulsite. When enabling all four, decide whether four simultaneous deployments are acceptable. If strict global serialization is required, add an Azure Storage lease or external lock with expiry and crash recovery. GitHub concurrency groups are repository-scoped, not a cross-repository mutex.

## Retry and queue behaviour

Do not automatically retry deployments at the ACA job layer during the pilot. A deployment may partially modify infrastructure before failure; an automatic duplicate execution can be unsafe. Keep the job queued while capacity starts, alert on abnormal queue duration, inspect logs and manually rerun only after checking target state.
