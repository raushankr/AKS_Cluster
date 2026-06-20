variable "aks_clusters" {
  type = map(object({
    resource_group_name = string
    location            = string
    dns_prefix          = string
    kubernetes_version  = optional(string)
    sku_tier            = optional(string, "Free")
    tags                = optional(map(string), {})

    default_node_pool = object({
      name                 = optional(string, "default")
      node_count           = optional(number, 1)
      vm_size              = optional(string, "Standard_D2s_v3")
      os_disk_size_gb      = optional(number, 128)
      type                 = optional(string, "VirtualMachineScaleSets")
      enable_auto_scaling  = optional(bool, false)
      min_count            = optional(number)
      max_count            = optional(number)
      orchestrator_version = optional(string)
      max_pods             = optional(number, 110)
      vnet_subnet_id       = optional(string)
    })

    additional_node_pools = optional(map(object({
      vm_size             = string
      node_count          = optional(number, 1)
      enable_auto_scaling = optional(bool, false)
      min_count           = optional(number)
      max_count           = optional(number)
      os_disk_size_gb     = optional(number, 128)
      os_type             = optional(string, "Linux")
      max_pods            = optional(number, 110)
      vnet_subnet_id      = optional(string)
      node_labels         = optional(map(string), {})
      node_tags           = optional(map(string), {})
    })), {})

    network_profile = optional(object({
      network_plugin = optional(string, "kubenet")
      network_policy = optional(string)
      dns_service_ip = optional(string)
      service_cidrs  = optional(list(string))
      outbound_type  = optional(string, "loadBalancer")
    }))
  }))
  description = "Map of AKS clusters to create."
}
