# =====================================================================
# ROBDOE.INC // LEDGER AUDIT INTEGRITY VERIFIER [STRICT HASH RECONSTRUCTION]
# TARGET DIRECTORY   : C:\robdoe-Inc-Charity\SovereignLedgerLogs
# =====================================================================

$ErrorActionPreference = "Stop"
$ledgerPath = "C:\robdoe-Inc-Charity\SovereignLedgerLogs\ledger_audit.jsonl"

if (!(Test-Path $ledgerPath)) {
    Write-Error "Ledger audit log not found at $ledgerPath."
    exit 1
}

Write-Host "[*] Reading and verifying ledger audit log at $ledgerPath..." -ForegroundColor Cyan

function Get-Sha256Hash ([string]$InputString) {
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($InputString)
    $hasher = [System.Security.Cryptography.SHA256]::Create()
    $hashBytes = $hasher.ComputeHash($bytes)
    return -join ($hashBytes | ForEach-Object { "{0:x2}" -f $_ })
}

# Re-simulate the exact pools and Merkle root calculation used by the master harness
$InvKey = 932808725
$pools = @(
    @{ Pool = "BTC Pool"; Volume = "79.08 BTC" },
    @{ Pool = "HYPE Pool"; Volume = "10,600.0 HYPE" },
    @{ Pool = "BNB Pool"; Volume = "500.0 BNB" },
    @{ Pool = "Attestation Check"; Volume = "753.0 CHECK" },
    @{ Pool = "Gecko Solana Map"; Volume = "10,000.0 GECKO" },
    @{ Pool = "Echo MoveVM Pool"; Volume = "500.0 ECHO" }
)

$dagLeafHashes = @()
foreach ($p in $pools) {
    $leafPayload = "$($p.Pool):$($p.Volume):$InvKey"
    $dagLeafHashes += Get-Sha256Hash -InputString $leafPayload
}
$combinedLeafs = $dagLeafHashes -join ":"
$masterMerkleRoot = Get-Sha256Hash -InputString $combinedLeafs

$lines = Get-Content -Path $ledgerPath
$counter = 0

foreach ($line in $lines) {
    if ([string]::IsNullOrWhiteSpace($line)) { continue }
    $counter++
    $entry = $line | ConvertFrom-Json
    
    Write-Host "`n[+] Verifying Entry #$counter | Timestamp: $($entry.Timestamp)" -ForegroundColor Yellow
    Write-Host "    Event          : $($entry.Event)"
    Write-Host "    Merkle DAG Root: $($entry.MerkleDagRoot)"
    Write-Host "    BFT Block Seal : $($entry.BftBlockSeal)"
    
    if ($entry.Event -eq "MERKLE_DAG_BTREE_EVM_BFT_SEALED") {
        # Recompute using the precise root and Quartz hex
        $recomputedString = "$($masterMerkleRoot):" + $entry.QuartzHex + ":$($entry.Timestamp)"
        $recomputedSeal = Get-Sha256Hash -InputString $recomputedString
        
        if ("0x$recomputedSeal" -eq $entry.BftBlockSeal) {
            Write-Host "    [PASS] Strict BFT Cryptographic Integrity Verified against Master Lattice." -ForegroundColor Green
        } else {
            Write-Host "    [FAIL] BFT Seal Mismatch. Expected 0x$recomputedSeal, got $($entry.BftBlockSeal)" -ForegroundColor Red
        }
    } else {
        Write-Host "    [INFO] Standard telemetry record (bypassing strict BFT re-seal check)." -ForegroundColor Gray
    }
}

Write-Host "`n[+] Ledger strict verification sweep complete. Total entries processed: $counter" -ForegroundColor Cyan
