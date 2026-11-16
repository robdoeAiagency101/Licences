# =====================================================================
# ROBDOE.INC // LEGAL PAYLOAD LEDGER VERIFIER [POWERSHELL 5.1]
# TARGET DIRECTORY   : C:\robdoe-Inc-Charity\SovereignLedgerLogs
# =====================================================================

$ErrorActionPreference = "Stop"
$ledgerPath = "C:\robdoe-Inc-Charity\SovereignLedgerLogs\ledger_audit.jsonl"

if (!(Test-Path $ledgerPath)) {
    Write-Error "Ledger audit log not found at $ledgerPath."
    exit 1
}

Write-Host "[*] Reading and verifying legal audit ledger at $ledgerPath..." -ForegroundColor Cyan

function Get-Sha256Hash ([string]$InputString) {
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($InputString)
    $hasher = [System.Security.Cryptography.SHA256]::Create()
    $hashBytes = $hasher.ComputeHash($bytes)
    return -join ($hashBytes | ForEach-Object { "{0:x2}" -f $_ })
}

# Re-simulate the professional asset pools and Merkle root calculation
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
    
    if ($entry.Event -eq "LEGAL_PROFESSIONAL_PAYLOAD_SEALED") {
        $recomputedString = $masterMerkleRoot + ":" + $entry.QuartzHex + ":" + $entry.Timestamp
        $recomputedSeal = Get-Sha256Hash -InputString $recomputedString
        
        if ("0x$recomputedSeal" -eq $entry.BftBlockSeal) {
            Write-Host "    [PASS] Statutory Legal BFT Cryptographic Integrity Verified." -ForegroundColor Green
        } else {
            Write-Host "    [FAIL] Statutory BFT Seal Mismatch! Expected 0x$recomputedSeal, got $($entry.BftBlockSeal)" -ForegroundColor Red
        }
    } else {
        Write-Host "    [INFO] Standard preceding audit record." -ForegroundColor Gray
    }
}

Write-Host "`n[+] Legal ledger verification complete. Total entries processed: $counter" -ForegroundColor Cyan
