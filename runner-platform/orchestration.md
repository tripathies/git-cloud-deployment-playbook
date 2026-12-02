# KEDA and Container Apps orchestration

## One job per private repository

| ACA Job | Repository | KEDA scope | Runner label |
|---|---|---|---|
| gha-rahulsite | tripathies/rahulsite | repo | aca-rahulsite |
| gha-stock | tripathies/Stock | repo | aca-stock |
| gha-cloudedrivepro | tripathies/Cloudedrivepro | repo | aca-cloudedrivepro |
| gha-infrastructure-deployments | tripathies/infrastructure-deployments | repo | aca-infrastructure-deployments |

Each KEDA scaler queries one repository only. A multi-repository scaler without a dispatch mechanism cannot safely tell a fixed runner bootstrap which repository URL to register against. One job per repository avoids a separate always-on broker.

## Initial settings

| Setting | Value |
|---|---:|
| Trigger | Event |
| Scale rule | github-runner |
| Polling interval | 30 seconds |
| Minimum executions | 0 |
| Maximum executions | 1 per repo job |
| Target queue length | 1 |
| ETags | true |
| CPU / memory | 1 vCPU / 2 GiB |
| Completion count | 1 |
| Parallelism | 1 |
| Retry limit | 0 |
| Replica timeout | 3,600 seconds |
| Runner scope | repo |
| Runner | --ephemeral; one job |

Four jobs with maxExecutions=1 permit up to four concurrent executions across the account. This is not a global account-wide limit. If strict global serialization is required, introduce an external lock with lease expiry and crash recovery; do not assume GitHub concurrency groups provide a cross-repository mutex.

## KEDA scaler metadata

Each job uses:
- githubAPIURL=https://api.github.com
- owner=tripathies
- runnerScope=repo
- repos=<one exact repository name>
- labels=<one unique runner label>
- targetWorkflowQueueLength=1
- enableEtags=true
- applicationID=<GitHub App ID>
- installationID=<GitHub App installation ID>

Authentication maps appKey to the Container Apps secret named github-app-private-key. The runner container receives the same secret through a secret-reference environment variable. The private key is never part of the image.

## Lifecycle

1. A trusted workflow queues with labels self-hosted, linux, x64 and its repository-specific label.
2. KEDA polls only that repository's queue using GitHub App authentication.
3. A matching job triggers one ACA execution.
4. The container creates a short-lived App JWT and installation token.
5. The bootstrap requests a repository runner-registration token.
6. Runner registers with --ephemeral, accepts one job and exits.
7. Container Apps execution completes; no persistent runner workspace remains.

## Retry and queue behaviour

Do not automatically retry deployments at the ACA job layer during the pilot. An infrastructure deployment may partially change resources before failing; duplicate execution can be unsafe. Inspect state and logs before rerunning.
