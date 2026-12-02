# Runner bootstrap container

The image contains no GitHub App key, registration token or Azure credential.

Build from the repository root:
    docker build -f runner-platform/container/Dockerfile -t ghcr.io/OWNER/aca-gha-runner-bootstrap:0.1.0 .

Publish only after reviewing the image contents. A public GHCR package is acceptable only because the image contains no credentials. If policy requires a private package, use an existing ACR and include its storage and pull costs.

Required runtime configuration:
- GH_OWNER: tripathies
- GH_REPO: one repository name
- GH_APP_ID: GitHub App ID
- GH_APP_INSTALLATION_ID: installation ID
- GH_APP_PRIVATE_KEY: PEM from Key Vault secret reference
- RUNNER_VERSION: exact tested runner version
- RUNNER_SHA256: verified checksum for matching archive
- RUNNER_LABELS: aca-azure-deploy

Before production: pin ubuntu:24.04 to a reviewed image digest; pin Python dependencies; obtain runner version and SHA256 from official trusted release metadata; run as UID 10001; no privileged mode, Docker socket or persistent volume. Keep runner software within GitHub's supported update window because automatic updates are disabled. This is a starter and must be validated against the chosen ACA API and runner release.
