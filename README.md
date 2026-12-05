# Azure Enterprise Backup & Recovery Automation

Terraform + PowerShell automation for provisioning hardened **Azure Recovery Services Vaults**, **Azure Data Protection Backup Vaults**, multi-tier retention policies (VMs & Azure Files), and nightly backup health auditing.

## Repository Layout

```text
.
├── .github/workflows/backup-ci.yml
├── azure-pipelines.yml
├── docs/
│   ├── HLD.md
│   ├── LLD.md
│   └── architecture-pipeline-flow.svg
├── scripts/
│   ├── Test-BackupComplianceAndRestore.ps1
│   └── backup-health-check.sh
└── terraform/
    ├── main.tf
    ├── outputs.tf
    ├── variables.tf
    └── versions.tf
```

## Architecture & Pipeline Flow

![Architecture & Pipeline Flow](./docs/architecture-pipeline-flow.svg)

```mermaid
flowchart LR
    TF["Terraform Backup Stack"] --> RSV["Recovery Services Vault (GRS + CRR + Immutability)"]
    TF --> DPV["Data Protection Backup Vault (VaultStore + GRS)"]
    RSV --> VMP["VM Policy V2 (02:00 UTC: 30d/12w/12m/5y)"]
    RSV --> FSP["File Share Policy (03:00 UTC: 30d)"]
    CRON["Nightly Audit 07:00 UTC"] --> PS["Test-BackupComplianceAndRestore.ps1"]
    PS --> ALT["Alert on Failed Jobs (Exit 2)"]
```

## Running Locally

```powershell
terraform -chdir=terraform fmt -check
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate
./scripts/Test-BackupComplianceAndRestore.ps1 -DryRun
```

> **Provider Note (`azurerm ~> 4.0`):** `soft_delete_enabled` was removed from `azurerm_recovery_services_vault` in this stack because Azure enforces Soft Delete by default under its Secure-by-Default policy, avoiding provider v5 deprecation warnings.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
