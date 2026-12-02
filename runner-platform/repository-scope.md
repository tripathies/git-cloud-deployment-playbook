# Repository scope and rollout allowlist

## Inventory snapshot

On 2026-12-02, the connected GitHub account exposed 16 repositories owned by tripathies: 4 private and 12 public. Only the four private repositories below are in the initial ACA runner allowlist.

| Repository | Visibility | Runner job | Rollout |
|---|---|---|---|
| tripathies/rahulsite | Private | aca-gha-rahulsite | Pilot first |
| tripathies/Stock | Private | aca-gha-stock | Phase 2 |
| tripathies/Cloudedrivepro | Private | aca-gha-cloudedrivepro | Phase 2 |
| tripathies/infrastructure-deployments | Private | aca-gha-infra-deployments | Phase 2 |

The other 12 repositories were public at inventory time and are excluded. Public repositories must continue to use GitHub-hosted runners. Re-check visibility before adding a repository.

## Why not one job for all repositories?

The KEDA scaler can inspect multiple repositories in some configurations, but the runner container has a fixed repository URL when config.sh runs. A single fixed runner cannot safely accept jobs from four repositories. A dispatcher that maps queue events to a repository and dynamically chooses the registration URL would add another always-on service and more failure modes.

The cost-first pattern is four ACA Event Jobs: same Container Apps Environment, same non-secret runner image, same GitHub App installation restricted to the four private repos, same Key Vault secret, same runner label, but distinct repository metadata and fixed GH_REPO values.

## Adding a repository later

1. Confirm visibility is Private and owner is tripathies.
2. Confirm it genuinely needs Azure deployment access.
3. Add it to the GitHub App selected-repository allowlist.
4. Create a new ACA Event Job for that exact repository.
5. Create repository/environment-specific OIDC federated credentials.
6. Scope Azure RBAC to the minimum target.
7. Update this inventory and the provisioning allowlist.
8. Verify the repository has no public fork workflow routed to this runner.

Do not use wildcard discovery that could include public repositories.

## Organization migration option

If you create a GitHub Organization and deliberately transfer repositories, evaluate organization-scoped runners and runner groups. Restrict the runner group to approved private repositories and workflows. Re-evaluate OIDC subjects after migration because repository owner/name changes. Do not migrate merely to save four small Event Jobs.
