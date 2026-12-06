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
    ├── modules/              # Child modules (called via for_each + map)
    │   ├── backup_vaults/
    │   ├── linux_vm/
    │   ├── network/
    │   └── resource_group/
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

## Step-by-Step Execution Guide

### Prerequisites
- **Terraform** `>= 1.6.0`
- **Azure CLI** (`az`) logged into your subscription
- **PowerShell** `7+` / `5.1` (or **Bash** `4+`)

### Execution Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/gunjankumargaurav7350/azure-enterprise-backup-automation.git
   cd azure-enterprise-backup-automation
   ```

2. **Authenticate with Azure CLI**
   ```bash
   az login
   az account set --subscription "<SUBSCRIPTION_ID>"
   ```

3. **Format, initialize, and validate Parent + Child backup modules**
   ```bash
   terraform -chdir=terraform fmt -check -recursive
   terraform -chdir=terraform init -backend=false
   terraform -chdir=terraform validate
   ```

4. **Test nightly backup compliance script in Dry-Run mode**
   ```powershell
   ./scripts/Test-BackupComplianceAndRestore.ps1 -ResourceGroupName "rg-enterprise-backup-prod" -VaultName "rsv-enterprise-prod" -DryRun
   ```
   *(Linux/macOS script check: `bash -n scripts/backup-health-check.sh`)*

5. **Deploy Backup Vaults, Policies, and Protected VMs to Azure**
   ```bash
   terraform -chdir=terraform plan -out=backup.tfplan
   terraform -chdir=terraform apply backup.tfplan
   ```

6. **Run Live backup compliance & restore readiness audit**
   ```powershell
   ./scripts/Test-BackupComplianceAndRestore.ps1 -ResourceGroupName "rg-enterprise-backup-prod" -VaultName "rsv-enterprise-prod"
   ```

7. **CI/CD Scheduling & Teardown**
   - Nightly scheduled audit runs at `07:00 UTC` via [.github/workflows/backup-ci.yml](./.github/workflows/backup-ci.yml) and [azure-pipelines.yml](./azure-pipelines.yml).
   - Destroy test resources when done: `terraform -chdir=terraform destroy`.

### Module Layout

`terraform/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/modules/` (`backup_vaults`, `linux_vm`, `network`, `resource_group`). Compute workloads under `modules/linux_vm` default to `Canonical / 0001-com-ubuntu-server-jammy / 22_04-lts-gen2 / latest` on `Standard_D2s_v5` for consistent multi-region image availability.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
