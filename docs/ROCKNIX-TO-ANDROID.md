# ROCKNIX to Android Migration Guide

Complete guide for migrating your game library from ROCKNIX to native Android on the Retroid Pocket Flip 2.

## Overview

This guide walks you through:
1. Backing up your ROCKNIX data (ROMs, saves, scraped metadata)
2. Reformatting your microSD as exFAT
3. Setting up ES-DE and emulators on Android
4. Restoring your game library with all metadata intact

## Architecture

```mermaid
flowchart LR
    subgraph linux [Linux Computer]
        SD[(MicroSD\next4)]
        LocalBackup[~/retroid-backup]
    end
    
    subgraph windows [Windows Computer]
        WinBackup[E:\Flip2-Backup]
        Scripts[PowerShell Scripts]
        FormattedSD[(MicroSD\nexFAT)]
    end
    
    subgraph device [Retroid Pocket Flip 2]
        Android[Android OS]
        ESDE[ES-DE Frontend]
        Emulators[Emulators]
    end
    
    SD -->|"cp -rv"| LocalBackup
    LocalBackup -->|"SCP over SSH"| WinBackup
    WinBackup -->|"Copy-ToMicroSD.ps1"| FormattedSD
    FormattedSD --> Android
    Android --> ESDE
    Android --> Emulators
```

## Multi-Computer Workflow

This process uses two computers:
- **Linux Computer**: Reads the ext4 partition (Windows cannot read ext4 natively)
- **Windows Computer**: Formats microSD as exFAT and runs organization scripts

```mermaid
sequenceDiagram
    participant SD as MicroSD (ext4)
    participant Linux as Linux Computer
    participant Windows as Windows Computer
    participant Retroid as Retroid Flip 2
    
    Note over SD,Linux: Phase 1: Backup
    SD->>Linux: Insert microSD
    Linux->>Linux: cp -rv to ~/retroid-backup
    Linux->>Windows: SCP transfer over SSH
    
    Note over Windows: Phase 2: Format & Copy
    Windows->>Windows: Format microSD as exFAT
    Windows->>Windows: Copy-ToMicroSD.ps1
    
    Note over Windows,Retroid: Phase 3: Setup
    Windows->>Retroid: Insert microSD
    Retroid->>Retroid: Install emulators + ES-DE
```

## Prerequisites

- Windows 10/11 PC for formatting and final setup
- **Linux computer** (or Ubuntu Live USB) for ext4 access
- Your ROCKNIX microSD card
- Backup storage drive or network access between machines
- Retroid Pocket Flip 2 with working Android installation

## Phase 1: Backup ROCKNIX Data

### Understanding the ROCKNIX Partition Layout

Your ROCKNIX microSD has two partitions:
- **Partition 1 (FAT32, ~2GB):** Boot files (KERNEL, SYSTEM, etc.)
- **Partition 2 (ext4, remaining space):** STORAGE - your games, saves, and configs

Windows cannot read ext4 natively. Use a **Linux computer** or **Ubuntu Live USB**.

---

### Option A: Using a Linux Computer (Recommended)

If you have a Linux machine (Ubuntu, Pop!_OS, Fedora, etc.), this is the simplest method.

#### Step 1.1: Connect MicroSD to Linux Machine

1. Insert your ROCKNIX microSD into the Linux computer
2. The ext4 partition should auto-mount (check Files or run `lsblk`)

#### Step 1.2: Copy Files to Local Backup

```bash
# Create backup folder
mkdir -p ~/retroid-backup

# Find your mounted microSD (look for ~475GB partition)
lsblk
# Note the mount path (e.g., /media/username/STORAGE)
```

**Important:** ROCKNIX stores ROMs in `games-internal/roms/`, not `roms/`. Files may show lock icons indicating different ownership - use `sudo` to copy.

```bash
# Set your storage path
STORAGE="/media/$USER/STORAGE"  # Update to your actual mount path

# Copy ROMs and metadata (note: games-internal/roms is the correct path)
sudo cp -rv "$STORAGE/games-internal/roms" ~/retroid-backup/

# Copy save files (ignore errors for folders that don't exist)
sudo cp -rv "$STORAGE/.config/retroarch/saves" ~/retroid-backup/retroarch-saves 2>/dev/null
sudo cp -rv "$STORAGE/.config/retroarch/states" ~/retroid-backup/retroarch-states 2>/dev/null
sudo cp -rv "$STORAGE/.config/aethersx2/memcards" ~/retroid-backup/ps2-memcards 2>/dev/null
sudo cp -rv "$STORAGE/.config/dolphin-emu/GC" ~/retroid-backup/dolphin-gc 2>/dev/null
sudo cp -rv "$STORAGE/.config/dolphin-emu/Wii" ~/retroid-backup/dolphin-wii 2>/dev/null
sudo cp -rv "$STORAGE/.config/ppsspp/PSP/SAVEDATA" ~/retroid-backup/psp-saves 2>/dev/null

# Fix ownership so you can access the copied files
sudo chown -R $USER:$USER ~/retroid-backup/
```

**Note:** Large libraries may take 30+ minutes to copy.

#### Step 1.3: Transfer to Windows via SCP

**On Linux - Enable SSH server:**
```bash
# Check if SSH is running
systemctl status ssh

# If SSH is not installed/running:
sudo apt install openssh-server
sudo systemctl enable ssh
sudo systemctl start ssh

# Get your Linux IP address
hostname -I
```

**On Windows - Pull files from Linux (recommended):**

This direction is more reliable as Windows firewall often blocks incoming SSH.

```powershell
# From Windows PowerShell, pull from Linux:
scp -r USERNAME@LINUX-IP:~/retroid-backup/* E:\Flip2-Backup\
```

Replace `USERNAME` with your Linux username and `LINUX-IP` with the IP from `hostname -I`.

**If transfer is interrupted** (e.g., computer sleeps), use `rsync` to resume without re-copying:
```powershell
# Via WSL on Windows:
wsl rsync -avz --progress USERNAME@LINUX-IP:~/retroid-backup/ /mnt/e/Flip2-Backup/
```

**Alternative: Push from Linux to Windows**

Requires enabling SSH on Windows first:
```powershell
# Run in Admin PowerShell on Windows:
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Start-Service sshd
Set-Service -Name sshd -StartupType Automatic
New-NetFirewallRule -Name sshd -DisplayName 'OpenSSH Server' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22
```

Then from Linux:
```bash
# Get Windows IP first (run ipconfig on Windows)
scp -r ~/retroid-backup/* WINUSER@WINDOWS-IP:/e/Flip2-Backup/
```

**Alternative: Use a shared/external drive**
- Copy `~/retroid-backup/` to an exFAT-formatted USB drive
- Move USB drive to Windows machine
- Copy to `E:\Flip2-Backup\`

---

### Option B: Using Ubuntu Live USB

If you don't have a Linux computer, boot Ubuntu from USB on your Windows PC.

#### Step 1.1: Create Ubuntu Live USB

1. **Download Ubuntu Desktop** from https://ubuntu.com/download/desktop
2. **Download Rufus** from https://rufus.ie ([GitHub](https://github.com/pbatard/rufus))
3. **Create bootable USB:**
   - Insert USB drive (8GB+ required, will be erased)
   - Run Rufus → Select USB → Select Ubuntu ISO → START

#### Step 1.2: Boot into Ubuntu

1. Insert ROCKNIX microSD into PC card reader
2. Restart with Ubuntu USB inserted
3. Press F12/F2/Esc/Del during startup for boot menu
4. Select USB drive → Choose **"Try Ubuntu"**

#### Step 1.3: Copy Files in Ubuntu

1. Open **Files** (file manager)
2. Click ext4 partition (~475GB) in sidebar to mount
3. Click backup drive in sidebar to mount
4. Press **Ctrl+H** to show hidden files
5. Copy folders:

**Important:** ROCKNIX stores ROMs in `games-internal/roms/`, not `roms/`.

| From ext4 partition | To backup drive |
|---------------------|-----------------|
| `games-internal/roms/` | `Flip2-Backup/roms/` |
| `.config/retroarch/saves/` | `Flip2-Backup/retroarch-saves/` |
| `.config/retroarch/states/` | `Flip2-Backup/retroarch-states/` |
| `.config/aethersx2/memcards/` | `Flip2-Backup/ps2-memcards/` |
| `.config/dolphin-emu/GC/` | `Flip2-Backup/dolphin-gc/` |
| `.config/dolphin-emu/Wii/` | `Flip2-Backup/dolphin-wii/` |
| `.config/ppsspp/PSP/SAVEDATA/` | `Flip2-Backup/psp-saves/` |

#### Step 1.4: Reboot to Windows

1. Right-click drives → Eject
2. Restart → Remove Ubuntu USB
3. PC boots back to Windows

---

### Verify Backup

Your backup folder should contain:
```
Flip2-Backup/
├── roms/
│   ├── gba/
│   │   ├── gamelist.xml
│   │   ├── images/
│   │   └── *.gba
│   ├── snes/
│   └── ...
├── retroarch-saves/
├── retroarch-states/
├── ps2-memcards/
├── dolphin-gc/
├── dolphin-wii/
└── psp-saves/
```

### What Gets Backed Up

| Data | Location | Description |
|------|----------|-------------|
| ROMs | `/roms/` | Game files for all systems |
| Metadata | `/roms/<system>/gamelist.xml` | Game info, descriptions, play counts |
| Box Art | `/roms/<system>/images/` | Screenshots, box art, title screens |
| Videos | `/roms/<system>/videos/` | Preview videos |
| Manuals | `/roms/<system>/manuals/` | PDF manuals |
| RetroArch Saves | `/.config/retroarch/saves/` | In-game saves for RetroArch cores |
| RetroArch States | `/.config/retroarch/states/` | Save states |
| PS2 Memory Cards | `/.config/aethersx2/memcards/` | PS2 saves |
| GameCube Saves | `/.config/dolphin-emu/GC/` | GC memory card data |
| Wii Saves | `/.config/dolphin-emu/Wii/` | Wii NAND saves |
| PSP Saves | `/.config/ppsspp/PSP/SAVEDATA/` | PSP saves |

## Phase 2: Pre-Copy Cleanup (Optional)

### Remove Numeric Prefixes from ROM Filenames

Some ROM sets have numeric prefixes like `001 Super Mario Bros.nes` or `42 Zelda.sfc`. These can interfere with ES-DE's scraper matching.

**Check for prefixed files:**
```powershell
# Count files matching the pattern "## " or "### " at start
Get-ChildItem -Path "E:\Flip2-Backup\roms" -Recurse -File | 
    Where-Object { $_.Name -match '^\d{2,3} (?!-)' } | 
    Measure-Object
```

**Remove prefixes:**
```powershell
Get-ChildItem -Path "E:\Flip2-Backup\roms" -Recurse -File | 
    Where-Object { $_.Name -match '^\d{2,3} (?!-)' } | 
    ForEach-Object {
        $newName = $_.Name -replace '^\d{2,3} ', ''
        Rename-Item -Path $_.FullName -NewName $newName
    }
```

The pattern `^\d{2,3} (?!-)` matches 2-3 digit prefixes but excludes files like `1942 - The Pacific Air War.zip` where the number is part of the title.

### Check for Missing ROMs

If you have another ROM backup (e.g., zip files), compare collections:

```bash
cd /path/to/retroid-utils/scripts/linux
./compare-backups.sh /mnt/e/ROM-Backups /mnt/e/Flip2-Backup/roms
```

This shows any ROMs in your backup that aren't on the microSD.

## Phase 3: Format MicroSD as exFAT

**WARNING: This erases all data on the microSD. Ensure your backup is complete!**

### Step 3.1: Run Format Script

```powershell
.\Format-MicroSD.ps1
```

The script will:
1. List available removable drives
2. Show current partition layout
3. Ask for confirmation (`<disk#> CONFIRM`)
4. Format as exFAT with 128KB allocation units
5. Label the drive "GAMES"

### Why exFAT?

- **Android Compatible:** Native read/write support
- **Windows Compatible:** No special drivers needed
- **Large File Support:** Files over 4GB (needed for PS2/GC ISOs)
- **Single Partition:** Simpler management

## Phase 4: Copy Library to MicroSD

### Step 4.1: Run Copy Script

```powershell
.\Copy-ToMicroSD.ps1 -Source "E:\Flip2-Backup" -Destination "G:\" -ExcludeSystems @("xbox")
```

Adjust the drive letter (`G:`) to match your formatted microSD.

### What Gets Copied

The script creates this structure on your microSD:

```
G:\ (GAMES)
├── ROMs\
│   ├── gba\
│   │   ├── gamelist.xml
│   │   ├── images\
│   │   ├── videos\
│   │   ├── manuals\
│   │   └── *.gba
│   ├── snes\
│   ├── psx\
│   ├── ps2\
│   └── ... (all systems except xbox)
├── RetroArch\
│   ├── saves\
│   └── states\
└── Saves\
    ├── PS2\
    ├── GameCube\
    ├── Wii\
    ├── PSP\
    └── N64\
```

### Step 4.2: Safely Eject

Use Windows "Safely Remove Hardware" before removing the microSD.

## Phase 5: Install Emulators on Android

Insert the microSD into your Retroid Pocket Flip 2 and install emulators.

### From Google Play Store
- RetroArch
- DuckStation
- PPSSPP
- Mupen64Plus FZ
- Dolphin (official)
- DraStic (paid)

### Sideload APKs
- NetherSX2 (PS2)
- Dolphin MMJR (better GameCube/Wii performance)
- Lime3DS (3DS)

See [EMULATORS.md](EMULATORS.md) for download links and configuration.

## Phase 6: Install and Configure ES-DE

### Step 6.1: Install ES-DE

Download from [es-de.org](https://es-de.org) and install the APK.

### Step 6.2: First Launch

1. Grant storage permissions when prompted
2. Select your ROM directory: `/storage/<SD-UUID>/ROMs/`
3. ES-DE scans and loads your games

### Step 6.3: Verify Metadata

Your scraped metadata should appear automatically:
- Browse to any system
- Confirm box art, videos display
- Check game descriptions load

### Step 6.4: Configure Emulators

Set per-system emulator associations:
1. Start → Other Settings → Alternative Emulators
2. Set preferred emulator for each system

See [ES-DE-SETUP.md](ES-DE-SETUP.md) for detailed configuration.

## Phase 7: Import Saves

### RetroArch Saves
1. Open RetroArch
2. Settings → Directory → Savefile → `/storage/<SD-UUID>/RetroArch/saves/`
3. Settings → Directory → Savestate → `/storage/<SD-UUID>/RetroArch/states/`

### Standalone Emulator Saves

Each emulator needs saves imported separately:

**NetherSX2 (PS2):**
- Settings → Memory Card → Browse to `Saves/PS2/`
- Select your memory card files

**Dolphin (GameCube):**
- May need to copy files to Dolphin's internal storage
- Or configure custom memory card path

**PPSSPP (PSP):**
- Copy contents of `Saves/PSP/` to PPSSPP's `PSP/SAVEDATA/` folder

See [EMULATORS.md](EMULATORS.md) for emulator-specific save import instructions.

## Phase 8: Configure Boot (Optional)

After migration, OpenABL may still show on boot. To streamline:

1. Hold Power + Volume Down at boot
2. Select Android as default
3. Device will auto-boot Android on future power-ons

See [OPENABL.md](OPENABL.md) for details.

## Troubleshooting

### SCP transfer fails or times out
- Pull from Windows (`scp user@linux:/path E:\`) is more reliable than pushing from Linux
- If Windows firewall blocks SSH: Add rule or use exFAT USB drive as intermediary
- If transfer interrupts, use `rsync -avz --progress` to resume without re-copying
- Check Linux IP with `hostname -I`, Windows with `ipconfig`

### ext4 partition not mounting on Linux
- Run `lsblk` to identify device
- Try manual mount: `sudo mount /dev/sdc2 /mnt/storage`
- Check dmesg for errors: `dmesg | tail`

### Games don't appear in ES-DE
- Verify ROMs are in correct system folders
- Check file extensions match expected formats
- Rescan ROM directory in ES-DE settings

### Metadata/artwork missing
- Ensure `gamelist.xml` exists in each system folder
- Check image paths in gamelist.xml are relative (not absolute)
- Filenames must match exactly

### Saves not working
- Verify save files are in correct location
- Check emulator's save directory settings
- Some emulators use different save formats

### Performance issues on Android
- Try Vulkan renderer in emulators
- Lower internal resolution
- Close background apps
- Some games may require specific settings

## Summary Checklist

- [ ] Copy ROCKNIX data from ext4 partition using Linux PC or Ubuntu Live USB
- [ ] Transfer backup to Windows via SCP (or exFAT USB drive)
- [ ] Verify backup contains ROMs, saves, and metadata
- [ ] (Optional) Remove numeric prefixes from ROM filenames
- [ ] Format microSD as exFAT (via `Format-MicroSD.ps1` or Disk Management)
- [ ] Copy library with `Copy-ToMicroSD.ps1`
- [ ] Install emulators on Android (see EMULATORS.md)
- [ ] Install and configure ES-DE (see ES-DE-SETUP.md)
- [ ] Import saves to each emulator
- [ ] Test games across different systems
- [ ] (Optional) Configure OpenABL boot priority

## Need Help?

- Check [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for common issues
- Join the Retroid Discord community
- ES-DE issues: [ES-DE GitLab](https://gitlab.com/es-de/emulationstation-de)
