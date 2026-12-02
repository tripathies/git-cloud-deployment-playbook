# Operations runbook

## Prerequisites

- Azure subscription and region selected.
- Microsoft.App resource provider registered; Microsoft.OperationalInsights only if using Log Analytics.
- Container Apps Consumption environment available or approved to create.
- Dedicated GitHub App created and installed only on the four private repositories.
- GitHub App PEM stored in Key Vault.
- User-assigned managed identity created and granted Key Vault Secrets User.
- Non-secret bootstrap image published to GHCR or approved MCR bootstrap approach selected.
- Separate Azure OIDC deployment identities configured for each repository/environment.
- GitHub Actions enabled in each private repository.

## GitHub App setup

Create a dedicated App such as tripathies-aca-ephemeral-runners:
- Repository permissions: Actions Read, Administration Read and write, Metadata Read.
- Install only on rahulsite, Stock, Cloudedrivepro and infrastructure-deployments.
- Disable webhooks if KEDA polling is the only mechanism.
- Record App ID and installation ID as non-secret configuration.
- Store the PEM private key in Key Vault, for example github-runner-app-private-key.

Never paste the PEM into a shell command, issue, chat, workflow or repository file.

## Provisioning sequence

1. Deploy shared Container Apps Environment and UAMI.
2. Assign the UAMI Key Vault Secrets User on the required vault/secret.
3. Confirm the ACA job secret is a Key Vault reference and uses the UAMI.
4. Create the rahulsite Event Job only using scripts/create-repo-jobs.sh with PILOT_ONLY=true.
5. Verify KEDA scaler auth, repo metadata, label and execution limits.
6. Trigger the safe pilot workflow in rahulsite.
7. Verify one runner registered, accepted one job, deregistered and ACA execution completed.
8. Test Azure OIDC separately with a read-only operation.
9. Add the other three jobs only after the pilot passes.

The script uses Key Vault reference syntax and Azure CLI Container Apps job options. Validate the installed Azure CLI extension version and secret-reference syntax in the target subscription before first deployment. Never substitute the actual PEM value into the script.

## Pilot acceptance criteria

- [ ] Only rahulsite is installed in the GitHub App during the pilot.
- [ ] Public repositories cannot route to the runner.
- [ ] KEDA uses GitHub App auth and ETags.
- [ ] Runner registers to the intended repo URL and label.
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
| Workflow queued too long | Label mismatch, App not installed, scaler auth error, max executions reached | Check label, App install, KEDA scaler status and job config |
| Scaler 401/403 | Wrong App ID, installation ID, PEM or App permissions | Verify App installation and permissions |
| Runner registration 403/404 | Wrong owner/repo, endpoint or Administration permission | Verify repo URL and App permission |
| Key Vault secret unavailable | UAMI missing or role not assigned | Verify job identity and Key Vault role scope |
| Runner starts but receives no job | Label mismatch or wrong repository URL | Compare runs-on, scaler labels and GH_OWNER/GH_REPO |
| Job killed at 60 minutes | ACA timeout | Inspect logs; increase only after cost review |
| Docker command fails | ACA Jobs do not support Docker-in-Docker | Move build to GitHub-hosted or remote builder |
| Private AKS unreachable | Missing VNet/DNS/route | Add approved private network path and re-evaluate cost |

## Credential rotation

1. Create a replacement GitHub App private key.
2. Add it as a new Key Vault secret version.
3. Update ACA Key Vault secret reference if version-pinned; otherwise verify latest-version resolution.
4. Confirm scaler polling and one test registration.
5. Revoke the old App key.
6. Record rotation date and owner.

## Rollback / disable

- Remove ACA runner label from deployment workflows or switch runs-on to GitHub-hosted.
- Disable/delete ACA Event Jobs.
- Keep Key Vault secret until executions stop.
- Revoke GitHub App installation or remove selected repositories if retiring.
- Remove role assignments and identities only after checking for shared use.
- Delete the Container Apps Environment, logging resources and resource group only after confirming no other apps share them.

Never increase concurrency, grant broader RBAC or add private networking to work around an error before identifying its cause.
