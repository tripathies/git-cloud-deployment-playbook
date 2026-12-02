#!/usr/bin/env bash
# One ACA Event Job per explicitly allowlisted private repository.
# Requires Azure CLI + containerapp extension, ACA environment, UAMI,
# Key Vault secret and public non-secret runner image.
set -Eeuo pipefail
: "$AZURE_RESOURCE_GROUP"
: "$ACA_ENVIRONMENT"
: "$UAMI_RESOURCE_ID"
: "$KEY_VAULT_SECRET_URI"
: "$GITHUB_APP_ID"
: "$GITHUB_APP_INSTALLATION_ID"
: "$RUNNER_IMAGE"
: "$RUNNER_VERSION"
: "$RUNNER_SHA256"
: "$PILOT_ONLY"

OWNER=tripathies
LABEL=aca-azure-deploy
POLLING_INTERVAL=60
MAX_EXECUTIONS=1
CPU=1.0
MEMORY=2Gi
TIMEOUT=3600

if [ "$PILOT_ONLY" = "true" ]; then
  REPOSITORIES="rahulsite"
else
  REPOSITORIES="rahulsite Stock Cloudedrivepro infrastructure-deployments"
fi

for REPO in $REPOSITORIES; do
  case "$REPO" in
    rahulsite) JOB=aca-gha-rahulsite; RULE=github-rahulsite ;;
    Stock) JOB=aca-gha-stock; RULE=github-stock ;;
    Cloudedrivepro) JOB=aca-gha-cloudedrivepro; RULE=github-cloudedrivepro ;;
    infrastructure-deployments) JOB=aca-gha-infra-deployments; RULE=github-infra-deployments ;;
    *) echo "Repository not in reviewed private allowlist" >&2; exit 2 ;;
  esac
  echo "Creating/updating $JOB for $OWNER/$REPO"
  SECRET_SPEC="github-app-private-key=keyvaultref:$KEY_VAULT_SECRET_URI,identityref:$UAMI_RESOURCE_ID"
  az containerapp job create     --name "$JOB" --resource-group "$AZURE_RESOURCE_GROUP" --environment "$ACA_ENVIRONMENT"     --trigger-type Event --replica-timeout "$TIMEOUT" --replica-retry-limit 0     --replica-completion-count 1 --parallelism 1 --image "$RUNNER_IMAGE"     --min-executions 0 --max-executions "$MAX_EXECUTIONS" --polling-interval "$POLLING_INTERVAL"     --scale-rule-name "$RULE" --scale-rule-type github-runner     --scale-rule-metadata githubAPIURL=https://api.github.com "owner=$OWNER" runnerScope=repo       "repos=$REPO" "labels=$LABEL" targetWorkflowQueueLength=1 enableEtags=true       "applicationID=$GITHUB_APP_ID" "installationID=$GITHUB_APP_INSTALLATION_ID"     --scale-rule-auth appKey=github-app-private-key     --secrets "$SECRET_SPEC"     --env-vars "GH_OWNER=$OWNER" "GH_REPO=$REPO" "GH_APP_ID=$GITHUB_APP_ID"       "GH_APP_INSTALLATION_ID=$GITHUB_APP_INSTALLATION_ID"       GH_APP_PRIVATE_KEY=secretref:github-app-private-key       "RUNNER_VERSION=$RUNNER_VERSION" "RUNNER_SHA256=$RUNNER_SHA256" "RUNNER_LABELS=$LABEL"     --cpu "$CPU" --memory "$MEMORY" --mi-user-assigned "$UAMI_RESOURCE_ID"
done

echo "Review scale rules, secret references, identity, timeout and concurrency before enabling workflows."
