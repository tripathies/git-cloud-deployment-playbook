# Azure dev foundation: Terraform root

This starter root provisions a resource group and an Azure Container Registry. It deliberately does not create a full landing zone or a running workload.

## Required GitHub Environment variables

Create dev-plan and dev Environments. Set the values documented in docs/deployment/github-to-azure-oidc.md, including plan/apply client IDs, tenant/subscription IDs, location, resource group name, globally unique ACR name and Terraform state backend values.

The release workflow generates its backend configuration and Terraform variables from these Environment variables at runtime. No state key, access key, secret tfvars or backend config is committed.

## Local validation

    terraform fmt -check
    terraform init -backend=false
    terraform validate

For a real local plan, sign in with an approved developer identity, prepare a non-secret backend configuration and tfvars file outside source control, and follow the organisation's sandbox policy.

## Resources

- Azure Resource Group
- Azure Container Registry with admin user disabled

ACR public network access is enabled only for this learning baseline so hosted-runner examples can reach it. For production, use private networking and an approved VNet-connected runner, private DNS and an organisation-specific ACR permission mode.

ACR Basic SKU is a low-cost lab default, not a production recommendation. Choose SKU, replication, retention, scanning, network and data-protection configuration from service requirements and policy.

Do not use this example for a production landing zone without network, policy, diagnostic, identity, backup and security controls.
