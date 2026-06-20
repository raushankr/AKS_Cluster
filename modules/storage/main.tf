locals {
  # Flatten containers from storage accounts map to create them via a single resource with for_each
  storage_containers = merge([
    for sa_key, sa_val in var.storage_accounts : {
      for c_key, c_val in sa_val.containers : "${sa_key}_${c_key}" => {
        storage_account_key   = sa_key
        container_name        = c_key
        container_access_type = c_val.container_access_type
      }
    }
  ]...)
}

resource "azurerm_storage_account" "sa" {
  for_each = var.storage_accounts

  name                     = each.key
  resource_group_name      = each.value.resource_group_name
  location                 = each.value.location
  account_tier             = each.value.account_tier
  account_replication_type = each.value.account_replication_type
  account_kind             = each.value.account_kind
  is_hns_enabled           = each.value.is_hns_enabled
  tags                     = each.value.tags

  dynamic "network_rules" {
    for_each = each.value.network_rules != null ? [each.value.network_rules] : []
    content {
      default_action             = network_rules.value.default_action
      bypass                     = network_rules.value.bypass
      ip_rules                   = network_rules.value.ip_rules
      virtual_network_subnet_ids = network_rules.value.virtual_network_subnet_ids
    }
  }
}

resource "azurerm_storage_container" "container" {
  for_each              = local.storage_containers
  name                  = each.value.container_name
  storage_account_name  = azurerm_storage_account.sa[each.value.storage_account_key].name
  container_access_type = each.value.container_access_type
}
