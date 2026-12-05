# High-Level Design (HLD) — Azure Enterprise Backup & Recovery Automation

## 1. Objective & Scope
Automate enterprise-grade Azure Backup vaults, multi-tier retention policies (Daily/Weekly/Monthly/Yearly), immutability, cross-region restore, and compliance auditing for VMs, Azure Files, and Disks.

## 2. Architecture & Flow Diagram
<p align="center">
  <img src="./architecture-pipeline-flow.svg" alt="Azure Enterprise Backup & Recovery Automation HLD &amp; Pipeline Flow" width="100%" />
</p>

```mermaid
flowchart LR
    TF["Terraform Backup Stack"] --> RSV["Recovery Services Vault (GRS + Cross-Region Restore + Immutability)"]
    TF --> DPV["Data Protection Backup Vault (VaultStore + GRS + Soft Delete)"]
    RSV --> VMP["VM Policy V2 (02:00 UTC: 30d/12w/12m/5y)"]
    RSV --> FSP["Azure Files Policy (03:00 UTC: 30d)"]
    AUD["Nightly Audit Cron 07:00 UTC"] --> PS["Test-BackupComplianceAndRestore.ps1"]
    PS --> ALT["Verify Soft-Delete & Flag Failed Jobs"]
```

## 3. Actors & System Components
- **Cloud / SRE Engineer**
- **Azure Recovery Services Vault**
- **Azure Data Protection Backup Vault**
- **Scheduled Backup Audit Job**

## 4. Security, Identity & Trust Boundaries
- Both vaults enforce `GeoRedundant` storage, `public_network_access_enabled = false`, `SystemAssigned` Managed Identity, and Azure Secure-by-Default soft delete.
- Recovery Services Vault enables `cross_region_restore_enabled = true` and `immutability = "Unlocked"` (ready to lock for ransomware protection).
- Compliance script (`Test-BackupComplianceAndRestore.ps1`) runs read-only audits (`az backup job list --status Failed`) and exits `2` on failed backups.

## 5. CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR / Cron 07:00 UTC"] --> S1["bash -n scripts/backup-health-check.sh"]
    S1 --> S2["terraform fmt -check && init -backend=false && validate"]
    S2 --> S3["Test-BackupComplianceAndRestore.ps1 -DryRun"]
```

## 6. Non-Functional Requirements & Reliability
- **Idempotency:** All Terraform modules and dry-run/validation scripts can be re-executed safely without side effects.
- **Auditability:** Every CI/CD execution logs exit codes, diff summaries, and policy checks in GitHub Actions (`.github/workflows/backup-ci.yml`) and Azure DevOps (`azure-pipelines.yml`).
- **Portability:** Validated across Linux CI runners (`ubuntu-latest`) and Windows workstations (`PowerShell` + `Git Bash`).
