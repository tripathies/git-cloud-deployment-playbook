# Azure prod foundation: Terraform root

This production-shaped example provisions a resource group and ACR using the Premium SKU as a starting point. It is not a complete production landing zone.

Before production use, replace public ACR access with approved private networking, Private Link, private DNS, connected runners, policy, diagnostics, geo-replication / recovery, retention, image scanning and organisation-approved role assignments.

Create GitHub Environments prod-plan and prod. Protect prod with required approvers and main-only deployment rules. Plan and apply identities must be separate and must use matching GitHub federated credentials.

The workflow generates backend and variable configuration at runtime. Do not commit Terraform state, plan files, storage keys or secret tfvars.
