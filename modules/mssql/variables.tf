variable "mssql_servers" {
  type = map(object({
    resource_group_name          = string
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
  description = "Map of MS SQL Servers to create."
}
