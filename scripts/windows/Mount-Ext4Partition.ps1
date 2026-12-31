<#
.SYNOPSIS
    Displays information about accessing ext4 partitions from Windows.

.DESCRIPTION
    Windows cannot natively read ext4 filesystems (used by ROCKNIX).
    
    The recommended method is booting Ubuntu from USB:
    - 100% reliable for reading ext4
    - Installs nothing on your Windows system  
    - Uses only trusted, open-source software

.NOTES
    See docs/ROCKNIX-TO-ANDROID.md for complete instructions.
#>

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Accessing ext4 Partitions from Windows" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Windows cannot natively read ext4 filesystems." -ForegroundColor Yellow
Write-Host ""
Write-Host "RECOMMENDED: Ubuntu Live USB" -ForegroundColor Green
Write-Host "--------------------------------------------" -ForegroundColor Green
Write-Host ""
Write-Host "This method is 100% reliable and installs nothing on Windows:" -ForegroundColor White
Write-Host ""
Write-Host "1. Download Ubuntu Desktop:" -ForegroundColor Cyan
Write-Host "   https://ubuntu.com/download/desktop" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Download Rufus (open source USB creator):" -ForegroundColor Cyan
Write-Host "   https://rufus.ie" -ForegroundColor Gray
Write-Host "   GitHub: https://github.com/pbatard/rufus" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Create bootable USB with Rufus" -ForegroundColor Cyan
Write-Host ""
Write-Host "4. Boot from USB, select 'Try Ubuntu'" -ForegroundColor Cyan
Write-Host ""
Write-Host "5. Your ext4 partition will auto-mount in Ubuntu's file manager" -ForegroundColor Cyan
Write-Host ""
Write-Host "6. Copy files to your backup drive, then reboot to Windows" -ForegroundColor Cyan
Write-Host ""
Write-Host "--------------------------------------------" -ForegroundColor Green
Write-Host ""
Write-Host "See docs\ROCKNIX-TO-ANDROID.md for detailed instructions." -ForegroundColor Yellow
Write-Host ""
