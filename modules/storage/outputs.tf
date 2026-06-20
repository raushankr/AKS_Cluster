output "storage_accounts" {
  description = "The created storage account objects."
  value       = azurerm_storage_account.sa
}

output "storage_containers" {
  description = "The created storage container objects."
  value       = azurerm_storage_container.container
}

output "primary_endpoints" {
  description = "Map of primary endpoints for storage accounts."
  value       = { for k, v in azurerm_storage_account.sa : k => v.primary_blob_endpoint }
}
