<#
.SYNOPSIS
    Backs up save data from a Retroid Android microSD to a PC or external drive.

.DESCRIPTION
    Connect the Retroid game card to your PC (card reader). The script inventories
    ROMs\ systems, discovers save folders on the card, and copies them to a
    timestamped folder when you confirm.

    Intended for occasional manual runs — not a scheduled Windows task.

.PARAMETER Source
    Root of the microSD (e.g. "G:\"). If omitted, prompts to pick a removable drive with ROMs\.

.PARAMETER Destination
    Backup parent folder (e.g. "E:\Retroid-Save-Backups"). If omitted, prompts.

.PARAMETER IncludeStates
  Include RetroArch save states. Defaults to true.

.PARAMETER WhatIf
    Report what would be copied without writing files.

.EXAMPLE
    .\Backup-RetroidSaves.ps1

.EXAMPLE
    .\Backup-RetroidSaves.ps1 -Source "G:\" -Destination "E:\Retroid-Save-Backups"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$Source,

    [Parameter(Mandatory = $false)]
    [string]$Destination,

    [Parameter(Mandatory = $false)]
    [bool]$IncludeStates = $true,

    [Parameter(Mandatory = $false)]
    [switch]$WhatIf
)

$ErrorActionPreference = "Stop"

function Get-RetroidSdCandidates {
    Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=2" -ErrorAction SilentlyContinue |
        ForEach-Object {
            $root = $_.DeviceID + "\"
            $roms = Join-Path $root "ROMs"
            if (Test-Path $roms) {
                [PSCustomObject]@{
                    Letter   = $_.DeviceID
                    Label    = $_.VolumeName
                    FreeGB   = [math]::Round($_.FreeSpace / 1GB, 2)
                    RomsPath = $roms
                }
            }
        }
}

function Select-SourcePath {
    $candidates = @(Get-RetroidSdCandidates)
    if ($candidates.Count -eq 0) {
        Write-Host "ERROR: No removable drive with a ROMs\ folder was found." -ForegroundColor Red
        Write-Host "Insert the microSD (card root must contain ROMs\)." -ForegroundColor Yellow
        exit 1
    }
    if ($candidates.Count -eq 1) {
        Write-Host "Using microSD: $($candidates[0].Letter) ($($candidates[0].Label))" -ForegroundColor Cyan
        return ($candidates[0].Letter + "\")
    }

    Write-Host ""
    Write-Host "Multiple game cards found:" -ForegroundColor Cyan
    for ($i = 0; $i -lt $candidates.Count; $i++) {
        $c = $candidates[$i]
        Write-Host "  [$i] $($c.Letter)  $($c.Label)  ($($c.FreeGB) GB free)" -ForegroundColor White
    }
    Write-Host ""
    do {
        $choice = Read-Host "Select drive number"
    } while ($choice -notmatch '^\d+$' -or [int]$choice -lt 0 -or [int]$choice -ge $candidates.Count)

    return ($candidates[[int]$choice].Letter + "\")
}

function Get-RomSystemsInventory {
    param([string]$SourceRoot)

    $romsPath = Join-Path $SourceRoot "ROMs"
    if (-not (Test-Path $romsPath)) {
        return @()
    }

    $skip = @("saves", "savestates", "images", "videos", "manuals", "bios", "media")
    Get-ChildItem $romsPath -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notin $skip } |
        ForEach-Object {
            $romCount = (Get-ChildItem $_.FullName -File -Recurse -ErrorAction SilentlyContinue |
                Where-Object { $_.Extension -notin @(".xml", ".txt", ".cfg", ".m3u") }).Count
            [PSCustomObject]@{
                System   = $_.Name
                RomFiles = $romCount
            }
        } | Sort-Object System
}

function Get-SaveContainersOnCard {
    param(
        [string]$SourceRoot,
        [bool]$IncludeStates
    )

    # Folders on the Android microSD layout (see docs/PERIODIC-SAVE-BACKUP.md)
    $containers = [System.Collections.Generic.List[object]]::new()

    $staticPaths = @(
        @{ Label = "RetroArch saves"; Relative = "RetroArch\saves" },
        @{ Label = "DuckStation / PS1 (Saves)"; Relative = "Saves\PS1" }
        @{ Label = "PS2 memory cards"; Relative = "Saves\PS2" },
        @{ Label = "GameCube saves"; Relative = "Saves\GameCube" },
        @{ Label = "Wii saves"; Relative = "Saves\Wii" },
        @{ Label = "PSP save data"; Relative = "Saves\PSP" },
        @{ Label = "N64 saves"; Relative = "Saves\N64" },
        @{ Label = "NDS saves"; Relative = "Saves\NDS" }
    )

    if ($IncludeStates) {
        $staticPaths += @{ Label = "RetroArch states"; Relative = "RetroArch\states" }
    }

    foreach ($entry in $staticPaths) {
        $full = Join-Path $SourceRoot $entry.Relative
        if (-not (Test-Path $full)) { continue }

        $files = Get-ChildItem $full -File -Recurse -ErrorAction SilentlyContinue
        if ($files.Count -eq 0) { continue }

        $bytes = ($files | Measure-Object -Property Length -Sum).Sum
        $containers.Add([PSCustomObject]@{
                Label    = $entry.Label
                Relative = $entry.Relative
                FullPath = $full
                Files    = $files.Count
                Bytes    = $bytes
            })
    }

    # Per-system loose saves under ROMs\<system> (e.g. memory cards in ROMs\psx)
    $saveExtensions = @(".srm", ".sav", ".sram", ".mcd", ".mcr", ".sra", ".eep", ".dsv", ".nds.sav")
    $romsPath = Join-Path $SourceRoot "ROMs"
    if (Test-Path $romsPath) {
        foreach ($systemDir in Get-ChildItem $romsPath -Directory -ErrorAction SilentlyContinue) {
            $loose = Get-ChildItem $systemDir.FullName -File -Recurse -ErrorAction SilentlyContinue |
                Where-Object { $saveExtensions -contains $_.Extension.ToLowerInvariant() }
            if ($loose.Count -eq 0) { continue }

            $bytes = ($loose | Measure-Object -Property Length -Sum).Sum
            $rel = "ROMs\$($systemDir.Name)"
            $containers.Add([PSCustomObject]@{
                    Label    = "Loose saves in $rel"
                    Relative = $rel
                    FullPath = $systemDir.FullName
                    Files    = $loose.Count
                    Bytes    = $bytes
                    LooseOnly = $true
                })
        }
    }

    return $containers
}

function Format-ByteSize {
    param([long]$Bytes)
    if ($Bytes -gt 1GB) { return "{0:N2} GB" -f ($Bytes / 1GB) }
    if ($Bytes -gt 1MB) { return "{0:N1} MB" -f ($Bytes / 1MB) }
    if ($Bytes -gt 1KB) { return "{0:N0} KB" -f ($Bytes / 1KB) }
    return "{0:N0} B" -f $Bytes
}

function Copy-SaveContainer {
    param(
        [string]$From,
        [string]$To,
        [bool]$LooseOnly,
        [string[]]$SaveExtensions
    )

    if (-not (Test-Path $To)) {
        New-Item -ItemType Directory -Path $To -Force | Out-Null
    }

    if ($LooseOnly) {
        foreach ($file in Get-ChildItem $From -File -Recurse -ErrorAction SilentlyContinue) {
            if ($SaveExtensions -notcontains $file.Extension.ToLowerInvariant()) { continue }
            $relative = $file.FullName.Substring($From.Length).TrimStart('\')
            $targetFile = Join-Path $To $relative
            $targetDir = Split-Path $targetFile -Parent
            if (-not (Test-Path $targetDir)) {
                New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
            }
            Copy-Item -LiteralPath $file.FullName -Destination $targetFile -Force
        }
        return
    }

    $robocopyArgs = @($From, $To, "/E", "/MT:8", "/R:1", "/W:1", "/NFL", "/NDL", "/NJH", "/NJS", "/NP")
    & robocopy @robocopyArgs | Out-Null
    if ($LASTEXITCODE -ge 8) {
        Write-Warning "Robocopy reported errors copying $From"
    }
}

# --- Main ---
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Retroid Save Backup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if (-not $Source) {
    $Source = Select-SourcePath
} else {
    $Source = $Source.TrimEnd('\') + '\'
}

if (-not (Test-Path $Source)) {
    Write-Host "ERROR: Source not found: $Source" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path (Join-Path $Source "ROMs"))) {
    Write-Host "ERROR: No ROMs\ folder under $Source" -ForegroundColor Red
    Write-Host "Point -Source at the microSD root (e.g. G:\), not ROMs\ itself." -ForegroundColor Yellow
    exit 1
}

Write-Host "Card root: $Source" -ForegroundColor White
Write-Host ""

# ROM inventory
$systems = @(Get-RomSystemsInventory -SourceRoot $Source)
Write-Host "=== ROM systems on card ($($systems.Count)) ===" -ForegroundColor Cyan
if ($systems.Count -eq 0) {
    Write-Host "  (none listed)" -ForegroundColor Yellow
} else {
    $systems | Format-Table -AutoSize System, RomFiles
}

# Save discovery
$containers = @(Get-SaveContainersOnCard -SourceRoot $Source -IncludeStates $IncludeStates)

Write-Host "=== Save locations found ===" -ForegroundColor Cyan
if ($containers.Count -eq 0) {
    Write-Host ""
    Write-Host "No save folders with files were found on this card." -ForegroundColor Yellow
    Write-Host "Configure emulators to store saves on the microSD — see docs\PERIODIC-SAVE-BACKUP.md" -ForegroundColor Gray
    Write-Host ""
    exit 0
}

$containers | ForEach-Object {
    $_ | Add-Member -NotePropertyName Size -NotePropertyValue (Format-ByteSize $_.Bytes) -Force
}
$containers | Format-Table -AutoSize Label, Files, Size, Relative

$totalFiles = ($containers | Measure-Object -Property Files -Sum).Sum
$totalBytes = ($containers | Measure-Object -Property Bytes -Sum).Sum
Write-Host "Total: $totalFiles files, $(Format-ByteSize $totalBytes)" -ForegroundColor White
Write-Host ""

if ($WhatIf) {
    Write-Host "WhatIf: no files copied." -ForegroundColor Yellow
    exit 0
}

if (-not $Destination) {
    Write-Host "Backup destination (folder on PC or external drive):" -ForegroundColor Cyan
    $Destination = Read-Host "Path (e.g. E:\Retroid-Save-Backups)"
}

$Destination = $Destination.TrimEnd('\')
if (-not (Test-Path $Destination)) {
    $create = Read-Host "Destination does not exist. Create it? (y/N)"
    if ($create -match '^[yY]') {
        New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    } else {
        Write-Host "Cancelled." -ForegroundColor Yellow
        exit 0
    }
}

$stamp = Get-Date -Format "yyyy-MM-dd_HHmmss"
$backupRoot = Join-Path $Destination $stamp

Write-Host ""
Write-Host "Will copy to: $backupRoot" -ForegroundColor Cyan
$confirm = Read-Host "Proceed? (y/N)"
if ($confirm -notmatch '^[yY]') {
    Write-Host "Cancelled." -ForegroundColor Yellow
    exit 0
}

New-Item -ItemType Directory -Path $backupRoot -Force | Out-Null

$saveExtensions = @(".srm", ".sav", ".sram", ".mcd", ".mcr", ".sra", ".eep", ".dsv", ".nds.sav")

Write-Host ""
Write-Host "Copying..." -ForegroundColor Yellow

foreach ($c in $containers) {
    $destPath = Join-Path $backupRoot $c.Relative
    Write-Host "  $($c.Label) -> $($c.Relative)" -ForegroundColor Gray
    Copy-SaveContainer -From $c.FullPath -To $destPath -LooseOnly:($c.LooseOnly -eq $true) -SaveExtensions $saveExtensions
}

# Manifest
$manifestLines = @(
    "Retroid save backup"
    "Created: $(Get-Date -Format o)"
    "Source: $Source"
    ""
    "ROM systems:"
)
foreach ($s in $systems) {
    $manifestLines += "  $($s.System): $($s.RomFiles) ROM files"
}
$manifestLines += ""
$manifestLines += "Save containers:"
foreach ($c in $containers) {
    $manifestLines += "  $($c.Label) | $($c.Relative) | $($c.Files) files | $(Format-ByteSize $c.Bytes)"
}
$manifestPath = Join-Path $backupRoot "backup-manifest.txt"
$manifestLines | Set-Content -Path $manifestPath -Encoding UTF8

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Backup complete" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "  $backupRoot" -ForegroundColor White
Write-Host ""
Write-Host "Safely eject the microSD before removing it." -ForegroundColor Cyan
Write-Host ""