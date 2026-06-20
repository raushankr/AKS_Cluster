resource "azurerm_container_registry" "acr" {
  for_each = var.registries

  name                = each.key
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  sku                 = each.value.sku
  admin_enabled       = each.value.admin_enabled
  tags                = each.value.tags

  dynamic "georeplications" {
    # Georeplications are only supported for the Premium SKU in Azure
    for_each = each.value.sku == "Premium" ? each.value.georeplications : []
    content {
      location                  = georeplications.value.location
      regional_endpoint_enabled = georeplications.value.regional_endpoint_enabled
      zone_redundancy_enabled   = georeplications.value.zone_redundancy_enabled
      tags                      = georeplications.value.tags
    }
  }
}
