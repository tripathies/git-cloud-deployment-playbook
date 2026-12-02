# Enterprise Architecture and Security Instructions

These instructions guide GitHub Copilot and other coding assistants. They are advisory; they do not replace CI checks, CODEOWNERS, human review, organisation rulesets or release approvals.

## Repository governance
- Read the nearest README, ADR, service manifest and path-specific instructions before editing.
- Preserve ownership boundaries and deployment contracts.
- Do not invent GEAR IDs, team handles, cloud account IDs, regions, data classifications, costs or approvals.
- Prefer small, reviewable changes. Explain assumptions, files changed, tests actually run and remaining risks.
- Never claim an unperformed test, scan, approval or deployment passed.

## Infrastructure and cloud (infra/**)
- Separate reusable modules from environment root configurations; root owns providers, backend and composition.
- Use remote state with isolated keys by environment and independently operated root stack.
- Constrain provider versions and commit lock files.
- Prefer private access where required by approved landing-zone policy; do not expose a resource publicly to work around runner connectivity.
- Use managed/workload identity and least-privilege RBAC/IAM.
- Apply approved asset, domain, cost-centre, environment and data-classification tags.
- Make encryption, diagnostics, backup, network exposure and lifecycle explicit.
- Never commit secrets, state or plan files.

## Applications, APIs and AI (apps/**, apim/**, evals/**)
- Validate untrusted input server-side and authorize every sensitive resource/action.
- Keep credentials and connection strings out of source and browser bundles.
- Use versioned prompt-as-code when required.
- Use deterministic code/tools for financial, exposure or actuarial calculations; do not delegate exact arithmetic to an LLM.
- Bound agent loops, tool permissions, token use and execution time.
- Require human approval for state-mutating tools where policy demands it.
- Add tests/evaluation evidence when behaviour, prompts or model routes change.

## GitHub Actions (.github/workflows/**)
- Grant only required GITHUB_TOKEN permissions.
- Use OIDC/workload federation; do not add long-lived cloud client secrets.
- Pin third-party Actions to reviewed full commit SHAs in production.
- Separate untrusted PR validation from privileged deployment.
- Build once and promote the same immutable artifact/image digest.
- Use protected environments, concurrency per state/target, timeouts and bounded artifact retention.
