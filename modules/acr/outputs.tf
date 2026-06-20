output "registries" {
  description = "The created Azure Container Registries."
  value       = azurerm_container_registry.acr
}

output "ids" {
  description = "Map of container registry IDs."
  value       = { for k, v in azurerm_container_registry.acr : k => v.id }
}

output "login_servers" {
  description = "Map of container registry login servers."
  value       = { for k, v in azurerm_container_registry.acr : k => v.login_server }
}
