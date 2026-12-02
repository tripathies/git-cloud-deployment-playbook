#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
: "$GH_OWNER"
: "$GH_REPO"
: "$GH_APP_ID"
: "$GH_APP_INSTALLATION_ID"
: "$GH_APP_PRIVATE_KEY"
: "$RUNNER_VERSION"
: "$RUNNER_SHA256"
: "$RUNNER_LABELS"
case "$GH_REPO" in */*|"") echo "GH_REPO must be a repository name only" >&2; exit 2 ;; esac
RUNNER_DIR="$RUNNER_HOME"
mkdir -p "$RUNNER_DIR"
cd "$RUNNER_DIR"
case "$(uname -m)" in x86_64) RUNNER_ARCH=x64 ;; aarch64|arm64) RUNNER_ARCH=arm64 ;; *) echo "Unsupported architecture" >&2; exit 2 ;; esac
TARBALL="actions-runner-linux-$RUNNER_ARCH-$RUNNER_VERSION.tar.gz"
URL="https://github.com/actions/runner/releases/download/v$RUNNER_VERSION/$TARBALL"
curl --fail --silent --show-error --location --retry 3 --output "$TARBALL" "$URL"
echo "$RUNNER_SHA256  $TARBALL" | sha256sum --check --status || { echo "Runner archive checksum mismatch" >&2; exit 1; }
tar xzf "$TARBALL"
rm -f "$TARBALL"
REGISTRATION_TOKEN="$(GH_OWNER="$GH_OWNER" GH_REPO="$GH_REPO" GH_APP_ID="$GH_APP_ID" GH_APP_INSTALLATION_ID="$GH_APP_INSTALLATION_ID" GH_APP_PRIVATE_KEY="$GH_APP_PRIVATE_KEY" /opt/runner/venv/bin/python /opt/runner/get_registration_token.py)"
unset GH_APP_PRIVATE_KEY
test -n "$REGISTRATION_TOKEN"
./config.sh --url "https://github.com/$GH_OWNER/$GH_REPO" --token "$REGISTRATION_TOKEN" --name "aca-$HOSTNAME" --labels "$RUNNER_LABELS" --ephemeral --unattended --disableupdate --work _work
unset REGISTRATION_TOKEN
exec ./run.sh
