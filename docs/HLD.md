# High-Level Design — Azure Enterprise Backup & DR

## Objectives
1. Protect Tier-1 VMs, Azure Files shares, and Managed Disks against accidental deletion, ransomware encryption, and regional outages.
2. Catch silent backup job failures via automated daily compliance audits rather than discovering missing restore points during an actual incident.

## Architecture Diagram
![Architecture & Pipeline Flow](./architecture-pipeline-flow.svg)

## Key Design Decisions
- **Geo-Redundancy & Cross-Region Restore (`GeoRedundant` + `cross_region_restore_enabled = true`):** Ensures backups remain restorable in the paired Azure region even if the primary region is unavailable.
- **Immutability (`Unlocked` Initially):** Vault immutability prevents malicious backup deletion. Starting in `Unlocked` mode allows controlled validation in lower environments before locking permanently for production compliance.
- **Separate Vault Types:** `azurerm_recovery_services_vault` handles VMs and Azure Files, while `azurerm_data_protection_backup_vault` (`VaultStore`) covers modern Managed Disk, Blob, and PostgreSQL workloads.
