# Repository onboarding

## Eligibility

Only private repositories owned by tripathies may opt in. Current inventory (2026-12-02): rahulsite, Stock, Cloudedrivepro and infrastructure-deployments. Public repositories remain on GitHub-hosted runners. Re-check visibility before onboarding.

## Onboard a repository

1. Confirm it is private and owned by tripathies.
2. Add it to the GitHub App installation's selected repositories.
3. Add its exact name to RUNNER_REPOSITORIES for the Bicep deployment.
4. Deploy/update the matching ACA Job. Labels are:
   - rahulsite: aca-rahulsite
   - Stock: aca-stock
   - Cloudedrivepro: aca-cloudedrivepro
   - infrastructure-deployments: aca-infrastructure-deployments
5. Copy workflows/runner-smoke-test.yml to that repository's .github/workflows/runner-smoke-test.yml and change the label to its own.
6. Trigger manually. Confirm one runner accepts one job, deregisters and the ACA execution completes.
7. Only then move trusted deployment jobs to that runner label.

## Workflow policy

- Keep PR validation, especially fork PRs, on GitHub-hosted runners.
- Use the ACA runner only for trusted deployment jobs.
- Add environment: dev or environment: prod to deployment jobs.
- Use separate GitHub OIDC federated credentials for each repository and environment.
- Add id-token: write only to the Azure deployment job.
- Do not use a broad self-hosted label alone; specify the full custom label.
- Do not run untrusted branch code with production Azure permissions.

## Example (rahulsite only)

\`\`\`yaml
jobs:
  deploy:
    runs-on: [self-hosted, linux, x64, aca-rahulsite]
    environment: dev
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: actions/checkout@v4
      - uses: azure/login@v2
        with:
          client-id: \${{ vars.AZURE_CLIENT_ID }}
          tenant-id: \${{ vars.AZURE_TENANT_ID }}
          subscription-id: \${{ vars.AZURE_SUBSCRIPTION_ID }}
      - run: az account show
\`\`\`

## GitHub App

Create an App owned by tripathies and install it on the four private repositories only. Required repository permissions for KEDA's GitHub runner scaler:
- Actions: Read.
- Administration: Read and write.
- Metadata: Read.

Disable webhooks because KEDA polls. Record App ID and installation ID. Supply the private key securely to the ACA deployment; do not commit it. Rotate by deploying the replacement secret, validating scaler and runner registration, then revoking the old key.
