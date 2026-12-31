<#
.SYNOPSIS
    Verifies and summarizes a ROCKNIX backup.

.DESCRIPTION
    This script verifies a ROCKNIX backup (copied via Ubuntu Live USB) and
    reports what was backed up, including ROMs, metadata, and save files.
    
    IMPORTANT: To create the backup, use Ubuntu Live USB to copy files
    from the ext4 partition. See docs/ROCKNIX-TO-ANDROID.md for instructions.

.PARAMETER BackupPath
    Required. The path to your backup folder (e.g., "E:\Flip2-Backup").

.EXAMPLE
    .\Backup-RocknixStorage.ps1 -BackupPath "E:\Flip2-Backup"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [string]$BackupPath
)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ROCKNIX Backup Verification" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Validate backup path
if (-not (Test-Path $BackupPath)) {
    Write-Host "ERROR: Backup path not found: $BackupPath" -ForegroundColor Red
    exit 1
}

Write-Host "Backup location: $BackupPath" -ForegroundColor White
Write-Host ""

# ============================================
# Check ROMs
# ============================================
Write-Host "=== ROMs ===" -ForegroundColor Cyan

$romsPath = Join-Path $BackupPath "roms"
if (Test-Path $romsPath) {
    $systems = Get-ChildItem $romsPath -Directory | Where-Object { 
        $_.Name -notin @("saves", "savestates", "images", "videos", "manuals", "bios")
    }
    
    Write-Host "Found $($systems.Count) system folders:" -ForegroundColor Green
    
    foreach ($system in $systems) {
        $romCount = (Get-ChildItem $system.FullName -File -ErrorAction SilentlyContinue | 
            Where-Object { $_.Extension -notin @(".xml", ".txt", ".cfg") }).Count
        $hasGamelist = Test-Path (Join-Path $system.FullName "gamelist.xml")
        $hasImages = Test-Path (Join-Path $system.FullName "images")
        
        $status = ""
        if ($hasGamelist) { $status += "[gamelist] " }
        if ($hasImages) { $status += "[artwork] " }
        
        Write-Host "  $($system.Name): $romCount ROMs $status" -ForegroundColor Gray
    }
} else {
    Write-Host "WARNING: No 'roms' folder found!" -ForegroundColor Red
    Write-Host "Make sure you copied the 'roms' folder from your ROCKNIX storage." -ForegroundColor Yellow
}

# ============================================
# Check Saves
# ============================================
Write-Host ""
Write-Host "=== Save Files ===" -ForegroundColor Cyan

$saveFolders = @(
    @{ Name = "RetroArch saves"; Path = "retroarch-saves" },
    @{ Name = "RetroArch states"; Path = "retroarch-states" },
    @{ Name = "PS2 memory cards"; Path = "ps2-memcards" },
    @{ Name = "GameCube saves"; Path = "dolphin-gc" },
    @{ Name = "Wii saves"; Path = "dolphin-wii" },
    @{ Name = "PSP saves"; Path = "psp-saves" },
    @{ Name = "N64 saves"; Path = "n64-saves" },
    @{ Name = "NDS saves"; Path = "nds-saves" },
    # Also check .config paths if copied directly
    @{ Name = ".config/retroarch/saves"; Path = ".config\retroarch\saves" },
    @{ Name = ".config/retroarch/states"; Path = ".config\retroarch\states" },
    @{ Name = ".config/aethersx2/memcards"; Path = ".config\aethersx2\memcards" },
    @{ Name = ".config/dolphin-emu/GC"; Path = ".config\dolphin-emu\GC" },
    @{ Name = ".config/dolphin-emu/Wii"; Path = ".config\dolphin-emu\Wii" },
    @{ Name = ".config/ppsspp/PSP/SAVEDATA"; Path = ".config\ppsspp\PSP\SAVEDATA" }
)

$foundSaves = $false
foreach ($folder in $saveFolders) {
    $fullPath = Join-Path $BackupPath $folder.Path
    if (Test-Path $fullPath) {
        $fileCount = (Get-ChildItem $fullPath -Recurse -File -ErrorAction SilentlyContinue).Count
        if ($fileCount -gt 0) {
            Write-Host "  $($folder.Name): $fileCount files" -ForegroundColor Green
            $foundSaves = $true
        }
    }
}

if (-not $foundSaves) {
    Write-Host "  No save files found." -ForegroundColor Yellow
    Write-Host "  Save locations to copy from ROCKNIX:" -ForegroundColor Gray
    Write-Host "    .config/retroarch/saves/" -ForegroundColor Gray
    Write-Host "    .config/retroarch/states/" -ForegroundColor Gray
    Write-Host "    .config/aethersx2/memcards/" -ForegroundColor Gray
    Write-Host "    .config/dolphin-emu/GC/ and Wii/" -ForegroundColor Gray
    Write-Host "    .config/ppsspp/PSP/SAVEDATA/" -ForegroundColor Gray
}

# ============================================
# Total Size
# ============================================
Write-Host ""
Write-Host "=== Summary ===" -ForegroundColor Cyan

$totalSize = (Get-ChildItem $BackupPath -Recurse -File -ErrorAction SilentlyContinue | 
    Measure-Object -Property Length -Sum).Sum
$totalGB = [math]::Round($totalSize / 1GB, 2)

Write-Host "Total backup size: $totalGB GB" -ForegroundColor Yellow
Write-Host ""

# ============================================
# Next Steps
# ============================================
Write-Host "=== Next Steps ===" -ForegroundColor Green
Write-Host ""
Write-Host "1. Format your microSD as exFAT:" -ForegroundColor White
Write-Host "   .\Format-MicroSD.ps1" -ForegroundColor Cyan
Write-Host ""
Write-Host "2. Copy library to microSD:" -ForegroundColor White
Write-Host "   .\Copy-ToMicroSD.ps1 -Source `"$BackupPath`" -Destination `"G:\`"" -ForegroundColor Cyan
Write-Host "   (Replace G: with your microSD drive letter)" -ForegroundColor Gray
Write-Host ""
