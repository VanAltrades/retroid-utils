<#
.SYNOPSIS
    Scans microSD card for save files and prints a summary table.

.DESCRIPTION
    This script searches for save files from ROCKNIX backup on the microSD card
    and reports which systems have saves, their locations, and file counts.

.PARAMETER Path
    Required. Path to scan (e.g., "G:\" for microSD or "E:\Flip2-Backup" for backup).

.EXAMPLE
    .\Find-SaveFiles.ps1 -Path "G:\"

.EXAMPLE
    .\Find-SaveFiles.ps1 -Path "E:\Flip2-Backup"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [string]$Path
)

$ErrorActionPreference = "Continue"

# Validate path exists
if (-not (Test-Path $Path)) {
    Write-Host ""
    Write-Host "ERROR: Path not found: $Path" -ForegroundColor Red
    Write-Host ""
    Write-Host "Make sure the drive is connected." -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Save File Scanner" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Scanning: $Path" -ForegroundColor White
Write-Host ""

# Define save file patterns and locations to search
$saveLocations = @(
    # RetroArch saves (in organized structure)
    @{
        Name = "RetroArch Saves"
        System = "Multi-system"
        Paths = @("RetroArch\saves", "retroarch-saves", "saves")
        Extensions = @("*.srm", "*.sav", "*.sram")
        Emulator = "RetroArch"
        ImportPath = "Settings → Directory → Savefile Directory"
    },
    @{
        Name = "RetroArch States"
        System = "Multi-system"
        Paths = @("RetroArch\states", "retroarch-states", "savestates", "states")
        Extensions = @("*.state*", "*.savestate")
        Emulator = "RetroArch"
        ImportPath = "Settings → Directory → Savestate Directory"
    },
    # PS1 saves
    @{
        Name = "PlayStation 1"
        System = "PS1"
        Paths = @("Saves\PS1", "ps1-memcards", "duckstation-memcards", "ROMs\psx")
        Extensions = @("*.mcd", "*.mcr", "*.srm")
        Emulator = "DuckStation"
        ImportPath = "Settings → Memory Cards → Browse"
    },
    # PS2 saves
    @{
        Name = "PlayStation 2"
        System = "PS2"
        Paths = @("Saves\PS2", "ps2-memcards", "aethersx2-memcards")
        Extensions = @("*.ps2", "Mcd*.ps2", "*.bin")
        Emulator = "NetherSX2"
        ImportPath = "Settings → Memory Card → Slot 1 → Browse"
    },
    # GameCube saves
    @{
        Name = "GameCube"
        System = "GC"
        Paths = @("Saves\GameCube", "dolphin-gc", "GC")
        Extensions = @("*.raw", "*.gci", "*.gcs")
        Emulator = "Dolphin"
        ImportPath = "Settings → GameCube → Memory Card Path"
    },
    # Wii saves
    @{
        Name = "Wii"
        System = "Wii"
        Paths = @("Saves\Wii", "dolphin-wii", "Wii")
        Extensions = @("*.bin", "*.dat")
        Emulator = "Dolphin"
        ImportPath = "Copy to Dolphin's Wii folder"
    },
    # PSP saves
    @{
        Name = "PlayStation Portable"
        System = "PSP"
        Paths = @("Saves\PSP", "psp-saves", "SAVEDATA", "PSP\SAVEDATA")
        Extensions = @("PARAM.SFO", "*.bin", "*.dat")
        Emulator = "PPSSPP"
        ImportPath = "Copy to PSP/SAVEDATA/ folder"
    },
    # N64 saves
    @{
        Name = "Nintendo 64"
        System = "N64"
        Paths = @("Saves\N64", "n64-saves", "mupen64plus")
        Extensions = @("*.sra", "*.eep", "*.fla", "*.mpk", "*.srm")
        Emulator = "Mupen64Plus FZ"
        ImportPath = "Settings → Data Storage → Game Save Folder"
    },
    # NDS saves
    @{
        Name = "Nintendo DS"
        System = "NDS"
        Paths = @("Saves\NDS", "nds-saves", "drastic", "DraStic\backup")
        Extensions = @("*.dsv", "*.sav", "*.nds.sav")
        Emulator = "DraStic"
        ImportPath = "Options → Edit Save Data Path"
    }
)

# Results collection
$results = @()

foreach ($location in $saveLocations) {
    $foundFiles = @()
    $foundPath = $null
    
    foreach ($subPath in $location.Paths) {
        try {
            $fullPath = Join-Path $Path $subPath
            
            if (Test-Path $fullPath -ErrorAction SilentlyContinue) {
                foreach ($ext in $location.Extensions) {
                    $files = Get-ChildItem -Path $fullPath -Filter $ext -Recurse -File -ErrorAction SilentlyContinue
                    if ($files) {
                        $foundFiles += $files
                        if (-not $foundPath) {
                            $foundPath = $fullPath
                        }
                    }
                }
            }
        } catch {
            # Silently continue if path issues
            continue
        }
    }
    
    # Remove duplicates
    $uniqueFiles = $foundFiles | Sort-Object FullName -Unique
    
    if ($uniqueFiles.Count -gt 0) {
        $totalSize = ($uniqueFiles | Measure-Object -Property Length -Sum).Sum
        $sizeStr = if ($totalSize -gt 1MB) {
            "{0:N1} MB" -f ($totalSize / 1MB)
        } elseif ($totalSize -gt 1KB) {
            "{0:N0} KB" -f ($totalSize / 1KB)
        } else {
            "{0:N0} B" -f $totalSize
        }
        
        $results += [PSCustomObject]@{
            System = $location.Name
            FileCount = $uniqueFiles.Count
            Size = $sizeStr
            Location = $foundPath -replace [regex]::Escape($Path), ""
            Emulator = $location.Emulator
            ImportSetting = $location.ImportPath
        }
    }
}

# Print results
if ($results.Count -eq 0) {
    Write-Host "No save files found at $Path" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Expected locations:" -ForegroundColor Gray
    Write-Host "  - RetroArch\saves\" -ForegroundColor Gray
    Write-Host "  - Saves\PS2\" -ForegroundColor Gray
    Write-Host "  - Saves\GameCube\" -ForegroundColor Gray
    Write-Host "  - Saves\PSP\" -ForegroundColor Gray
} else {
    Write-Host "=== SAVE FILES FOUND ===" -ForegroundColor Green
    Write-Host ""
    
    # Summary table
    $results | Format-Table -AutoSize -Property @(
        @{Label="System"; Expression={$_.System}; Width=20},
        @{Label="Files"; Expression={$_.FileCount}; Alignment="Right"},
        @{Label="Size"; Expression={$_.Size}; Alignment="Right"},
        @{Label="Location"; Expression={$_.Location}}
    )
    
    Write-Host ""
    Write-Host "=== IMPORT INSTRUCTIONS ===" -ForegroundColor Cyan
    Write-Host ""
    
    foreach ($result in $results) {
        Write-Host "$($result.System)" -ForegroundColor Yellow
        Write-Host "  Emulator: $($result.Emulator)" -ForegroundColor White
        Write-Host "  Path:     $Path$($result.Location)" -ForegroundColor Gray
        Write-Host "  Import:   $($result.ImportSetting)" -ForegroundColor Cyan
        Write-Host ""
    }
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Return results for programmatic use
return $results
