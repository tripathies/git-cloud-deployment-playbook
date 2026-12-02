# Azure Kubernetes Service (AKS) deployment runbook

This runbook covers delivery of an existing application container to an existing AKS cluster. Cluster creation, networking, node pools, identity, ingress and policy are platform infrastructure concerns and should be provisioned by a reviewed Terraform/Bicep platform stack.

## 1. Target architecture

~~~text
Developer / VS Code
       │ Git branch + PR
       ▼
GitHub repository ── protected merge / approval
       │
       ▼
GitHub Actions build job ── OIDC ── Microsoft Entra
       │                                      │
       │ build + test                         ▼
       │                              ACR push permission
       ▼                                      │
Container image ── immutable SHA tag ──► Azure Container Registry
                                              │
                                              │ captured image digest
                                              ▼
GitHub Actions deploy job ── OIDC ── AKS user credential
                                              │
                                      kubelogin / kubectl
                                              │
                                              ▼
                                  Namespace-scoped deployment
                                              │
                                  rollout status + health checks
                                              ▼
                                          AKS Service
                                              │
                                  approved ingress / gateway
                                              ▼
                                            Users
~~~

## 2. Cluster prerequisites

The target AKS platform team must provide:

- AKS cluster with a supported Kubernetes version and approved node pools.
- Microsoft Entra integration and the selected authorization model.
- Azure RBAC for Kubernetes Authorization enabled if using namespace-scoped Azure Kubernetes Service RBAC roles.
- ACR attached to the cluster or equivalent pull permissions assigned to the kubelet identity.
- Namespace and quota / LimitRange / NetworkPolicy policy.
- Ingress / Gateway API, DNS, TLS certificate and WAF design where external access is required.
- Container Insights / Azure Monitor, logs, metrics, alerts and diagnostic settings.
- Private endpoint / API server authorized network design where required.

### Attach ACR for image pulls

An administrator can connect the AKS kubelet identity to ACR using:

    az aks update \
      --resource-group <AKS_RESOURCE_GROUP> \
      --name <AKS_CLUSTER_NAME> \
      --attach-acr <ACR_NAME>

This operation needs permission to create the required role assignment. In a central enterprise platform, assign the equivalent pull role to the kubelet identity through the normal IAM process instead of granting broad rights to the application pipeline.

If the registry uses repository-level ABAC permissions, use the matching repository-reader role and condition rather than assuming the legacy AcrPull role is applicable.

## 3. GitHub Actions identity and RBAC

Create a user-assigned managed identity for the AKS GitHub Environment, for example aks-prod. Add a federated credential whose subject is:

    repo:tripathies/git-cloud-deployment-playbook:environment:aks-prod

Set issuer https://token.actions.githubusercontent.com and audience api://AzureADTokenExchange.

Assign the identity:

1. Azure Kubernetes Service Cluster User Role on the AKS cluster, to retrieve a non-admin user kubeconfig.
2. Azure Kubernetes Service RBAC Writer scoped to the application namespace, when Azure RBAC for Kubernetes Authorization is enabled.
3. Only additional Azure resource permissions that the workflow demonstrably needs.

Do not use az aks get-credentials --admin. The pipeline must not receive cluster-admin credentials.

With native Kubernetes RBAC instead of Azure RBAC for Kubernetes, the platform team must map the workload identity / Entra principal to an approved Kubernetes RoleBinding in the namespace. Do not combine the two authorization models by guesswork.

## 4. GitHub Environment variables

Create GitHub Environment aks-dev and/or aks-prod and define:

- AZURE_AKS_DEPLOY_CLIENT_ID
- AZURE_TENANT_ID
- AZURE_SUBSCRIPTION_ID
- AZURE_RESOURCE_GROUP
- AKS_CLUSTER_NAME
- AKS_NAMESPACE (sample: sample-app)
- AKS_DEPLOYMENT_NAME (sample: sample-api)
- AKS_CONTAINER_NAME (sample: sample-api)
- ACR_NAME
- ACR_LOGIN_SERVER

The container-build Environment separately needs AZURE_ACR_BUILD_CLIENT_ID, tenant/subscription IDs and ACR configuration. The build identity pushes the image; the AKS identity changes the cluster deployment.

## 5. Network prerequisite for the runner

A public AKS API server with suitable authorized IP settings may be reachable from hosted runners, but hosted-runner outbound IP ranges change. Do not solve this by opening the API server to all internet addresses.

For a private AKS cluster or private ACR, use an approved self-hosted ephemeral GitHub Actions runner inside a VNet with:

- DNS resolution to private endpoints
- route and firewall access to AKS API, ACR and required Azure control-plane endpoints
- outbound access required by GitHub Actions runner registration and job execution
- patching, monitoring, ephemeral lifecycle and runner-group restrictions

The existing private-runner architecture document describes the runner control-plane pattern.

## 6. Deployment process

The callable workflow is .github/workflows/reusable-aks.yml. The example caller is examples/github-actions/callers/aks.yml.example.

The workflow:

1. Checks out the exact commit.
2. Builds the image and pushes an immutable commit tag to ACR.
3. Records the registry digest.
4. Authenticates to Azure through OIDC.
5. Installs kubectl and kubelogin.
6. Retrieves the AKS user credentials.
7. Converts kubeconfig to Azure CLI authentication.
8. Applies the namespace and Service.
9. Substitutes the immutable image digest into the Deployment manifest.
10. Applies the Deployment and waits for rollout success.

Review and adapt the sample manifest for port, probes, resource requirements, service account, secret references, security context and network policies. Inject secrets through Key Vault / CSI or an approved secret operator; do not put secrets in YAML or Git.

## 7. Verify deployment

    kubectl get nodes
    kubectl get namespaces
    kubectl get deployments -n sample-app
    kubectl get pods -n sample-app
    kubectl get services -n sample-app
    kubectl rollout status deployment/sample-api -n sample-app
    kubectl describe deployment/sample-api -n sample-app

Application checks should also validate the health endpoint through the approved ingress/gateway and confirm logs, metrics, alerts and dependencies.

## 8. Rollback

    kubectl rollout history deployment/sample-api -n sample-app
    kubectl rollout undo deployment/sample-api -n sample-app
    kubectl rollout status deployment/sample-api -n sample-app

For deterministic rollback, prefer redeploying a previously recorded image digest. A rollout undo may refer to an older ReplicaSet, but it does not roll back database schema or external state.

## 9. Security and production gates

- Build once; promote the same image digest.
- Scan the image and dependencies before release.
- Sign and attest images when supported by the organisation's supply-chain platform.
- Use namespace-scoped RBAC and a dedicated deploy identity per environment.
- Use protected GitHub Environments for production approval.
- Keep cluster API private where required; run deployment jobs on a network-connected runner.
- Use workload identity and Key Vault for runtime secrets.
- Define CPU/memory requests and limits, readiness/liveness probes, Pod Security standards and network policy.
- Include rollback, observability, backup and incident ownership in the service readiness review.

## Official references

- [AKS with GitHub Actions](https://learn.microsoft.com/en-us/azure/aks/kubernetes-action)
- [GitHub Actions deployment to AKS](https://docs.github.com/en/actions/how-tos/deploy/deploy-to-third-party-platforms/azure-kubernetes-service)
- [Azure Kubernetes Service RBAC](https://learn.microsoft.com/en-us/azure/aks/manage-azure-rbac)
- [AKS authenticate from Azure Container Registry](https://learn.microsoft.com/en-us/azure/aks/cluster-container-registry-integration)\n- [Azure built-in container roles](https://learn.microsoft.com/en-us/azure/role-based-access-control/built-in-roles/containers)
