output "resource_group_names" {
  description = "The created Resource Groups."
  value       = module.resource_group.names
}

output "storage_endpoints" {
  description = "Primary endpoints of the created Storage Accounts."
  value       = module.storage.primary_endpoints
}

output "acr_login_servers" {
  description = "Login servers of the created Container Registries."
  value       = module.acr.login_servers
}

output "aks_kubelet_identities" {
  description = "Kubelet identities of the created AKS clusters."
  value       = module.aks.kubelet_identities
}

output "mssql_server_fqdns" {
  description = "Fully qualified domain names of the created MS SQL Servers."
  value       = module.mssql.server_fqdns
}
