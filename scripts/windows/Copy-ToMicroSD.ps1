<#
.SYNOPSIS
    Copies organized ROM library to a microSD card for Android use.

.DESCRIPTION
    This script copies ROMs, metadata (gamelist.xml, images, videos, manuals),
    and save files to a microSD card in an ES-DE compatible structure.

.PARAMETER Source
    Required. Source directory containing the backup (e.g., "E:\Flip2-Backup").

.PARAMETER Destination
    Required. Destination drive/path (e.g., "G:\").

.PARAMETER ExcludeSystems
    Optional. Array of system folders to exclude (e.g., @("xbox")).

.PARAMETER IncludeSaves
    Optional. If specified, also copies RetroArch saves. Defaults to true.

.EXAMPLE
    .\Copy-ToMicroSD.ps1 -Source "E:\Flip2-Backup" -Destination "G:\"

.EXAMPLE
    .\Copy-ToMicroSD.ps1 -Source "E:\Flip2-Backup" -Destination "G:\" -ExcludeSystems @("xbox", "ps2")
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [string]$Source,
    
    [Parameter(Mandatory=$true)]
    [string]$Destination,
    
    [Parameter(Mandatory=$false)]
    [string[]]$ExcludeSystems = @("xbox"),
    
    [Parameter(Mandatory=$false)]
    [bool]$IncludeSaves = $true
)

$ErrorActionPreference = "Stop"

function Write-Progress-Status {
    param(
        [string]$Activity,
        [string]$Status,
        [int]$PercentComplete = -1
    )
    
    if ($PercentComplete -ge 0) {
        Write-Progress -Activity $Activity -Status $Status -PercentComplete $PercentComplete
    } else {
        Write-Progress -Activity $Activity -Status $Status
    }
}

function Copy-WithRobocopy {
    param(
        [string]$Source,
        [string]$Destination,
        [string]$Description
    )
    
    Write-Host "  Copying: $Description" -ForegroundColor Gray
    
    # robocopy options:
    # /E = copy subdirectories including empty ones
    # /MT:8 = multi-threaded with 8 threads
    # /R:1 = retry once on failure
    # /W:1 = wait 1 second between retries
    # /NJH /NJS = no job header/summary (cleaner output)
    # /NDL = don't log directory names
    # /NC = don't log file classes
    # /NS = don't log file sizes
    # /NP = don't show progress percentage (robocopy's is noisy)
    
    $robocopyArgs = @($Source, $Destination, "/E", "/MT:8", "/R:1", "/W:1", "/NJH", "/NJS")
    
    $result = & robocopy @robocopyArgs
    
    # Robocopy exit codes: 0-7 are success/partial, 8+ are errors
    if ($LASTEXITCODE -ge 8) {
        Write-Host "    WARNING: Some files may not have copied correctly" -ForegroundColor Yellow
    }
}

# Main execution
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ROM Library Copy Tool" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Validate source
if (-not (Test-Path $Source)) {
    Write-Host "ERROR: Source directory not found: $Source" -ForegroundColor Red
    exit 1
}

$romsSource = Join-Path $Source "roms"
if (-not (Test-Path $romsSource)) {
    Write-Host "ERROR: ROMs directory not found: $romsSource" -ForegroundColor Red
    Write-Host "Make sure you've run the backup script first." -ForegroundColor Yellow
    exit 1
}

# Validate destination
if (-not (Test-Path $Destination)) {
    Write-Host "ERROR: Destination not found: $Destination" -ForegroundColor Red
    Write-Host "Make sure your microSD is inserted and formatted." -ForegroundColor Yellow
    exit 1
}

# Get destination drive info
$destDrive = Split-Path -Qualifier $Destination
$driveInfo = Get-PSDrive -Name ($destDrive -replace ':','') -ErrorAction SilentlyContinue

Write-Host "Source:      $Source" -ForegroundColor White
Write-Host "Destination: $Destination" -ForegroundColor White

if ($driveInfo) {
    $freeGB = [math]::Round($driveInfo.Free / 1GB, 2)
    Write-Host "Free Space:  $freeGB GB" -ForegroundColor White
}

if ($ExcludeSystems.Count -gt 0) {
    Write-Host "Excluding:   $($ExcludeSystems -join ', ')" -ForegroundColor Yellow
}

Write-Host ""

# Get system folders to copy
$systemFolders = Get-ChildItem $romsSource -Directory | Where-Object { 
    $_.Name -notin $ExcludeSystems -and
    $_.Name -notin @("saves", "savestates")  # These are handled separately
}

$totalSystems = $systemFolders.Count
Write-Host "Found $totalSystems system folders to copy" -ForegroundColor Cyan
Write-Host ""

# Start copying
Write-Host "Starting copy..." -ForegroundColor Yellow

# Create destination structure
$romsDestination = Join-Path $Destination "ROMs"
$retroarchDest = Join-Path $Destination "RetroArch"

Write-Host ""
Write-Host "=== Copying ROMs and Metadata ===" -ForegroundColor Cyan

$currentSystem = 0
foreach ($system in $systemFolders) {
    $currentSystem++
    $percentComplete = [math]::Round(($currentSystem / $totalSystems) * 100)
    
    Write-Progress-Status -Activity "Copying ROM Library" -Status "System $currentSystem of $totalSystems`: $($system.Name)" -PercentComplete $percentComplete
    
    $systemSource = $system.FullName
    $systemDest = Join-Path $romsDestination $system.Name
    
    # Create destination folder
    if (-not (Test-Path $systemDest)) {
        New-Item -ItemType Directory -Path $systemDest -Force | Out-Null
    }
    
    Copy-WithRobocopy -Source $systemSource -Destination $systemDest -Description $system.Name
}

Write-Progress -Activity "Copying ROM Library" -Completed

# Copy saves if requested
if ($IncludeSaves) {
    Write-Host ""
    Write-Host "=== Copying Save Files ===" -ForegroundColor Cyan
    
    # Create RetroArch save structure
    $savesDest = Join-Path $retroarchDest "saves"
    $statesDest = Join-Path $retroarchDest "states"
    
    New-Item -ItemType Directory -Path $savesDest -Force | Out-Null
    New-Item -ItemType Directory -Path $statesDest -Force | Out-Null
    
    # Copy from various save locations
    $saveSources = @(
        @{ Path = Join-Path $Source "saves"; Dest = $savesDest; Name = "ROM saves" },
        @{ Path = Join-Path $Source "retroarch-saves"; Dest = $savesDest; Name = "RetroArch saves" },
        @{ Path = Join-Path $romsSource "saves"; Dest = $savesDest; Name = "ROMs/saves folder" }
    )
    
    $stateSources = @(
        @{ Path = Join-Path $Source "savestates"; Dest = $statesDest; Name = "ROM savestates" },
        @{ Path = Join-Path $Source "retroarch-states"; Dest = $statesDest; Name = "RetroArch states" },
        @{ Path = Join-Path $romsSource "savestates"; Dest = $statesDest; Name = "ROMs/savestates folder" }
    )
    
    foreach ($saveSource in $saveSources) {
        if (Test-Path $saveSource.Path) {
            Copy-WithRobocopy -Source $saveSource.Path -Destination $saveSource.Dest -Description $saveSource.Name
        }
    }
    
    foreach ($stateSource in $stateSources) {
        if (Test-Path $stateSource.Path) {
            Copy-WithRobocopy -Source $stateSource.Path -Destination $stateSource.Dest -Description $stateSource.Name
        }
    }
    
    # Copy standalone emulator saves to separate folders
    Write-Host ""
    Write-Host "=== Copying Standalone Emulator Saves ===" -ForegroundColor Cyan
    
    $emuSaves = @(
        @{ Path = Join-Path $Source "ps2-memcards"; Dest = Join-Path $Destination "Saves\PS2"; Name = "PS2 memory cards" },
        @{ Path = Join-Path $Source "dolphin-gc"; Dest = Join-Path $Destination "Saves\GameCube"; Name = "GameCube saves" },
        @{ Path = Join-Path $Source "dolphin-wii"; Dest = Join-Path $Destination "Saves\Wii"; Name = "Wii saves" },
        @{ Path = Join-Path $Source "psp-saves"; Dest = Join-Path $Destination "Saves\PSP"; Name = "PSP saves" },
        @{ Path = Join-Path $Source "n64-saves"; Dest = Join-Path $Destination "Saves\N64"; Name = "N64 saves" },
        @{ Path = Join-Path $Source "nds-saves"; Dest = Join-Path $Destination "Saves\NDS"; Name = "NDS saves" }
    )
    
    foreach ($emu in $emuSaves) {
        if (Test-Path $emu.Path) {
            if (-not (Test-Path $emu.Dest)) {
                New-Item -ItemType Directory -Path $emu.Dest -Force | Out-Null
            }
            Copy-WithRobocopy -Source $emu.Path -Destination $emu.Dest -Description $emu.Name
        }
    }
}

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Copy Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Show final structure
Write-Host "MicroSD Structure:" -ForegroundColor Cyan
Write-Host "  ${Destination}" -ForegroundColor White
Write-Host "  ├── ROMs\" -ForegroundColor Gray

$copiedSystems = Get-ChildItem $romsDestination -Directory | Select-Object -First 5
foreach ($sys in $copiedSystems) {
    Write-Host "  │   ├── $($sys.Name)\" -ForegroundColor Gray
}
if ($totalSystems -gt 5) {
    Write-Host "  │   └── ... ($($totalSystems - 5) more systems)" -ForegroundColor Gray
}

if ($IncludeSaves) {
    Write-Host "  ├── RetroArch\" -ForegroundColor Gray
    Write-Host "  │   ├── saves\" -ForegroundColor Gray
    Write-Host "  │   └── states\" -ForegroundColor Gray
    Write-Host "  └── Saves\" -ForegroundColor Gray
    Write-Host "      ├── PS2\" -ForegroundColor Gray
    Write-Host "      ├── GameCube\" -ForegroundColor Gray
    Write-Host "      └── ..." -ForegroundColor Gray
}

# Calculate used space
$usedSize = (Get-ChildItem $Destination -Recurse -File | Measure-Object -Property Length -Sum).Sum
$usedGB = [math]::Round($usedSize / 1GB, 2)

Write-Host ""
Write-Host "Total copied: $usedGB GB" -ForegroundColor Yellow
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Safely eject the microSD from your PC" -ForegroundColor White
Write-Host "  2. Insert it into your Retroid Pocket Flip 2" -ForegroundColor White
Write-Host "  3. Install ES-DE and emulators (see EMULATORS.md)" -ForegroundColor White
Write-Host "  4. Configure ES-DE to point to ${Destination}ROMs" -ForegroundColor White
