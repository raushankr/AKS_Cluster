variable "resource_groups" {
  type = map(object({
    location = string
    tags     = optional(map(string), {})
  }))
  description = "Resource groups to create."
}

variable "storage_accounts" {
  type = map(object({
    resource_group_key       = string
    location                 = string
    account_tier             = optional(string, "Standard")
    account_replication_type = optional(string, "LRS")
    account_kind             = optional(string, "StorageV2")
    is_hns_enabled           = optional(bool, false)
    tags                     = optional(map(string), {})

    network_rules = optional(object({
      default_action             = optional(string, "Deny")
      bypass                     = optional(list(string), ["Logging", "Metrics"])
      ip_rules                   = optional(list(string), [])
      virtual_network_subnet_ids = optional(list(string), [])
    }))

    containers = optional(map(object({
      container_access_type = optional(string, "private")
    })), {})
  }))
  description = "Storage Accounts to create."
}

variable "registries" {
  type = map(object({
    resource_group_key = string
    location           = string
    sku                = optional(string, "Standard")
    admin_enabled      = optional(bool, false)
    tags               = optional(map(string), {})

    georeplications = optional(list(object({
      location                  = string
      regional_endpoint_enabled = optional(bool, true)
      zone_redundancy_enabled   = optional(bool, false)
      tags                      = optional(map(string), {})
    })), [])
  }))
  description = "Azure Container Registries to create."
}

variable "aks_clusters" {
  type = map(object({
    resource_group_key = string
    location           = string
    dns_prefix         = string
    kubernetes_version = optional(string)
    sku_tier           = optional(string, "Free")
    tags               = optional(map(string), {})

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
  description = "AKS Clusters to create."
}

variable "mssql_servers" {
  type = map(object({
    resource_group_key           = string
    location                     = string
    administrator_login          = string
    administrator_login_password = string
    version                      = optional(string, "12.0")
    tags                         = optional(map(string), {})

    databases = optional(map(object({
      sku_name             = optional(string, "S0")
      max_size_gb          = optional(number, 10)
      license_type         = optional(string, "LicenseIncluded")
      zone_redundant       = optional(bool, false)
      read_scale           = optional(bool, false)
      storage_account_type = optional(string, "Local")
      tags                 = optional(map(string), {})
    })), {})

    firewall_rules = optional(map(object({
      start_ip_address = string
      end_ip_address   = string
    })), {})
  }))
  description = "MSSQL Servers and Databases to create."
}

variable "aks_acr_associations" {
  type = list(object({
    aks_key = string
    acr_key = string
  }))
  default     = []
  description = "List of associations between AKS cluster and ACR registry keys to perform role assignments."
}
