# Repository engineering instructions

These instructions guide AI coding assistants. They are advisory; they do not replace CI controls, human review, CODEOWNERS, rulesets or protected deployment environments.

## General
- Read the nearest README, ADR and path-specific instructions before editing.
- Do not invent tenant IDs, subscription IDs, regions, team handles, resource IDs, data classifications or secrets.
- Prefer small, reviewable changes. Explain assumptions and list files changed.
- Never remove security controls to make tests pass.
- Never commit credentials, tokens, certificates, private keys, customer data, Terraform state, plan files or unredacted logs.
- Do not claim a test, scan or deployment was performed unless it was.

## Infrastructure
- Follow .github/instructions/terraform.instructions.md.
- Separate reusable child modules from environment root configurations.
- Pin Terraform/provider constraints and commit each root configuration's lock file.
- Use remote state with isolated keys per environment and root stack.
- Use workload identity and least privilege; do not hardcode secrets.
- Make network exposure, diagnostics, encryption, tags, backup and lifecycle explicit.
- Never run terraform apply in a pull_request workflow.

## Applications
- Follow .github/instructions/application.instructions.md.
- Validate inputs server-side and authorize at the API/resource boundary.
- Keep secrets out of source and browser bundles.
- Add or update tests for behavioural changes.
- Include health checks, structured logs and redaction.

## CI/CD
- Follow .github/instructions/workflows.instructions.md.
- Use least-privilege GITHUB_TOKEN permissions and OIDC/workload federation.
- Pin third-party Actions to reviewed full commit SHAs in production.
- Build once and promote the same immutable artifact/image digest.
- Keep infrastructure provisioning and application deployment separate.
- Production deployment requires a protected environment and release approval.
- Report exact checks run, results, manual steps and remaining risks.
