resource_groups = {
  "rg-prod-eastus" = {
    location = "eastus"
    tags = {
      Environment = "Production"
      Department  = "Platform Engineering"
      ManagedBy   = "Terraform"
    }
  }
}

storage_accounts = {
  "staprodeastus1102" = {
    resource_group_key       = "rg-prod-eastus"
    location                 = "eastus"
    account_tier             = "Standard"
    account_replication_type = "GRS"
    tags = {
      Usage = "Application Data Logs"
    }

    network_rules = {
      default_action = "Deny"
      bypass         = ["Logging", "Metrics", "AzureServices"]
      ip_rules       = ["203.0.113.0/24"]
    }

    containers = {
      "app-logs" = {
        container_access_type = "private"
      }
      "db-backups" = {
        container_access_type = "private"
      }
    }
  }
}

registries = {
  "acrprodeastus1102" = {
    resource_group_key = "rg-prod-eastus"
    location           = "eastus"
    sku                = "Premium"
    admin_enabled      = true
    tags = {
      RegistryRole = "ContainerImages"
    }

    georeplications = [
      {
        location                  = "centralus"
        regional_endpoint_enabled = true
        zone_redundancy_enabled   = false
        tags = {
          Replica = "CentralUS"
        }
      }
    ]
  }
}

aks_clusters = {
  "aks-prod-cluster" = {
    resource_group_key = "rg-prod-eastus"
    location           = "eastus"
    dns_prefix         = "aksprod"
    kubernetes_version = "1.28.5"
    sku_tier           = "Standard"
    tags = {
      Tier = "Critical"
    }

    default_node_pool = {
      name                = "systempool"
      node_count          = 2
      vm_size             = "Standard_D2s_v3"
      os_disk_size_gb     = 128
      enable_auto_scaling = true
      min_count           = 2
      max_count           = 5
    }

    additional_node_pools = {
      "userpool" = {
        vm_size             = "Standard_D4s_v3"
        node_count          = 3
        enable_auto_scaling = true
        min_count           = 3
        max_count           = 10
        node_labels = {
          "workload" = "stateless"
        }
        node_tags = {
          "PoolType" = "UserWorkloads"
        }
      }
    }

    network_profile = {
      network_plugin = "azure"
      outbound_type  = "loadBalancer"
    }
  }
}

mssql_servers = {
  "sql-prod-server-1102" = {
    resource_group_key           = "rg-prod-eastus"
    location                     = "eastus"
    administrator_login          = "dbadmin"
    administrator_login_password = "SuperSecurePassword2026!"
    version                      = "12.0"
    tags = {
      DatabaseCluster = "Primary"
    }

    databases = {
      "customer-db" = {
        sku_name             = "S2"
        max_size_gb          = 50
        storage_account_type = "Zone"
        tags = {
          DataType = "Transactional"
        }
      }
      "reporting-db" = {
        sku_name             = "S0"
        max_size_gb          = 10
        storage_account_type = "Local"
        tags = {
          DataType = "Reporting"
        }
      }
    }

    firewall_rules = {
      "office-ip" = {
        start_ip_address = "198.51.100.5"
        end_ip_address   = "198.51.100.5"
      }
      "azure-internal" = {
        start_ip_address = "0.0.0.0"
        end_ip_address   = "0.0.0.0"
      }
    }
  }
}

aks_acr_associations = [
  {
    aks_key = "aks-prod-cluster"
    acr_key = "acrprodeastus1102"
  }
]
