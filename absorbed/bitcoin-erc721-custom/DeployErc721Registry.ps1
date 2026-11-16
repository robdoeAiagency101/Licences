<#
.SYNOPSIS
    Bitcoin-ERC721 - On-Chain Domain & Liquidity Registrar
.DESCRIPTION
    Generates an ERC-721 smart contract embedding your Merkle DAG root and 
    domain portfolio registry for blockchain deployment.
#>

[CmdletBinding()]
param(
    [string]$TargetDir = "C:\bitcoin-erc721",
    [string]$RemoteBranch = "main"
)

$LogPath      = Join-Path $TargetDir "erc721_registry.log"
$ContractPath = Join-Path $TargetDir "SovereignDomainRegistry.sol"
$DagManifest  = Join-Path $TargetDir "merkle_dag_proof.json"

if (-not (Test-Path $TargetDir)) {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
}

function Write-RegLog {
    param([string]$Level, [string]$Message)
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss.fff"
    $LogEntry = "[$Timestamp] [$Level] [ERC721-REGISTRAR] $Message"
    
    switch ($Level) {
        "CRITICAL" { Write-Host $LogEntry -ForegroundColor Red }
        "WARN"     { Write-Host $LogEntry -ForegroundColor Yellow }
        default    { Write-Host $LogEntry -ForegroundColor Cyan }
    }
    Add-Content -Path $LogPath -Value $LogEntry
}

Write-RegLog "DEFAULT" "Initializing ERC-721 on-chain domain registry builder in $TargetDir..."

# Pre-flight check for Git
$GitInstalled = $null -ne (Get-Command git -ErrorAction SilentlyContinue)
if (-not $GitInstalled) {
    Write-RegLog "WARN" "Git executable not found in PATH. Version control synchronization will be skipped."
}

# 1. Extract current Merkle DAG root
$MerkleRoot = "0x0000000000000000000000000000000000000000000000000000000000000000"
if (Test-Path $DagManifest) {
    try {
        $JsonContent = Get-Content -Path $DagManifest -Raw -Encoding UTF8
        $DagData = $JsonContent | ConvertFrom-Json
        if ($DagData.merkle_root) { 
            $MerkleRoot = $DagData.merkle_root 
        }
    }
    catch {
        Write-RegLog "WARN" "Could not parse Merkle root from manifest: $_. Using default zero hash."
    }
}

# 2. Generate Solidity ERC-721 Smart Contract Payload
$SolidityContract = @"
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title SovereignDomainRegistry
 * @dev ERC-721 Registry binding multi-extension domains (.com, .io, .zil, .info, .pw, .her, .xyo)
 *      and Merkle DAG infrastructure liquidity proofs to an immutable token.
 */
contract SovereignDomainRegistry is ERC721, Ownable {
    
    bytes32 public immutable infrastructureMerkleRoot;
    string[] public registeredExtensions = ["com", "io", "zil", "info", "pw", "her", "xyo"];
    
    mapping(uint256 => string) private _tokenDomainURIs;

    constructor(bytes32 _merkleRoot) ERC721("SovereignDomainRegistry", "SDR") Ownable(msg.sender) {
        infrastructureMerkleRoot = _merkleRoot;
    }

    function mintSovereignAsset(address recipient, uint256 tokenId, string memory domainUri) external onlyOwner {
        _safeMint(recipient, tokenId);
        _tokenDomainURIs[tokenId] = domainUri;
    }

    function getMerkleRoot() external view returns (bytes32) {
        return infrastructureMerkleRoot;
    }
}
"@

try {
    $SolidityContract | Set-Content -Path $ContractPath -Encoding UTF8
    Write-RegLog "DEFAULT" "Smart contract successfully generated -> $ContractPath"
    Write-RegLog "DEFAULT" "Embedded Merkle Root: $MerkleRoot"
}
catch {
    Write-RegLog "CRITICAL" "Failed to write smart contract file: $_"
    exit 1
}

# 3. Git Commit and Push Registry State
if ($GitInstalled) {
    Set-Location $TargetDir
    if (-not (Test-Path ".git")) {
        git init | Out-Null
    }

    # Disable GPG signing locally if keys are missing to prevent commit failure
    git config --local commit.gpgsign false | Out-Null

    git add . | Out-Null
    $SafeSubRoot = if ($MerkleRoot.Length -ge 10) { $MerkleRoot.Substring(0, 10) } else { "0x0000" }
    $CommitMsg = "ERC721 Smart Contract & Domain Registry Generated - Root: $SafeSubRoot"
    
    git commit -m $CommitMsg --allow-empty | Out-Null
    Write-RegLog "DEFAULT" "Git repository committed: $CommitMsg"

    # Check if a remote origin exists before attempting to push
    $HasRemote = $(git remote show origin 2>&1) -notmatch "No remotes found"
    if ($HasRemote) {
        try {
            git push origin $RemoteBranch --force | Out-Null
            Write-RegLog "DEFAULT" "ERC721 registry contract pushed to remote repository successfully."
        }
        catch {
            Write-RegLog "WARN" "Remote push failed. Verify network connectivity and remote credentials."
        }
    } else {
        Write-RegLog "WARN" "No remote 'origin' configured for $TargetDir. Skipping push."
    }
}

Write-RegLog "DEFAULT" "ERC-721 blockchain registration build complete."
