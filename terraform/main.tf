locals {
  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "EnterpriseBackupDR"
  }
}

resource "azurerm_resource_group" "backup" {
  name     = "rg-enterprise-backup-${var.environment}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_recovery_services_vault" "rsv" {
  name                          = "rsv-enterprise-${var.environment}"
  location                      = azurerm_resource_group.backup.location
  resource_group_name           = azurerm_resource_group.backup.name
  sku                           = "Standard"
  storage_mode_type             = "GeoRedundant"
  cross_region_restore_enabled  = true
  public_network_access_enabled = false
  immutability                  = "Unlocked"

  identity {
    type = "SystemAssigned"
  }

  tags = local.tags
}

resource "azurerm_backup_policy_vm" "tier1" {
  name                = "bkpol-vm-tier1-${var.environment}"
  resource_group_name = azurerm_resource_group.backup.name
  recovery_vault_name = azurerm_recovery_services_vault.rsv.name

  policy_type                    = "V2"
  timezone                       = "UTC"
  instant_restore_retention_days = 2

  backup {
    frequency = "Daily"
    time      = "02:00"
  }

  retention_daily {
    count = var.daily_retention_days
  }

  retention_weekly {
    count    = var.weekly_retention_weeks
    weekdays = ["Sunday"]
  }

  retention_monthly {
    count    = 12
    weekdays = ["Sunday"]
    weeks    = ["First"]
  }

  retention_yearly {
    count    = 5
    weekdays = ["Sunday"]
    weeks    = ["First"]
    months   = ["January"]
  }
}

resource "azurerm_backup_policy_file_share" "files" {
  name                = "bkpol-fileshare-${var.environment}"
  resource_group_name = azurerm_resource_group.backup.name
  recovery_vault_name = azurerm_recovery_services_vault.rsv.name
  timezone            = "UTC"

  backup {
    frequency = "Daily"
    time      = "03:00"
  }

  retention_daily {
    count = var.daily_retention_days
  }
}

resource "azurerm_data_protection_backup_vault" "dpv" {
  name                = "dpv-enterprise-${var.environment}"
  resource_group_name = azurerm_resource_group.backup.name
  location            = azurerm_resource_group.backup.location
  datastore_type      = "VaultStore"
  redundancy          = "GeoRedundant"
  soft_delete         = "On"

  identity {
    type = "SystemAssigned"
  }

  tags = local.tags
}
