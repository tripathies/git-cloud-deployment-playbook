# Azure delivery paths: infrastructure and workloads

This guide connects the workstation workflow, GitHub governance, Azure identity and workload release. Infrastructure provisioning and application deployment are separate pipelines with different permissions and rollback strategies.

## 1. End-to-end architecture

![VS Code to GitHub to Azure delivery](../../diagrams/vscode-github-azure-delivery.svg)

1. Developer edits code / IaC in VS Code.
2. Git pushes a feature branch to GitHub.
3. Pull request checks validate, test, scan and route reviews.
4. A protected merge to main or an approved release starts GitHub Actions.
5. The workflow uses OIDC to authenticate to Microsoft Entra.
6. Terraform provisions or changes Azure infrastructure using remote state.
7. Workload pipelines build packages or container images.
8. Images are stored in ACR and deployed to the selected runtime.
9. Health checks, rollout status and release evidence determine success.

A green GitHub workflow is evidence of that workflow's checks. It is not a substitute for application monitoring, a business smoke test or an operational readiness review.

## 2. Infrastructure stream: Terraform to Azure

The repository includes environment roots at infra/environments/dev and infra/environments/prod. The starter root provisions an Azure Resource Group and Azure Container Registry (ACR) with the registry admin account disabled. It is a foundation example, not a complete landing zone. Network, private endpoints, policies, diagnostic settings, workload identities, App Service, Functions, Container Apps and AKS should be added as reviewed modules/stacks according to requirements.

One-time prerequisites:

- Create remote state Storage Account and blob container using the bootstrap runbook.
- Create plan and apply identities with exact GitHub Environment federated credentials.
- Give identities state blob data access; give apply identity only the resource deployment scope it needs.
- Create GitHub Environments dev-plan, dev, prod-plan and prod.
- Configure state backend and target environment variables in GitHub.
- Confirm subscription policy, region allowlist, tags, quotas and naming constraints.

### Pull request validation

infra-pr-check.yml runs format and configuration validation without cloud credentials. This is safe for untrusted PR code because it does not expose Azure tokens. Add organisation-approved IaC security and policy checks before production adoption.

### Protected release

infra-release.yml is a manual release template. Select dev or prod. The plan job creates a saved plan using the low-privilege plan identity and stores it as a short-lived workflow artifact. The apply job downloads that exact plan and applies it after the configured GitHub Environment protection gate.

Terraform plans can contain sensitive values. Restrict workflow artifact access and retention; never commit tfplan, state, state backups, credentials or secret variable files.

## 3. Workload decision matrix

| Workload need | Azure target | What gets built | Deployment mechanism |
|---|---|---|---|
| HTTP API / microservice, event-driven container, autoscaling or scale-to-zero | Azure Container Apps | OCI container image | Push image to ACR, then update Container App revision |
| Managed web application / API, framework build output | Azure App Service Web App | Zip/package or framework artifact | azure/webapps-deploy, slots and controlled swap |
| Existing web app packaged as a container | App Service for Containers | OCI container image | Push to ACR, update Web App container configuration |
| Event-driven functions / timers / queues / HTTP triggers | Azure Functions | Language-specific deployment package | Azure/functions-action or zip deployment |
| Full Kubernetes API, CRDs, operators, service mesh, custom scheduling or platform control | Azure Kubernetes Service (AKS) | OCI image plus Kubernetes / Helm / Kustomize manifests | Push image to ACR, authenticate to AKS, deploy manifests |

Container Apps and AKS are not interchangeable. Choose Container Apps when a managed container platform meets the requirements. Choose AKS when Kubernetes-level control and operational capability are necessary. App Service containers remain an App Service operating model, not a Kubernetes cluster.

## 4. Container Apps / ACR release

The container pipeline builds an image tagged with the Git commit SHA, pushes it to ACR and captures the repository digest. The deployment job updates the Container App using the digest, not a mutable latest tag.

Required foundation:

- ACR exists and the build identity has push permission.
- Container App and Container Apps environment exist.
- Container App has a managed identity with pull permission to ACR.
- GitHub Environment container-build and the deployment Environment have the correct federated credentials.
- Runner can reach any private ACR or Container Apps endpoints.

container-image-release.yml is a direct release template; reusable-containerapp.yml is the callable workflow.

## 5. Web App release

reusable-webapp.yml demonstrates a build-once package flow:

1. Install dependencies, test and build.
2. Package the build output.
3. Deploy to the App Service staging slot.
4. Run the configured health URL check.
5. Wait for production GitHub Environment approval.
6. Swap the validated staging slot into production.

The current generic example expects dist/ output. Adapt packaging for Next.js standalone, server-rendered Node, .NET, Java, Python or the actual runtime. Ensure app settings, slot-sticky values, connection strings and health routes are correct before enabling the production swap.

For a container-based Web App, use the custom-container workflow below. Do not reuse the Container Apps deployment step: the App Service configuration API and runtime identity are different. Grant the Web App's managed identity ACR pull access; avoid ACR admin credentials.


### Custom-container Web App variant

For a Web App that runs a container image rather than a zip/package, use the separate custom-container pipeline:

- `.github/workflows/reusable-webapp-container.yml` — callable build/push/deploy workflow.
- `.github/workflows/webapp-container-release.yml` — manual sample release entry point.
- `examples/container-app/` — sample Dockerfile and HTTP application.

The flow builds the image, pushes it to ACR using the GitHub build identity, records the immutable image digest, and configures the existing Linux App Service Web App to use that digest. The Web App's own managed identity must have ACR pull permission. The GitHub deployment identity configures and restarts the Web App; these are three separate permissions and should not be collapsed into one identity.

The sample expects `WEBSITES_PORT` to match the port the container listens on (8080), plus a reachable `HEALTH_URL`. For private ACR / private App Service networking, the runner and Web App need the approved network/DNS path. Do not use ACR admin credentials or store registry passwords in GitHub. See [Configure a custom container for App Service](https://learn.microsoft.com/en-us/azure/app-service/configure-custom-container).

## 6. Function App release

reusable-function.yml packages a source directory with host.json at its root, then deploys the package. The build/package step must match the chosen language and programming model. .NET isolated, Python, Java and Node.js have different build outputs and runtime requirements.

Before release, provision and verify:

- Function App plan / hosting model and supported runtime
- Storage account and required host storage connection
- Managed identity and access to dependent services
- App settings, networking, private DNS and Key Vault references
- Trigger sync / host startup and a test invocation

The repo sample is a package-deployment pattern. Container-based Functions have additional hosting and image requirements; do not reuse a generic zip workflow for a container Function App.

## 7. AKS release

reusable-aks.yml is the Kubernetes path:

1. Build and push the app image to ACR with an immutable commit tag.
2. Capture the image digest.
3. Authenticate to Azure with a deployment-specific OIDC identity.
4. Get the AKS user kubeconfig and convert it with kubelogin -l azurecli.
5. Apply the namespace and Kubernetes Deployment / Service manifests, substituting the captured digest.
6. Wait for kubectl rollout status and report the deployed image.

The AKS cluster must already exist. The GitHub identity needs Cluster User access and namespace-scoped Kubernetes write access (Azure RBAC for Kubernetes or an approved Kubernetes RoleBinding). The AKS kubelet identity needs ACR pull access. A private AKS API server requires a self-hosted runner with VNet/DNS/network access; a standard GitHub-hosted runner cannot reach a private endpoint.

The sample Service is ClusterIP only. Publish traffic through an approved ingress controller / Application Gateway for Containers / API gateway design. Do not expose an unreviewed sample service directly to the internet.

## 8. Separate platform provisioning from app deployment

Recommended release order for a new environment:

1. Bootstrap Terraform state storage and OIDC identities (administrator-controlled, one-time).
2. Run infrastructure plan, review and protected apply.
3. Create or configure workload-specific identities and RBAC.
4. Build and publish the first image/package.
5. Deploy to dev and validate.
6. Promote the same immutable artifact/image digest to staging / production after approval.
7. Verify health, logs, alerts, rollback path and cost controls.

Do not let every application pipeline create its own subscription-wide infrastructure. Platform foundations and application releases should have different owners, identities and approval gates.

## 9. Rollback patterns

- Terraform: revert the IaC change, generate a new reviewed plan, and apply. Avoid blind state edits or running an old plan.
- Container Apps: deploy the previous known-good revision / image digest; verify traffic weights and active revision.
- Web App: swap back to the previous healthy slot if the slot remains valid.
- Functions: redeploy the prior immutable package artifact; verify trigger availability and host health.
- AKS: use kubectl rollout undo deployment/<name> -n <namespace> or deploy the previous recorded image digest. Review schema changes and persistent data compatibility first.

A rollback cannot reverse irreversible data migrations or external side effects. Version database changes using expand/contract patterns and maintain backups.

## 10. Implementation map

| Path | Responsibility |
|---|---|
| docs/deployment/vscode-to-github.md | Developer workstation and Git workflow |
| docs/deployment/github-to-azure-oidc.md | Federated identity, RBAC, backend bootstrap and GitHub variables |
| docs/deployment/azure-delivery-paths.md | Service selection and end-to-end operating sequence |
| docs/deployment/aks-runbook.md | AKS platform prerequisites, identity, network and deployment |
| infra/environments/dev/ and prod/ | Terraform root for RG + ACR foundation |
| .github/workflows/infra-pr-check.yml | Credential-free IaC PR validation |
| .github/workflows/infra-release.yml | Protected Terraform plan/apply |
| .github/workflows/reusable-containerapp.yml | Container Apps image release |
| .github/workflows/reusable-webapp.yml | Web App staged release / slot swap |
| .github/workflows/reusable-function.yml | Function package release |
| .github/workflows/reusable-aks.yml | AKS image + manifest release |
| examples/github-actions/callers/aks.yml.example | Application repository caller example |
| kubernetes/base/ | Minimal Kubernetes sample deployment |

## Official documentation

- [VS Code: Work with GitHub](https://code.visualstudio.com/docs/sourcecontrol/github)
- [GitHub Actions: connect to Azure with OIDC](https://learn.microsoft.com/en-us/azure/developer/github/connect-from-azure-openid-connect)
- [Azure App Service: deploy with GitHub Actions](https://learn.microsoft.com/en-us/azure/app-service/deploy-github-actions)
- [Azure Functions: deploy with GitHub Actions](https://learn.microsoft.com/en-us/azure/azure-functions/functions-how-to-github-actions)
- [Azure Container Apps: GitHub Actions](https://learn.microsoft.com/en-us/azure/container-apps/github-actions)
- [AKS: build, test and deploy with GitHub Actions](https://learn.microsoft.com/en-us/azure/aks/kubernetes-action)
