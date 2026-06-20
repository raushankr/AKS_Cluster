locals {
  additional_node_pools = merge([
    for aks_key, aks_val in var.aks_clusters : {
      for pool_key, pool_val in aks_val.additional_node_pools : "${aks_key}_${pool_key}" => {
        aks_key             = aks_key
        pool_name           = pool_key
        vm_size             = pool_val.vm_size
        node_count          = pool_val.node_count
        enable_auto_scaling = pool_val.enable_auto_scaling
        min_count           = pool_val.min_count
        max_count           = pool_val.max_count
        os_disk_size_gb     = pool_val.os_disk_size_gb
        os_type             = pool_val.os_type
        max_pods            = pool_val.max_pods
        vnet_subnet_id      = pool_val.vnet_subnet_id
        node_labels         = pool_val.node_labels
        node_tags           = pool_val.node_tags
      }
    }
  ]...)
}

resource "azurerm_kubernetes_cluster" "aks" {
  for_each = var.aks_clusters

  name                = each.key
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  dns_prefix          = each.value.dns_prefix
  kubernetes_version  = each.value.kubernetes_version
  sku_tier            = each.value.sku_tier
  tags                = each.value.tags

  default_node_pool {
    name                 = each.value.default_node_pool.name
    node_count           = each.value.default_node_pool.node_count
    vm_size              = each.value.default_node_pool.vm_size
    os_disk_size_gb      = each.value.default_node_pool.os_disk_size_gb
    type                 = each.value.default_node_pool.type
    enable_auto_scaling  = each.value.default_node_pool.enable_auto_scaling
    min_count            = each.value.default_node_pool.min_count
    max_count            = each.value.default_node_pool.max_count
    orchestrator_version = each.value.default_node_pool.orchestrator_version
    max_pods             = each.value.default_node_pool.max_pods
    vnet_subnet_id       = each.value.default_node_pool.vnet_subnet_id
  }

  identity {
    type = "SystemAssigned"
  }

  dynamic "network_profile" {
    for_each = each.value.network_profile != null ? [each.value.network_profile] : []
    content {
      network_plugin = network_profile.value.network_plugin
      network_policy = network_profile.value.network_policy
      dns_service_ip = network_profile.value.dns_service_ip
      service_cidr   = network_profile.value.service_cidrs != null ? network_profile.value.service_cidrs[0] : null
      outbound_type  = network_profile.value.outbound_type
    }
  }
}

resource "azurerm_kubernetes_cluster_node_pool" "pool" {
  for_each = local.additional_node_pools

  kubernetes_cluster_id = azurerm_kubernetes_cluster.aks[each.value.aks_key].id
  name                  = each.value.pool_name
  vm_size               = each.value.vm_size
  node_count            = each.value.node_count
  enable_auto_scaling   = each.value.enable_auto_scaling
  min_count             = each.value.min_count
  max_count             = each.value.max_count
  os_disk_size_gb       = each.value.os_disk_size_gb
  os_type               = each.value.os_type
  max_pods              = each.value.max_pods
  vnet_subnet_id        = each.value.vnet_subnet_id
  node_labels           = each.value.node_labels
  tags                  = each.value.node_tags
}
