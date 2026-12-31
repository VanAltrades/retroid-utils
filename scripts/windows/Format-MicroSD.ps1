<#
.SYNOPSIS
    Formats a microSD card as exFAT for Android/Windows compatibility.

.DESCRIPTION
    This script safely formats a microSD card as a single exFAT partition.
    It includes multiple safety confirmations to prevent accidental data loss.

.PARAMETER DiskNumber
    Optional. Specify the disk number directly to skip interactive selection.

.PARAMETER Label
    Optional. Volume label for the formatted drive. Defaults to "GAMES".

.PARAMETER AllocationUnitSize
    Optional. Allocation unit size in KB. Defaults to 128 (optimal for large files).

.PARAMETER Force
    Optional. Skip the final confirmation prompt (use with caution!).

.EXAMPLE
    .\Format-MicroSD.ps1
    Interactively selects the disk and formats it.

.EXAMPLE
    .\Format-MicroSD.ps1 -DiskNumber 2 -Label "RETROID"
    Formats disk 2 with label "RETROID".
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [int]$DiskNumber = -1,
    
    [Parameter(Mandatory=$false)]
    [string]$Label = "GAMES",
    
    [Parameter(Mandatory=$false)]
    [int]$AllocationUnitSize = 128,
    
    [Parameter(Mandatory=$false)]
    [switch]$Force
)

$ErrorActionPreference = "Stop"

function Get-RemovableDisks {
    $disks = Get-WmiObject Win32_DiskDrive | Where-Object { 
        $_.MediaType -eq "Removable Media" -or $_.InterfaceType -eq "USB"
    } | Select-Object @{
        Name='DiskNumber'; Expression={ [int]($_.DeviceID -replace '.*PHYSICALDRIVE', '') }
    }, @{
        Name='SizeGB'; Expression={ [math]::Round($_.Size / 1GB, 2) }
    }, Model, InterfaceType, @{
        Name='Partitions'; Expression={ $_.Partitions }
    }

    return $disks
}

function Show-DiskSelection {
    param([array]$Disks)
    
    Write-Host "`n=== Available Removable Disks ===" -ForegroundColor Cyan
    Write-Host ""
    
    if ($Disks.Count -eq 0) {
        Write-Host "No removable disks found!" -ForegroundColor Red
        Write-Host "Please insert your microSD card and try again." -ForegroundColor Yellow
        return -1
    }
    
    foreach ($disk in $Disks) {
        Write-Host "  Disk $($disk.DiskNumber): $($disk.Model)" -ForegroundColor White
        Write-Host "           Size: $($disk.SizeGB) GB | Partitions: $($disk.Partitions)" -ForegroundColor Gray
        Write-Host ""
    }
    
    Write-Host "Enter the disk number to format (or 'q' to quit): " -ForegroundColor Yellow -NoNewline
    $selection = Read-Host
    
    if ($selection -eq 'q' -or $selection -eq 'Q') {
        return -1
    }
    
    try {
        $diskNum = [int]$selection
        if ($Disks.DiskNumber -contains $diskNum) {
            return $diskNum
        } else {
            Write-Host "Invalid disk number." -ForegroundColor Red
            return -1
        }
    } catch {
        Write-Host "Invalid input." -ForegroundColor Red
        return -1
    }
}

function Get-DiskPartitions {
    param([int]$DiskNum)
    
    $partitions = Get-Partition -DiskNumber $DiskNum -ErrorAction SilentlyContinue
    return $partitions
}

# Main execution
Write-Host ""
Write-Host "========================================" -ForegroundColor Red
Write-Host "  MicroSD Formatter (exFAT)" -ForegroundColor Red
Write-Host "========================================" -ForegroundColor Red
Write-Host ""
Write-Host "WARNING: This will ERASE ALL DATA on the selected disk!" -ForegroundColor Red
Write-Host ""

# Check for admin privileges
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "ERROR: This script requires Administrator privileges." -ForegroundColor Red
    Write-Host "Please run PowerShell as Administrator and try again." -ForegroundColor Yellow
    exit 1
}

# Get disk selection
if ($DiskNumber -ge 0) {
    $selectedDisk = $DiskNumber
    Write-Host "Using specified disk number: $selectedDisk" -ForegroundColor Yellow
} else {
    $disks = Get-RemovableDisks
    $selectedDisk = Show-DiskSelection -Disks $disks
    
    if ($selectedDisk -lt 0) {
        Write-Host "`nOperation cancelled." -ForegroundColor Yellow
        exit 0
    }
}

# Get disk info for confirmation
$diskInfo = Get-RemovableDisks | Where-Object { $_.DiskNumber -eq $selectedDisk }

if (-not $diskInfo) {
    Write-Host "ERROR: Could not find disk $selectedDisk" -ForegroundColor Red
    exit 1
}

# Show current partitions
Write-Host ""
Write-Host "=== Current Disk Layout ===" -ForegroundColor Cyan
Write-Host "Disk $selectedDisk`: $($diskInfo.Model)" -ForegroundColor White
Write-Host "Size: $($diskInfo.SizeGB) GB" -ForegroundColor White
Write-Host ""

$partitions = Get-DiskPartitions -DiskNum $selectedDisk
if ($partitions) {
    Write-Host "Current partitions:" -ForegroundColor Yellow
    foreach ($part in $partitions) {
        $sizeGB = [math]::Round($part.Size / 1GB, 2)
        Write-Host "  Partition $($part.PartitionNumber): $sizeGB GB ($($part.Type))" -ForegroundColor Gray
    }
} else {
    Write-Host "No partitions found (disk may be uninitialized)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "=== Planned Format ===" -ForegroundColor Cyan
Write-Host "Format: exFAT" -ForegroundColor White
Write-Host "Label: $Label" -ForegroundColor White
Write-Host "Allocation Unit: ${AllocationUnitSize}KB" -ForegroundColor White
Write-Host ""

# Safety confirmation
Write-Host "========================================" -ForegroundColor Red
Write-Host "  FINAL CONFIRMATION" -ForegroundColor Red
Write-Host "========================================" -ForegroundColor Red
Write-Host ""
Write-Host "You are about to PERMANENTLY ERASE:" -ForegroundColor Red
Write-Host "  Disk $selectedDisk`: $($diskInfo.Model) ($($diskInfo.SizeGB) GB)" -ForegroundColor Yellow
Write-Host ""

if (-not $Force) {
    Write-Host "Type '$selectedDisk CONFIRM' to proceed (or anything else to cancel): " -ForegroundColor Red -NoNewline
    $confirmation = Read-Host
    
    if ($confirmation -ne "$selectedDisk CONFIRM") {
        Write-Host "`nOperation cancelled. No changes were made." -ForegroundColor Green
        exit 0
    }
}

Write-Host ""
Write-Host "Formatting disk $selectedDisk..." -ForegroundColor Cyan

try {
    # Clear the disk
    Write-Host "  Clearing disk..." -ForegroundColor Gray
    Clear-Disk -Number $selectedDisk -RemoveData -RemoveOEM -Confirm:$false -ErrorAction Stop
    
    # Initialize as GPT (better compatibility with large drives)
    Write-Host "  Initializing as GPT..." -ForegroundColor Gray
    Initialize-Disk -Number $selectedDisk -PartitionStyle GPT -ErrorAction Stop
    
    # Create partition using all available space
    Write-Host "  Creating partition..." -ForegroundColor Gray
    $partition = New-Partition -DiskNumber $selectedDisk -UseMaximumSize -AssignDriveLetter -ErrorAction Stop
    
    # Format as exFAT
    Write-Host "  Formatting as exFAT (this may take a moment)..." -ForegroundColor Gray
    $allocationBytes = $AllocationUnitSize * 1024
    Format-Volume -Partition $partition -FileSystem exFAT -NewFileSystemLabel $Label -AllocationUnitSize $allocationBytes -Confirm:$false -ErrorAction Stop
    
    # Get the assigned drive letter
    $driveLetter = $partition.DriveLetter
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  Format Complete!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Drive Letter: ${driveLetter}:" -ForegroundColor Yellow
    Write-Host "File System: exFAT" -ForegroundColor White
    Write-Host "Label: $Label" -ForegroundColor White
    Write-Host "Allocation Unit: ${AllocationUnitSize}KB" -ForegroundColor White
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "  1. Run Copy-ToMicroSD.ps1 to copy your ROM library" -ForegroundColor White
    Write-Host "  2. Insert the microSD into your Retroid Pocket Flip 2" -ForegroundColor White
    Write-Host "  3. Set up ES-DE and emulators on Android" -ForegroundColor White
    
    return "${driveLetter}:"
    
} catch {
    Write-Host ""
    Write-Host "ERROR: Format failed!" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    Write-Host "The disk may be in an inconsistent state." -ForegroundColor Yellow
    Write-Host "Try using Disk Management (diskmgmt.msc) to manually format." -ForegroundColor Yellow
    exit 1
}
