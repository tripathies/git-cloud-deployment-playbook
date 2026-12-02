#!/usr/bin/env bash
set -euo pipefail

: "\${AZURE_SUBSCRIPTION_ID:?Set AZURE_SUBSCRIPTION_ID}"
: "\${AZURE_RESOURCE_GROUP:?Set AZURE_RESOURCE_GROUP}"
: "\${AZURE_LOCATION:?Set AZURE_LOCATION}"
: "\${GITHUB_APP_ID:?Set GITHUB_APP_ID}"
: "\${GITHUB_APP_INSTALLATION_ID:?Set GITHUB_APP_INSTALLATION_ID}"
: "\${GITHUB_APP_PRIVATE_KEY:?Set GITHUB_APP_PRIVATE_KEY}"
: "\${RUNNER_IMAGE:?Set RUNNER_IMAGE to an immutable GHCR digest}"

export RUNNER_REPOSITORIES="\${RUNNER_REPOSITORIES:-rahulsite}"
export RUNNER_ENVIRONMENT_NAME="\${RUNNER_ENVIRONMENT_NAME:-cae-gha-runners-dev}"
export RUNNER_MAX_EXECUTIONS_PER_REPOSITORY="\${RUNNER_MAX_EXECUTIONS_PER_REPOSITORY:-1}"
export RUNNER_CPU="\${RUNNER_CPU:-1}"
export RUNNER_MEMORY="\${RUNNER_MEMORY:-2Gi}"
export LOG_ANALYTICS_CUSTOMER_ID="\${LOG_ANALYTICS_CUSTOMER_ID:-}"
export LOG_ANALYTICS_SHARED_KEY="\${LOG_ANALYTICS_SHARED_KEY:-}"

az account set --subscription "$AZURE_SUBSCRIPTION_ID"
az group create --name "$AZURE_RESOURCE_GROUP" --location "$AZURE_LOCATION" --output none

PARAM_FILE="$(mktemp)"
chmod 600 "$PARAM_FILE"
cleanup() {
  if command -v shred >/dev/null 2>&1; then shred -u "$PARAM_FILE" 2>/dev/null || rm -f "$PARAM_FILE"
  else rm -f "$PARAM_FILE"; fi
}
trap cleanup EXIT

python3 - "$PARAM_FILE" <<'PY'
import json, os, sys
repos = [v.strip() for v in os.environ["RUNNER_REPOSITORIES"].split(",") if v.strip()]
if not repos:
    raise SystemExit("RUNNER_REPOSITORIES must not be empty")
params = {
 "location":{"value":os.environ["AZURE_LOCATION"]},
 "environmentName":{"value":os.environ["RUNNER_ENVIRONMENT_NAME"]},
 "githubOwner":{"value":"tripathies"},
 "githubAppId":{"value":os.environ["GITHUB_APP_ID"]},
 "githubAppInstallationId":{"value":os.environ["GITHUB_APP_INSTALLATION_ID"]},
 "githubAppPrivateKey":{"value":os.environ["GITHUB_APP_PRIVATE_KEY"]},
 "runnerImage":{"value":os.environ["RUNNER_IMAGE"]},
 "repositoryNames":{"value":repos},
 "runnerLabelPrefix":{"value":"aca"},
 "maxExecutionsPerRepository":{"value":int(os.environ["RUNNER_MAX_EXECUTIONS_PER_REPOSITORY"])},
 "runnerCpu":{"value":float(os.environ["RUNNER_CPU"])},
 "runnerMemory":{"value":os.environ["RUNNER_MEMORY"]},
 "logAnalyticsCustomerId":{"value":os.environ["LOG_ANALYTICS_CUSTOMER_ID"]},
 "logAnalyticsSharedKey":{"value":os.environ["LOG_ANALYTICS_SHARED_KEY"]}
}
with open(sys.argv[1], "w", encoding="utf-8") as f:
    json.dump({"$schema":"https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#","contentVersion":"1.0.0.0","parameters":params}, f)
PY

az deployment group create \
  --name "gha-runner-platform-$(date -u +%Y%m%d%H%M%S)" \
  --resource-group "$AZURE_RESOURCE_GROUP" \
  --template-file "$(dirname "$0")/main.bicep" \
  --parameters @"$PARAM_FILE" \
  --output table
echo "Deployment submitted. Inspect the Container Apps jobs before enabling repository workflows."
