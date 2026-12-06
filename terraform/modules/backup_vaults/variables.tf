variable "vault_name" {
  type        = string
  description = "Recovery Services Vault name."
}

variable "dp_vault_name" {
  type        = string
  description = "Data Protection Backup Vault name."
}

variable "resource_group_name" {
  type        = string
  description = "Resource Group hosting backup vaults."
}

variable "location" {
  type        = string
  description = "Azure region."
}

variable "daily_retention_days" {
  type        = number
  description = "Daily backup retention count."
  default     = 30
}

variable "weekly_retention_weeks" {
  type        = number
  description = "Weekly backup retention count."
  default     = 12
}

variable "protected_vm_ids" {
  type        = map(string)
  description = "Map of VM names to resource IDs enrolled in Tier-1 VM backup."
  default     = {}
}

variable "tags" {
  type        = map(string)
  description = "Governance tags."
  default     = {}
}
