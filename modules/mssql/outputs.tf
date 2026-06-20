output "servers" {
  description = "The created MS SQL Server objects."
  value       = azurerm_mssql_server.server
  sensitive   = true
}

output "databases" {
  description = "The created MS SQL Database objects."
  value       = azurerm_mssql_database.db
}

output "server_fqdns" {
  description = "Map of server keys to fully qualified domain names."
  value       = { for k, v in azurerm_mssql_server.server : k => v.fully_qualified_domain_name }
}
