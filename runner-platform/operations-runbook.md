# Operations runbook

## Prerequisites

- Azure subscription and region selected.
- Microsoft.App resource provider registered.
- Azure CLI authenticated to the intended subscription.
- Dedicated GitHub App installed only on the four private repositories.
- GitHub App ID, installation ID and PEM private key.
- Public GHCR runner image published and pinned by digest.
- Separate Azure OIDC deployment identities configured only for repositories/environments that deploy to Azure.

## GitHub App setup

Create a dedicated App:
- Repository permissions: Actions Read, Administration Read and write, Metadata Read.
- Install only on rahulsite, Stock, Cloudedrivepro and infrastructure-deployments.
- Disable webhooks if KEDA polling is the only mechanism.
- Record App ID and installation ID as non-secret configuration.
- Store the PEM as the Container Apps job secret github-app-private-key.

Never paste the PEM into a shell command, issue, chat, workflow or repository file. Supply it to the deploy wrapper through a protected environment variable; the wrapper writes a temporary mode-0600 deployment parameter file and removes it after deployment. Do not use shell tracing.

## Provisioning sequence

1. Create a resource group and select a region.
2. Create the GitHub App and install it on the four private repositories only.
3. Build the runner image with an exact Actions Runner version, verified SHA-256 and exact Azure CLI package version.
4. Publish the image to GHCR. Set the package visibility to Public; verify anonymous pull. Resolve and record the image digest.
5. Export AZURE_SUBSCRIPTION_ID, AZURE_RESOURCE_GROUP, AZURE_LOCATION, GITHUB_APP_ID, GITHUB_APP_INSTALLATION_ID, GITHUB_APP_PRIVATE_KEY, RUNNER_IMAGE and RUNNER_REPOSITORIES.
6. Start with RUNNER_REPOSITORIES=rahulsite and run bash runner-platform/infra/deploy.sh.
7. Verify the Bicep deployment and the gha-rahulsite Event Job.
8. Add the smoke-test workflow to rahulsite with runs-on label aca-rahulsite. Trigger manually.
9. Verify KEDA detects the queue, one runner registers, accepts one job, deregisters and the ACA execution completes.
10. Test Azure OIDC separately with a read-only Azure operation.
11. Add the other three repository jobs only after the pilot passes.

## Pilot acceptance criteria

- [ ] Only rahulsite is enabled in the ACA job configuration during pilot.
- [ ] GitHub App is installed only on the selected private repositories.
- [ ] Public repositories cannot route to the runner.
- [ ] KEDA uses GitHub App auth and ETags.
- [ ] Runner registers to intended repo URL and unique label.
- [ ] Runner is ephemeral and accepts one job.
- [ ] Runner is non-root; no Docker daemon, privileged mode or persistent volume.
- [ ] No PEM, JWT, installation token or registration token appears in logs.
- [ ] Runner deregisters after the job.
- [ ] Azure OIDC uses a separate deployment identity.
- [ ] Failed job does not automatically retry.
- [ ] Timeout is enforced.
- [ ] Cost and queue-to-ready latency are measured.

## Common failures

| Symptom | Likely cause | Response |
|---|---|---|
| Workflow queued too long | Label mismatch, App not installed, scaler auth error, max executions reached | Check label, App installation, scaler status and job config |
| Scaler 401/403 | Wrong App ID, installation ID, PEM or App permissions | Verify App installation and permissions |
| Runner registration 403/404 | Wrong owner/repo or Administration permission | Verify repo URL and App permissions |
| Runner starts but receives no job | Label mismatch or wrong repository URL | Compare runs-on, scaler labels and GITHUB_OWNER/GITHUB_REPOSITORY |
| Job killed at 60 minutes | ACA timeout | Inspect execution; increase only after cost review |
| Docker command fails | ACA Jobs do not support Docker-in-Docker | Move build to GitHub-hosted or remote builder |
| Private AKS unreachable | Missing VNet/DNS/route | Add approved private network path and re-evaluate cost |

## Credential rotation

1. Create a replacement GitHub App private key.
2. Deploy the replacement ACA job secret using the secure deployment wrapper.
3. Verify scaler polling and one test registration.
4. Revoke the old App key.
5. Record rotation date and owner.

## Rollback / disable

- Move deployment workflows back to ubuntu-latest.
- Remove the ACA runner label from deployment jobs.
- Delete per-repository Container Apps Jobs.
- Remove the GitHub App installation from repositories no longer using the runner.
- Revoke the old App private key.
- Delete the Container Apps Environment and resource group only after confirming no shared workloads use them.
- Review Log Analytics, registry, network and Key Vault resources separately.
