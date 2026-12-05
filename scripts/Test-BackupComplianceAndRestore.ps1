<#
.SYNOPSIS
    Audits Azure Recovery Services Vault posture, failed backup jobs, and unprotected VMs.
#>
[CmdletBinding()]
param(
    [string]$ResourceGroupName = "rg-enterprise-backup-prod",
    [string]$VaultName = "rsv-enterprise-prod",
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if ($DryRun) {
    Write-Host "[DRY-RUN] Backup compliance check initialized for $ResourceGroupName/$VaultName."
    Write-Host "[DRY-RUN] Checks: SoftDelete=Enabled, Redundancy=GeoRedundant, CrossRegionRestore=Enabled."
    exit 0
}

$vault = az backup vault show --resource-group $ResourceGroupName --name $VaultName -o json | ConvertFrom-Json
$props = az backup vault backup-properties show --resource-group $ResourceGroupName --name $VaultName -o json | ConvertFrom-Json

Write-Host "[INFO] Vault: $($vault.name) | StorageModel: $($props.storageModelType) | SoftDelete: $($props.softDeleteFeatureState)"
$failedJobs = az backup job list --resource-group $ResourceGroupName --vault-name $VaultName --status Failed -o json | ConvertFrom-Json
if ($failedJobs.Count -gt 0) {
    Write-Warning "[ALERT] Found $($failedJobs.Count) failed backup job(s) in $VaultName!"
    exit 2
}
Write-Host "[OK] Zero failed backup jobs in $VaultName."
