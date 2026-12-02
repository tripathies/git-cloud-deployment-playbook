---
applyTo: ".github/workflows/**/*.yml,.github/workflows/**/*.yaml"
---
# GitHub Actions instructions
- Start with permissions: {} and grant only the permissions required by each job.
- Grant id-token: write only to jobs that use OIDC.
- Prefer OIDC/workload federation; never add long-lived cloud client secrets.
- Pin third-party Actions to reviewed full commit SHAs, with readable version comments.
- Separate untrusted PR validation from privileged deployment jobs.
- Never expose deployment credentials to fork PRs or untrusted code.
- Use protected GitHub Environments for deployment gates.
- Build once and promote the same artifact/image digest through environments.
- Set concurrency per Terraform state and production target; do not cancel active applies.
- Use explicit working directories, timeouts, artifact retention and failure handling.
- Never echo secrets or publish sensitive Terraform plans to public logs.
