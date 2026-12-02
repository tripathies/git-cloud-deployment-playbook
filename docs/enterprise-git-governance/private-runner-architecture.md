# Ephemeral Private Runner Architecture — Azure Container Apps Jobs

Use this advanced design when workflows must reach private Azure endpoints, private ACR, private Terraform state or internal APIs that standard GitHub-hosted runners cannot reach.

![Ephemeral private runner](../../diagrams/ephemeral-private-runner.svg)

## Runtime sequence
1. A trusted workflow requests a runner label such as self-hosted and aca-vnet.
2. GitHub queues the job.
3. An event-driven Azure Container Apps Job starts a clean runner execution.
4. The runner container starts inside a dedicated VNet subnet with approved DNS and egress.
5. Managed identity pulls the runner image and retrieves the GitHub App private key from Key Vault.
6. The runner requests a short-lived registration token through the GitHub App.
7. It registers with --ephemeral --unattended, executes one job and deregisters.
8. Logs are exported to external storage before the container terminates.
9. The workflow independently uses GitHub OIDC to authenticate to Azure.

## Three core files

| File | Purpose |
|---|---|
| Dockerfile | Pinned base image, Actions runner, Azure CLI, Terraform, policy scanners and runtimes; non-root user |
| entrypoint.sh | Managed-identity secret retrieval, GitHub App token request, ephemeral registration and cleanup |
| github-runner-infrastructure.yml or Terraform equivalent | Container Apps Job, dedicated subnet, identity, Key Vault/registry access, event trigger/scaler, timeout and execution limits |

## Security boundaries
- Dedicated runner subnet; do not mix with application subnets.
- Private DNS for private endpoints and restricted outbound egress.
- GitHub App permissions limited to required repository scope.
- Never log private keys, registration tokens or OIDC tokens.
- Runner group restricted to approved repositories and trusted workflows.
- Never run arbitrary fork PR code on a production-connected runner.
- Separate runner bootstrap, Terraform plan and apply identities.
- Forward logs externally before ephemeral teardown.

## Cost and operations
GitHub's --ephemeral registration assigns one job to a runner. Azure Container Apps Jobs can provide event-driven execution. Scale-to-zero reduces idle runner compute; it does not remove costs for networking, Key Vault, registry storage, logs, egress or active job execution.

## Validation checklist
- [ ] GitHub App permissions and repository scope reviewed.
- [ ] Registration token short-lived and never logged.
- [ ] Runner uses --ephemeral.
- [ ] Runner group access restricted.
- [ ] Image patched, pinned and runs non-root.
- [ ] Runner subnet and egress restricted.
- [ ] Key Vault access via managed identity tested.
- [ ] OIDC issuer, subject, audience and cloud RBAC tested.
- [ ] Plan/apply identities separated.
- [ ] Logs retained externally.
- [ ] Queue scaling, max executions, timeout and retries tested.
- [ ] Idle and active costs measured.

## References
- [Microsoft Learn: CI/CD runners with Azure Container Apps Jobs](https://learn.microsoft.com/en-us/azure/container-apps/tutorial-ci-cd-runners-jobs)
- [GitHub: Ephemeral self-hosted runners](https://docs.github.com/en/actions/reference/runners/self-hosted-runners)


## Cost-first implementation

The detailed implementation is maintained in [runner-platform](../../runner-platform/README.md). The current connected account inventory contains four private repositories and twelve public repositories. Only the private repositories are allowlisted. Because this is a personal GitHub account, use one repository-scoped Container Apps Event Job per private repository; do not configure an organization-wide runner group unless the repositories are intentionally migrated to a GitHub Organization.

The runner platform uses GitHub App authentication for KEDA queue detection and runner registration, Key Vault for the App PEM, a bootstrap user-assigned managed identity, and a separate GitHub OIDC identity for each deployment boundary. Start with the rahulsite pilot and scale out only after cost and security acceptance.

