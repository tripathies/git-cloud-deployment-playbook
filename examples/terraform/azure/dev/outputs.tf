output "resource_group_id" {
  description = "Resource ID of the provisioned example resource group."
  value       = azurerm_resource_group.example.id
}

output "resource_group_name" {
  description = "Name of the provisioned example resource group."
  value       = azurerm_resource_group.example.name
}
