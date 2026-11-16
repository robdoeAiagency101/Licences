<#
.SYNOPSIS
    SCRIPT: Parse_Carina_MerkleTangled_Stream.ps1
    ENGINE: PowerShell 5.1 Native Compatible (Robdoe Pty Ltd)
    TARGET: Entangled Merkle DAG B-Tree Live Telemetry Stream for Carina Celestial Quartz Key Fob.
#>

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Set-StrictMode -Version 2.0
$ErrorActionPreference = "SilentlyContinue"

$BackgroundLog = Join-Path $HOME ".sovereign_state\carina_celestial_background.log"
$MerkleLog     = "C:\robdoe-Inc-Charity\SovereignLedgerLogs\tangled_merkle_dag.jsonl"

if (!(Test-Path "C:\robdoe-Inc-Charity\SovereignLedgerLogs")) {
    New-Item -ItemType Directory -Path "C:\robdoe-Inc-Charity\SovereignLedgerLogs" -Force | Out-Null
}

if (-not (Test-Path $BackgroundLog)) {
    Write-Host "[!] Carina background log not found at: $BackgroundLog" -ForegroundColor Red
    Write-Host "[*] Ensure Carina_Celestial_KeyFob_Background_Engine.ps1 is running." -ForegroundColor Yellow
    exit
}

function Get-Sha256Hash ([string]$InputString) {
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($InputString)
    $hasher = [System.Security.Cryptography.SHA256]::Create()
    $hashBytes = $hasher.ComputeHash($bytes)
    return -join ($hashBytes | ForEach-Object { "{0:x2}" -f $_ })
}

Write-Host "[*] Attaching & Tangling Carina Celestial Telemetry into Merkle DAG B-Tree..." -ForegroundColor Cyan
Write-Host "[*] Press Ctrl+C to exit live tangled monitor." -ForegroundColor DarkGray
Write-Host "==========================================================================================================" -ForegroundColor Cyan
Write-Host "TIMESTAMP            | GMST        | STELLAR ANGLE | QUARTZ FREQ | PHASE CORRECTION | MERKLE DAG TANGLE HASH" -ForegroundColor DarkCyan
Write-Host "==========================================================================================================" -ForegroundColor Cyan

$lastLineCount = 0
$previousDagRoot = "0000000000000000000000000000000000000000000000000000000000000000"

while ($true) {
    if (Test-Path $BackgroundLog) {
        $lines = Get-Content -Path $BackgroundLog
        if ($lines.Count -gt $lastLineCount) {
            $newLines = $lines[$lastLineCount..($lines.Count - 1)]
            foreach ($line in $newLines) {
                if ($line -match '\[(.*?)\]\s+\[CARINA_DAEMON\]\s+GMST:\s+(.*?)\°\s+\|\s+StellarAngle:\s+(.*?)\°\s+\|\s+QuartzFreq:\s+(.*?)Hz\s+\|\s+PhaseCorrection:\s+(.*)') {
                    $ts = $Matches[1]
                    $gmst = $Matches[2]
                    $angle = $Matches[3]
                    $freq = $Matches[4]
                    $correction = $Matches[5]

                    # Tangled Merkle DAG Computation: Previous Root + Current Telemetry + Invariant Key (932808725)
                    $tanglePayload = "$previousDagRoot:$ts:$gmst:$angle:$freq:$correction:932808725"
                    $currentDagRoot = Get-Sha256Hash -InputString $tanglePayload
                    $previousDagRoot = $currentDagRoot

                    $color = if ([double]$correction -ge 0) { "Green" } else { "Yellow" }
                    $shortHash = $currentDagRoot.Substring(0, 16) + "..."

                    Write-Host "$ts | $gmst° | $angle° | ${freq}Hz | $correction | 0x$shortHash" -ForegroundColor $color

                    # Append tangled node to immutable JSONL audit chain
                    $tangledEntry = [PSCustomObject][ordered]@{
                        Timestamp       = $ts
                        GMST            = $gmst
                        StellarAngle    = $angle
                        QuartzFreq      = $freq
                        PhaseCorrection = $correction
                        MerkleTangleDag = "0x$currentDagRoot"
                        InvariantKey    = 932808725
                    }
                    $tangledEntry | ConvertTo-Json -Compress | Add-Content -Path $MerkleLog -Encoding UTF8
                }
            }
            $lastLineCount = $lines.Count
        }
    }
    Start-Sleep -Seconds 1
}
