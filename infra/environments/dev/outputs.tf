output "resource_group_id" {
  description = "Resource ID of the platform resource group."
  value       = azurerm_resource_group.platform.id
}

output "resource_group_name" {
  description = "Name of the platform resource group."
  value       = azurerm_resource_group.platform.name
}

output "acr_id" {
  description = "Resource ID of the Azure Container Registry."
  value       = azurerm_container_registry.images.id
}

output "acr_name" {
  description = "Azure Container Registry resource name."
  value       = azurerm_container_registry.images.name
}

output "acr_login_server" {
  description = "Registry login server."
  value       = azurerm_container_registry.images.login_server
}
