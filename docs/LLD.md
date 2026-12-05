# Low-Level Design (LLD) — Azure Enterprise Backup & Recovery Automation

## 1. Component & File Inventory
| File / Module | Responsibility & Implementation Details |
| :--- | :--- |
| `terraform/main.tf` | Deploys `azurerm_resource_group`, `azurerm_recovery_services_vault` (`GeoRedundant`, CRR, `immutability = "Unlocked"`, private access), `azurerm_backup_policy_vm` (V2 policy with 30d/12w/12m/5y retention), `azurerm_backup_policy_file_share`, and `azurerm_data_protection_backup_vault`. |
| `scripts/Test-BackupComplianceAndRestore.ps1` | Queries Recovery Services Vault properties and failed backup jobs via Azure CLI; supports `-DryRun` for CI validation. |
| `scripts/backup-health-check.sh` | Validates Backup Terraform formatting and configuration. |
| `.github/workflows/backup-ci.yml` | Runs on push, PR, and daily `0 7 * * *` cron schedule. |

## 2. Detailed Execution Sequence (LLD)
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

## 3. Pipeline Stage Specification
| Stage | Tooling / Script | Failure / Gate Behavior |
| :--- | :--- | :--- |
| Stage 1 | Checkout & Setup TF 1.14.7 | Fails build immediately on non-zero exit code |
| Stage 2 | Bash Backup Health Check | Fails build immediately on non-zero exit code |
| Stage 3 | TF fmt -check & init | Fails build immediately on non-zero exit code |
| Stage 4 | TF validate | Fails build immediately on non-zero exit code |
| Stage 5 | Backup Compliance Dry-Run | Fails build immediately on non-zero exit code |

## 4. Error Handling & Exit Codes
- `0` — Validation / policy check / execution succeeded cleanly.
- `1` — Configuration syntax error, missing required inputs, or policy threshold breach.
- `2` — Drift or operational alert condition detected (where applicable, e.g., `terraform plan -detailed-exitcode` or failed job audit).

## 5. Dual CI/CD Implementation Files
- **GitHub Actions:** `.github/workflows/backup-ci.yml`
- **Azure DevOps Pipelines:** `azure-pipelines.yml`
