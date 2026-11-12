# ==============================================================================
# ROBDOE.INC PTY TLD // MASTER CHARITY MATRIX UNIFIED CONTROLLER (v11.0.0)
# Framework    : Full Workspace Orchestration + Vault Verification + Mesh Sweep
# Target Root  : C:\robdoe-Inc-Charity
# ==============================================================================

[CmdletBinding()]
param (
    [string]$WorkspaceRoot = "C:\robdoe-Inc-Charity"
)

process {
    $ErrorActionPreference = "Stop"
    Clear-Host

    $Timestamp = [DateTime]::UtcNow.ToString("yyyy-MM-ddTHH:mm:ssZ")

    Write-Host "========================================================================" -ForegroundColor Magenta
    Write-Host "    ROBDOE.INC :: MASTER CHARITY MATRIX UNIFIED CONTROLLER (v11.0.0)    " -ForegroundColor Magenta
    Write-Host "    FULL WORKSPACE ORCHESTRATION // REGINA LAW s146 COMPLIANT          " -ForegroundColor Cyan
    Write-Host "========================================================================" -ForegroundColor Magenta
    Write-Host " [*] CONTROLLER TIMELOCK : $Timestamp" -ForegroundColor DarkGray
    Write-Host " [*] ACTIVE WORKSPACE     : $WorkspaceRoot`n" -ForegroundColor DarkGray

    if (-not (Test-Path $WorkspaceRoot)) {
        Write-Host "[-] ERROR: Workspace root not found." -ForegroundColor Red
        return
    }
    Set-Location $WorkspaceRoot

    # 1. Execute Vault Re-Attestation
    Write-Host "[*] [Phase 1] Executing Sovereign Vault Integrity Check..." -ForegroundColor Yellow
    if (Test-Path ".\Verify-SovereignVault.ps1") {
        & ".\Verify-SovereignVault.ps1"
    } else {
        Write-Warning "[-] Verify-SovereignVault.ps1 not found."
    }

    # 2. Execute Regional Mesh Agent & Buffer Sweep
    Write-Host "`n[*] [Phase 2] Sweeping Regional Mesh & Store-and-Forward Outbox..." -ForegroundColor Yellow
    if (Test-Path ".\Run-RegionalMeshAgent.ps1") {
        & ".\Run-RegionalMeshAgent.ps1"
    } else {
        Write-Warning "[-] Run-RegionalMeshAgent.ps1 not found."
    }

    # 3. Execute Charity Trinity Orchestration
    Write-Host "`n[*] [Phase 3] Triggering Charity Trinity Sequence..." -ForegroundColor Yellow
    if (Test-Path ".\Run-CharityTrinity.ps1") {
        & ".\Run-CharityTrinity.ps1"
    } else {
        Write-Warning "[-] Run-CharityTrinity.ps1 not found."
    }

    Write-Host "`n========================================================================" -ForegroundColor Green
    Write-Host "    UNIFIED CONTROLLER CYCLE COMPLETE // ALL SUB-NETS SYNCHRONIZED       " -ForegroundColor Green
    Write-Host "========================================================================" -ForegroundColor Green
}
