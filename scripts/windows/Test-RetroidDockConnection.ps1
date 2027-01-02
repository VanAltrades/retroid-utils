<#
.SYNOPSIS
    Diagnoses Retroid dock audio routing and gamepad devices via ADB (read-only).

.DESCRIPTION
    Run while the Flip 2 is connected with USB debugging or wireless debugging.
    Does not change audio or controller settings. Prints guidance from docs/DOCK-QOL.md.

.PARAMETER AdbPath
    Path to adb.exe. Defaults to "adb" on PATH.

.EXAMPLE
    .\Test-RetroidDockConnection.ps1
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$AdbPath = "adb"
)

$ErrorActionPreference = "Continue"

function Invoke-Adb {
    param([string[]]$Args)
    & $AdbPath @Args 2>&1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Retroid Dock Connection Diagnostic" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Locate adb
$adbResolved = Get-Command $AdbPath -ErrorAction SilentlyContinue
if (-not $adbResolved) {
    $commonPaths = @(
        "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe",
        "$env:USERPROFILE\AppData\Local\Android\Sdk\platform-tools\adb.exe"
    )
    foreach ($p in $commonPaths) {
        if (Test-Path $p) {
            $AdbPath = $p
            break
        }
    }
}

if (-not (Get-Command $AdbPath -ErrorAction SilentlyContinue) -and -not (Test-Path $AdbPath)) {
    Write-Host "ERROR: adb not found. Install Android platform-tools or set -AdbPath." -ForegroundColor Red
    Write-Host "  https://developer.android.com/tools/releases/platform-tools" -ForegroundColor Gray
    exit 1
}

$devices = Invoke-Adb @("devices")
$connected = $devices | Select-String "device$" | Where-Object { $_ -notmatch "List of devices" }
if (-not $connected) {
    Write-Host "No ADB device in 'device' state." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "On the Retroid:" -ForegroundColor Cyan
    Write-Host "  1. Settings -> About -> tap Build number x7 -> Developer options" -ForegroundColor Gray
    Write-Host "  2. Enable USB debugging OR Wireless debugging" -ForegroundColor Gray
    Write-Host "  3. Accept the RSA prompt on the handheld" -ForegroundColor Gray
    Write-Host ""
    Write-Host "USB: connect cable to PC. Wireless: adb pair / adb connect (see Android docs)." -ForegroundColor Gray
    Invoke-Adb @("devices")
    exit 1
}

Write-Host "ADB device connected." -ForegroundColor Green
Write-Host ""

$model = (Invoke-Adb @("shell", "getprop", "ro.product.model") | Out-String).Trim()
$version = (Invoke-Adb @("shell", "getprop", "ro.build.version.release") | Out-String).Trim()
Write-Host "Device: $model (Android $version)" -ForegroundColor White
Write-Host ""

Write-Host "=== Audio policy (excerpt) ===" -ForegroundColor Cyan
$audioPolicy = Invoke-Adb @("shell", "dumpsys", "media.audio_policy")
$audioLines = $audioPolicy | Select-String -Pattern "output|device|HDMI|SPEAKER|USB|AUX|DP|route" -CaseSensitive:$false | Select-Object -First 40
if ($audioLines) {
    $audioLines | ForEach-Object { Write-Host $_.Line -ForegroundColor Gray }
} else {
    Write-Host "(no matching lines; full dump is long — run: adb shell dumpsys media.audio_policy)" -ForegroundColor Gray
}
Write-Host ""

Write-Host "=== Active audio / volume hints ===" -ForegroundColor Cyan
$audioFlinger = Invoke-Adb @("shell", "dumpsys", "audio") | Select-Object -First 80
$audioFlinger | ForEach-Object { Write-Host $_ -ForegroundColor Gray }
Write-Host ""

Write-Host "=== Input devices (gamepads) ===" -ForegroundColor Cyan
$inputs = Invoke-Adb @("shell", "cmd", "input", "list")
if (-not $inputs) {
    $inputs = Invoke-Adb @("shell", "dumpsys", "input") | Select-String "Input Device|Sources|Keyboard|Joystick|Vendor"
}
$inputs | ForEach-Object { Write-Host $_ -ForegroundColor Gray }
Write-Host ""

Write-Host "=== Dock / audio guidance ===" -ForegroundColor Yellow
Write-Host @"
  HDMI video OK but sound from handheld speakers:
    -> Settings -> Handheld Settings -> Connect TV
    -> 'Please select the sound output when connected to DP' -> external / DP
    -> If a USB gamepad is on the dock hub, try Bluetooth for the pad (USB can steal audio route)

  This script cannot switch HDMI audio (no public Retroid/ADB API documented).
  See docs\DOCK-QOL.md for full steps and DockPad / controller options.
"@ -ForegroundColor White
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""