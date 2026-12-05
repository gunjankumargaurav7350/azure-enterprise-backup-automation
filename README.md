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

---

## Architecture Documentation (HLD, LLD & Pipeline Design)

> Full specifications: [**High-Level Design (HLD)**](./docs/HLD.md) · [**Low-Level Design (LLD)**](./docs/LLD.md)

<p align="center">
  <img src="./docs/architecture-pipeline-flow.svg" alt="Azure Enterprise Backup & Recovery Automation Architecture &amp; Pipeline Flow" width="100%" />
</p>

### High-Level Design (HLD)
Automate enterprise-grade Azure Backup vaults, multi-tier retention policies (Daily/Weekly/Monthly/Yearly), immutability, cross-region restore, and compliance auditing for VMs, Azure Files, and Disks.

```mermaid
flowchart LR
    TF["Terraform Backup Stack"] --> RSV["Recovery Services Vault (GRS + Cross-Region Restore + Immutability)"]
    TF --> DPV["Data Protection Backup Vault (VaultStore + GRS + Soft Delete)"]
    RSV --> VMP["VM Policy V2 (02:00 UTC: 30d/12w/12m/5y)"]
    RSV --> FSP["Azure Files Policy (03:00 UTC: 30d)"]
    AUD["Nightly Audit Cron 07:00 UTC"] --> PS["Test-BackupComplianceAndRestore.ps1"]
    PS --> ALT["Verify Soft-Delete & Flag Failed Jobs"]
```

### CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR / Cron 07:00 UTC"] --> S1["bash -n scripts/backup-health-check.sh"]
    S1 --> S2["terraform fmt -check && init -backend=false && validate"]
    S2 --> S3["Test-BackupComplianceAndRestore.ps1 -DryRun"]
```

### Low-Level Design (LLD)
| Component / File | Technical Responsibility |
| :--- | :--- |
| `terraform/main.tf` | Deploys `azurerm_resource_group`, `azurerm_recovery_services_vault` (`GeoRedundant`, CRR, `immutability = "Unlocked"`, private access), `azurerm_backup_policy_vm` (V2 policy with 30d/12w/12m/5y retention), `azurerm_backup_policy_file_share`, and `azurerm_data_protection_backup_vault`. |
| `scripts/Test-BackupComplianceAndRestore.ps1` | Queries Recovery Services Vault properties and failed backup jobs via Azure CLI; supports `-DryRun` for CI validation. |
| `scripts/backup-health-check.sh` | Validates Backup Terraform formatting and configuration. |
| `.github/workflows/backup-ci.yml` | Runs on push, PR, and daily `0 7 * * *` cron schedule. |

```mermaid
sequenceDiagram
    autonumber
    participant TF as Terraform Stack
    participant RSV as Recovery Services Vault
    participant DPV as Data Protection Vault
    participant PS as Test-BackupComplianceAndRestore.ps1
    TF->>RSV: Provision GRS + CRR + Immutability + SystemAssigned Identity
    TF->>RSV: Attach bkpol-vm-tier1 (V2) & bkpol-fileshare
    TF->>DPV: Provision VaultStore + GRS + SoftDelete=On
    Note over RSV,PS: Nightly 07:00 UTC Audit:
    PS->>RSV: az backup vault backup-properties show
    PS->>RSV: az backup job list --status Failed
    alt Failed Jobs > 0
        PS-->>PS: Emit Alert & Exit 2
    else All Jobs Healthy
        PS-->>PS: Exit 0 (Compliant)
    end
```
