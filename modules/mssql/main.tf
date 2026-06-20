locals {
  databases = merge([
    for server_key, server_val in var.mssql_servers : {
      for db_key, db_val in server_val.databases : "${server_key}_${db_key}" => {
        server_key           = server_key
        db_name              = db_key
        sku_name             = db_val.sku_name
        max_size_gb          = db_val.max_size_gb
        license_type         = db_val.license_type
        zone_redundant       = db_val.zone_redundant
        read_scale           = db_val.read_scale
        storage_account_type = db_val.storage_account_type
        tags                 = db_val.tags
      }
    }
  ]...)

  firewall_rules = merge([
    for server_key, server_val in var.mssql_servers : {
      for rule_key, rule_val in server_val.firewall_rules : "${server_key}_${rule_key}" => {
        server_key       = server_key
        rule_name        = rule_key
        start_ip_address = rule_val.start_ip_address
        end_ip_address   = rule_val.end_ip_address
      }
    }
  ]...)
}

resource "azurerm_mssql_server" "server" {
  for_each = var.mssql_servers

  name                         = each.key
  resource_group_name          = each.value.resource_group_name
  location                     = each.value.location
  version                      = each.value.version
  administrator_login          = each.value.administrator_login
  administrator_login_password = each.value.administrator_login_password
  tags                         = each.value.tags
}

resource "azurerm_mssql_database" "db" {
  for_each = local.databases

  name                 = each.value.db_name
  server_id            = azurerm_mssql_server.server[each.value.server_key].id
  sku_name             = each.value.sku_name
  max_size_gb          = each.value.max_size_gb
  license_type         = each.value.license_type
  zone_redundant       = each.value.zone_redundant
  read_scale           = each.value.read_scale
  storage_account_type = each.value.storage_account_type
  tags                 = each.value.tags
}

resource "azurerm_mssql_firewall_rule" "fw" {
  for_each = local.firewall_rules

  name             = each.value.rule_name
  server_id        = azurerm_mssql_server.server[each.value.server_key].id
  start_ip_address = each.value.start_ip_address
  end_ip_address   = each.value.end_ip_address
}
