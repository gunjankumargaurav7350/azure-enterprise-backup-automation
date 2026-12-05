# Low-Level Design — Azure Enterprise Backup & DR

## Terraform Resources (`terraform/main.tf`)
| Resource | Key Configuration |
| :--- | :--- |
| `azurerm_recovery_services_vault.rsv` | `Standard` SKU, `GeoRedundant`, `cross_region_restore_enabled = true`, `public_network_access_enabled = false`, `immutability = "Unlocked"`, `SystemAssigned` identity |
| `azurerm_backup_policy_vm.tier1` | `V2` policy, `02:00 UTC`, 2-day instant restore, retention: `30d` daily / `12w` weekly / `12m` monthly / `5y` yearly |
| `azurerm_backup_policy_file_share.files` | `03:00 UTC` daily snapshot, `30d` retention |
| `azurerm_data_protection_backup_vault.dpv` | `VaultStore`, `GeoRedundant`, `soft_delete = "On"`, `SystemAssigned` identity |

## Compliance Audit Sequence
```mermaid
sequenceDiagram
    autonumber
    participant CRON as Nightly Schedule (07:00 UTC)
    participant PS as Test-BackupComplianceAndRestore.ps1
    participant RSV as Recovery Services Vault
    CRON->>PS: Invoke audit for RG & Vault
    PS->>RSV: az backup vault backup-properties show
    PS->>RSV: az backup job list --status Failed
    alt Failed Jobs > 0
        PS-->>CRON: Warn & Exit 2
    else Zero Failed Jobs
        PS-->>CRON: Exit 0 (Healthy)
    end
```
