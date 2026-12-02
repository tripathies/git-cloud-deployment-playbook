# Contributing

## Before starting
- Read README.md, the Enterprise Git Governance guide and relevant architecture decision records.
- For material architecture/platform changes, submit the GEAR Stage-Gate intake before implementation.
- Identify the service owner, data classification, risk tier and impacted environments.
- Never commit credentials, private keys, Terraform state or plan files, restricted data or production logs.

## Branch and commit convention
Use short-lived branches:
- feature/<work-item>-short-description
- fix/<work-item>-short-description
- hotfix/<incident-id>-short-description

Keep commits focused and link changes to a work item.

## Pull request
- Complete the PR template.
- Explain the business reason, architecture choice and operational impact.
- Include test/scan/plan evidence; do not claim checks passed unless run.
- Include migration, deployment, monitoring and rollback steps.
- Request the relevant CODEOWNERS.

## Local validation
- Terraform: fmt, init, validate and plan where safe.
- Node.js: clean install, lint, unit/integration tests and production build.
- Containers: build, scan, run tests and record image digest.
- Documentation: verify links and diagrams resolve.

## Merge and release
Merge only when required reviews, status checks and conversations are complete. Production releases follow protected environment and change-management controls. Do not bypass a failed check by deploying manually.
