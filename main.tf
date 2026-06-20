module "resource_group" {
  source          = "./modules/resource_group"
  resource_groups = var.resource_groups
}

module "storage" {
  source = "./modules/storage"

  storage_accounts = {
    for k, v in var.storage_accounts : k => merge(v, {
      resource_group_name = module.resource_group.names[v.resource_group_key]
    })
  }
}

module "acr" {
  source = "./modules/acr"

  registries = {
    for k, v in var.registries : k => merge(v, {
      resource_group_name = module.resource_group.names[v.resource_group_key]
    })
  }
}

module "aks" {
  source = "./modules/aks"

  aks_clusters = {
    for k, v in var.aks_clusters : k => merge(v, {
      resource_group_name = module.resource_group.names[v.resource_group_key]
    })
  }
}

module "mssql" {
  source = "./modules/mssql"

  mssql_servers = {
    for k, v in var.mssql_servers : k => merge(v, {
      resource_group_name = module.resource_group.names[v.resource_group_key]
    })
  }
}

locals {
  aks_acr_map = {
    for idx, assoc in var.aks_acr_associations : "${assoc.aks_key}_${assoc.acr_key}" => assoc
  }
}

resource "azurerm_role_assignment" "aks_acr" {
  for_each = local.aks_acr_map

  principal_id                     = module.aks.kubelet_identities[each.value.aks_key]
  role_definition_name             = "AcrPull"
  scope                            = module.acr.ids[each.value.acr_key]
  skip_service_principal_aad_check = true
}
