variable "storage_accounts" {
  type = map(object({
    resource_group_name      = string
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
  description = "Map of storage accounts configuration with nested maps and optional attributes."
}
