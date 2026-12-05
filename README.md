# Azure Enterprise Backup & Recovery Automation

Production-grade **Azure Backup & Disaster Recovery Automation** built with Terraform, PowerShell, Bash, GitHub Actions, and Azure DevOps YAML.

## What Is Provisioned & Automated
- **Azure Recovery Services Vault (`azurerm_recovery_services_vault`):**
  - Geo-Redundant Storage (`GeoRedundant`) with `cross_region_restore_enabled = true`
  - Soft Delete enabled by default (Azure Secure-by-Default) + Immutability (`Unlocked`)
  - System-Assigned Managed Identity
- **VM Backup Policy (`azurerm_backup_policy_vm`):** Daily 02:00 UTC backups with Daily (30d), Weekly (12w), Monthly (12m), and Yearly (5y) retention + 2-day instant restore snapshots.
- **Azure Files Backup Policy (`azurerm_backup_policy_file_share`):** Daily automated file share snapshots (30-day retention).
- **Azure Data Protection Backup Vault (`azurerm_data_protection_backup_vault`):** Managed Disk / Blob backup vault with System-Assigned Identity.
- **Compliance & Restore Readiness Script (`Test-BackupComplianceAndRestore.ps1`):** Audits vaults for soft-delete, failed backup jobs, and unprotected VMs.
