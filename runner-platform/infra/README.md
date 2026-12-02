# Runner infrastructure

main.bicep creates one Container Apps Workload Profiles v2 environment and one event-driven job per configured private repository. Each job has a KEDA GitHub runner scaler, repository-specific label and one-job ephemeral runner.

The template does not create the GitHub App, Azure deployment identities, workload ACRs, AKS clusters or application resources.

Pilot with repositoryNames ["rahulsite"] and maxExecutionsPerRepository 1. The default log destination is none. For production, pass an existing Log Analytics workspace ID and shared key, with daily cap and retention configured on that workspace.

The runner image must be public GHCR and pinned by digest. Dockerfile build requires an exact runner version and verified SHA-256.

Set the environment variables described in ../docs/operations.md, then run:

\`\`\`bash
bash runner-platform/infra/deploy.sh
\`\`\`

Review the deployment result and inspect the Container Apps Jobs before enabling repository workflows.
