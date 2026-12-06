output "recovery_services_vault_id" {
  description = "Recovery Services Vault resource ID."
  value       = azurerm_recovery_services_vault.this.id
}

output "data_protection_vault_id" {
  description = "Data Protection Backup Vault resource ID."
  value       = azurerm_data_protection_backup_vault.dpv.id
}
