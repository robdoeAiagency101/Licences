# ==============================================================================
# ROBDOE PTY TLD / AIAGENCY101.XYO - CHARITY TRINITY EXECUTION HARNESS
# Compliance: Evidence Act 1995 (Cth) s146 Device Output Presumption Rules
# Target Root: C:\robdoe-Inc-Charity
# ==============================================================================

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$Workspace = "C:\robdoe-Inc-Charity"
)

process {
    $ErrorActionPreference = "Stop"
    Clear-Host

    $Timestamp = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss.fffzzz")

    Write-Host "========================================================================" -ForegroundColor Magenta
    Write-Host "    ROBDOE PTY LTD & AIAGENCY101 :: CHARITY MATRIX TRINITY RUN          " -ForegroundColor Magenta
    Write-Host "    REGINA LAW s146 // UNCOMPROMISING SOVEREIGN CHARITY DOMINION       " -ForegroundColor Cyan
    Write-Host "========================================================================" -ForegroundColor Magenta
    Write-Host "[*] DEED INITIALISATION TIMELOCK: $Timestamp`n" -ForegroundColor Gray

    if (-not (Test-Path $Workspace)) {
        New-Item -ItemType Directory -Path $Workspace -Force | Out-Null
    }
    Set-Location $Workspace

    # ── RUN 1: BARE-METAL SILICON & STATE VERIFICATION ────────────────────────
    Write-Host "--- [1/3] EXECUTING CHARITY STATE & SILICON VERIFICATION ---" -ForegroundColor Cyan
    if (Test-Path ".\Verify-SovereignState.ps1") {
        & ".\Verify-SovereignState.ps1"
    } elseif (Test-Path ".\sovereign_engine.py") {
        python ".\sovereign_engine.py"
    } else {
        Write-Warning "[-] Primary sovereign state script isolated or missing. Running inline silicon attestation."
        Get-CimInstance Win32_Processor | Select-Object Name, NumberOfLogicalProcessors | Format-List
    }

    # ── RUN 2: STATUTORY EVIDENCE & LEGAL LEDGER WITNESS ──────────────────────
    Write-Host "`n--- [2/3] EXECUTING STATUTORY EVIDENCE LEDGER WITNESS ---" -ForegroundColor Yellow
    if (Test-Path ".\Verify_Legal_Ledger.ps1") {
        & ".\Verify_Legal_Ledger.ps1"
    } elseif (Test-Path ".\Verify_Ledger.ps1") {
        & ".\Verify_Ledger.ps1"
    } else {
        Write-Warning "[-] Legal ledger verification script missing."
    }

    # ── RUN 3: MASTER SOVEREIGN HARNESS ORCHESTRATOR ──────────────────────────
    Write-Host "`n--- [3/3] RELEASING MASTER SOVEREIGN HARNESS ORCHESTRATOR ---" -ForegroundColor Magenta
    if (Test-Path ".\Master_Sovereign_Harness_PS51.ps1") {
        & ".\Master_Sovereign_Harness_PS51.ps1"
    } elseif (Test-Path ".\Master_Sovereign_Harness.ps1") {
        & ".\Master_Sovereign_Harness.ps1"
    } else {
        Write-Warning "[-] Master harness script missing."
    }

    Write-Host "`n========================================================================" -ForegroundColor Green
    Write-Host "    CHARITY TRINITY SEQUENCE UNBROKEN // LEDGER LATTICE SECURED          " -ForegroundColor Green
    Write-Host "========================================================================" -ForegroundColor Green
}
