variable "location" {
  type        = string
  description = "Primary Azure region."
  default     = "centralindia"
}

variable "environment" {
  type        = string
  description = "Environment tier."
  default     = "prod"
}

variable "resource_groups" {
  type = map(object({
    location = optional(string)
  }))
  description = "Map of Resource Groups."
  default = {
    "rg-enterprise-backup-prod" = {}
  }
}

variable "virtual_networks" {
  type = map(object({
    resource_group_key = string
    address_space      = list(string)
    subnets = map(object({
      address_prefixes = list(string)
    }))
  }))
  description = "Map of Virtual Networks hosting protected VMs."
  default = {
    "vnet-backup-workload-prod" = {
      resource_group_key = "rg-enterprise-backup-prod"
      address_space      = ["10.80.0.0/16"]
      subnets = {
        "snet-app" = { address_prefixes = ["10.80.1.0/24"] }
      }
    }
  }
}

variable "protected_vms" {
  type = map(object({
    resource_group_key = string
    vnet_key           = string
    subnet_name        = string
    size               = optional(string, "Standard_D2s_v5")
  }))
  description = "Map of Linux VMs protected by Recovery Services Vault."
  default = {
    "vm-app-backup-01" = {
      resource_group_key = "rg-enterprise-backup-prod"
      vnet_key           = "vnet-backup-workload-prod"
      subnet_name        = "snet-app"
    }
  }
}

variable "backup_vaults" {
  type = map(object({
    resource_group_key     = string
    dp_vault_name          = string
    daily_retention_days   = optional(number, 30)
    weekly_retention_weeks = optional(number, 12)
  }))
  description = "Map of Backup Vault pairs to provision."
  default = {
    "rsv-enterprise-prod" = {
      resource_group_key = "rg-enterprise-backup-prod"
      dp_vault_name      = "dpv-enterprise-prod"
    }
  }
}
