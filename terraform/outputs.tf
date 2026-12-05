output "recovery_services_vault_id" {
  description = "Resource ID of the Azure Recovery Services Vault."
  value       = azurerm_recovery_services_vault.rsv.id
}

output "vm_backup_policy_id" {
  description = "Resource ID of the Tier-1 VM Backup Policy."
  value       = azurerm_backup_policy_vm.tier1.id
}

output "data_protection_vault_id" {
  description = "Resource ID of the Azure Data Protection Backup Vault."
  value       = azurerm_data_protection_backup_vault.dpv.id
}
