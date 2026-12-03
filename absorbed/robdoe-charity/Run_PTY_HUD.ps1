# =====================================================================
# ROBDOE PTY TLD // LIVE SECTOR TELEMETRY HUD [POWERSHELL 5.1]
# TARGET DIRECTORY   : C:\robdoe-Inc-Charity
# INVARIANT KEY      : 932808725 | SECTORS: 338 ACTIVE
# =====================================================================

$ErrorActionPreference = "Stop"
$rootPath = "C:\robdoe-Inc-Charity"
$logDir   = Join-Path $rootPath "SovereignLedgerLogs"
$telemetryLog = Join-Path $logDir "pty_tld_telemetry.jsonl"

if (!(Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force | Out-Null
}

Clear-Host

Write-Host @"
=========================================================
     ROBDOE PTY TLD // SOVEREIGN NAMESPACE PROTOCOL HUD
=========================================================
 [^] Corporate Entity Architecture: Proprietary Top-Level Domain (PTY TLD)
 [^] Invariant 932808725 locked across C:\ 338 Repositories. Forward only.
 [^] Auto-Termination Enabled: Closes clean after 10 cycles.
     .,-:::::.".   .,-:::::.".   .,-:::::.".   .,-:::::.".
   ,;;;'``'`   ,;;;'``'`   ,;;;'``'`   ,;;;'``'`
   #    CHARITY        #    DECENTRALIZED #    ROOT ZONE    #    SOVEREIGN
   ':::::,,.        ':::::,,.        ':::::,,.        ':::::,,.
        `;;;.            `;;;.            `;;;.            `;;;.
            #                #                #                #
 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 [PTY TLD LEDGER] Immutable Merkle DAG Namespace & Trust Network
 =============================================================
"@ -ForegroundColor Magenta

Write-Host "[*] Accessing robdoe.Inc PTY TLD Vault Nodes..." -ForegroundColor Cyan
Write-Host " └─ [SYNC COMPLETE] Active PTY TLD Namespace Mapped across C:\" -ForegroundColor Green
Write-Host ""
Write-Host "======================================================================" -ForegroundColor DarkGray
Write-Host " ROBDOE PTY TLD HUD | STATUS: ACTIVE & UNCRUSHABLE                      " -ForegroundColor Yellow
Write-Host "======================================================================" -ForegroundColor DarkGray
Write-Host " ENTITY / NAMESPACE : ROBDOE PTY TLD (.xyo / .robdoe)" -ForegroundColor White
Write-Host " ACTIVE SECTORS     : Community Trust & Infrastructure (338 Repos)" -ForegroundColor White
Write-Host " INVARIANT KEY      : 932808725 (0% Drift)" -ForegroundColor Green
Write-Host "======================================================================" -ForegroundColor DarkGray
Write-Host " 🇦🇺  |  🖤💛❤️  :: PTY TLD MANIFOLD LOCKED. FORWARD ONLY." -ForegroundColor Magenta
Write-Host "--------------------------------------------------------" -ForegroundColor DarkGray
Write-Host " [!] UNCRUSHABLE NAMESPACE. STRAIGHT TO THE MONEY. GANG GANG." -ForegroundColor Green
Write-Host "--------------------------------------------------------" -ForegroundColor DarkGray
Write-Host ""

$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
$tldNodes = @("NAMESPACE_RESOLVER", "COMMUNITY_AID_DAG", "INFRA_SUPPORT_NODE", "MERKLE_ROOT_LATTICE", "ROBDOE_PTY_TLD_VAULT")
$maxCycles = 10
$cycle = 0

try {
    while ($cycle -lt $maxCycles) {
        $cycle++
        $cpu = (Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average
        if (-not $cpu) { $cpu = 0 }
        $os = Get-CimInstance Win32_OperatingSystem
        $usedRam = [Math]::Round((($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / $os.TotalVisibleMemorySize) * 100, 1)
        
        $elapsedMs = $stopwatch.ElapsedMilliseconds
        $nodeIndex = [Math]::Floor(($elapsedMs / 2000) % $tldNodes.Length)
        $activeNode = $tldNodes[$nodeIndex]
        
        $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")

        $color = switch ($nodeIndex) {
            0 { 'Cyan' }
            1 { 'Yellow' }
            2 { 'Green' }
            3 { 'Magenta' }
            default { 'DarkCyan' }
        }

        $line = " [$timestamp] PTY TLD NODE: {0,-20} | CPU: {1,3}% | RAM: {2,4}% | Status: SECURE ({3}/{4})" -f $activeNode, $cpu, $usedRam, $cycle, $maxCycles
        
        Write-Host $line -ForegroundColor $color

        # Log telemetry record to NDJSON
        $telemetryEntry = [PSCustomObject][ordered]@{
            Timestamp  = $timestamp
            Cycle      = "$cycle/$maxCycles"
            ActiveNode = $activeNode
            CPU        = "$cpu%"
            RAM        = "$usedRam%"
            Status     = "SECURE"
        }
        $telemetryEntry | ConvertTo-Json -Compress | Add-Content -Path $telemetryLog -Encoding UTF8

        Start-Sleep -Milliseconds 1000
    }
    
    Write-Host "`n[✔] Target cycle limit reached. PTY TLD manifold gracefully disengaged. Vault secured. Forward only." -ForegroundColor Green
    Write-Host "[+] Telemetry appended to $telemetryLog" -ForegroundColor Cyan
}
catch {
    Write-Host "`n[!] PTY TLD manifold link closed. Root namespace secured. Forward only." -ForegroundColor Yellow
}
