# Runner bootstrap container

The image contains no GitHub App key, registration token or Azure credential.

## Build

The active build workflow is .github/workflows/build-aca-runner-image.yml at the repository root. It builds with context runner-platform/container, requires an exact GitHub Actions runner version and verified SHA-256, and requires an exact Azure CLI apt package version for Ubuntu Noble.

The workflow publishes to ghcr.io/tripathies/aca-github-runner. After the first push, set the GHCR package visibility to Public so Azure Container Apps can pull anonymously. Then use the immutable image digest in the Bicep deployment. Do not use a mutable latest tag.

## Runtime configuration

- GITHUB_OWNER: tripathies
- GITHUB_REPOSITORY: one repository name
- GITHUB_APP_ID: GitHub App ID
- GITHUB_APP_INSTALLATION_ID: installation ID
- GITHUB_APP_PRIVATE_KEY: PEM from Container Apps job secret reference
- RUNNER_LABEL: unique label such as aca-rahulsite

The entrypoint obtains a short-lived installation token and runner registration token, registers with --ephemeral, accepts one job and exits.

## Security

Before production, pin ubuntu:24.04 to a reviewed image digest; keep runner and Azure CLI versions pinned; run as UID 10001; no privileged mode, Docker socket or persistent volume. Keep runner software within GitHub's supported update window because automatic updates are disabled. Build and scan the image before promoting it.
