output "backup_vault_ids" {
  description = "Map of Recovery Services and Data Protection Vault IDs."
  value = {
    for k, m in module.backup_vaults : k => {
      recovery_services_vault_id = m.recovery_services_vault_id
      data_protection_vault_id   = m.data_protection_vault_id
    }
  }
}

output "protected_vm_ids" {
  description = "Map of protected Linux VM IDs."
  value       = { for k, m in module.linux_vms : k => m.vm_id }
}
