# retroid-utils

Automation scripts and documentation for Retroid Pocket Flip 2 Android emulation setup.

## Overview

This repository provides PowerShell and bash scripts to automate the migration from ROCKNIX to native Android emulation, along with comprehensive documentation for setting up ES-DE, emulators, and managing ROM libraries.

**Target Device:** Retroid Pocket Flip 2 (Qualcomm Snapdragon 865 / SM8250)

## Features

- **Automated Backup**: Extract ROMs, saves, metadata, and artwork from ROCKNIX ext4 partitions using a Linux computer or Ubuntu Live USB
- **ROM Library Management**: Compare and merge ROM collections, organize folder structures, clean up filenames
- **MicroSD Formatting**: Safely reformat microSD as exFAT for Android/Windows compatibility
- **Emulator Documentation**: Download links, versions, and configuration guides for all major emulators
- **ES-DE Setup**: Complete guide for EmulationStation Desktop Edition on Android

## Quick Start

### Prerequisites

- Windows 10/11 PC
- PowerShell 5.1+ (included with Windows)
- USB drive (8GB+) for Ubuntu Live USB
- A ROCKNIX-formatted microSD card with your game library
- Backup storage drive (e.g., external HDD)

### 1. Backup ROCKNIX Data

The ROCKNIX storage partition uses ext4 (Linux filesystem). Windows cannot read ext4 natively.

```mermaid
flowchart LR
    SD[(MicroSD ext4)] -->|"sudo cp -rv"| Linux[Linux PC\n~/retroid-backup]
    Linux -->|"SCP over SSH"| Windows[Windows PC\nE:\Flip2-Backup]
    Windows -->|"Copy-ToMicroSD.ps1"| SDnew[(MicroSD exFAT)]
```

**Option A: Use a Linux computer (recommended)**
```bash
# On Linux machine with microSD inserted
mkdir -p ~/retroid-backup

# Note: ROCKNIX uses games-internal/roms, not roms
# Use sudo for locked files
sudo cp -rv /media/$USER/STORAGE/games-internal/roms ~/retroid-backup/
sudo cp -rv /media/$USER/STORAGE/.config/retroarch/saves ~/retroid-backup/retroarch-saves 2>/dev/null
sudo cp -rv /media/$USER/STORAGE/.config/aethersx2/memcards ~/retroid-backup/ps2-memcards 2>/dev/null
# ... (see docs for full list)

# Fix ownership
sudo chown -R $USER:$USER ~/retroid-backup/
```

**Transfer to Windows (from Windows PowerShell - most reliable):**
```powershell
scp -r USERNAME@LINUX-IP:~/retroid-backup/* E:\Flip2-Backup\
```

**Option B: Boot Ubuntu from USB** on your Windows PC

See [ROCKNIX-TO-ANDROID.md](docs/ROCKNIX-TO-ANDROID.md) for detailed steps.

### 2. Format MicroSD as exFAT

```powershell
.\Format-MicroSD.ps1
```

### 3. Copy Library to MicroSD

```powershell
.\Copy-ToMicroSD.ps1 -Source "E:\Flip2-Backup" -Destination "G:\" -ExcludeSystems @("xbox")
```

### 4. Set Up Android

Follow the guides in `/docs`:
- [EMULATORS.md](docs/EMULATORS.md) - Install and configure emulators
- [CONTROLLER-SETUP.md](docs/CONTROLLER-SETUP.md) - Disable touch overlays, configure physical controls
- [SAVE-IMPORT.md](docs/SAVE-IMPORT.md) - Import your ROCKNIX saves to each emulator
- [PERIODIC-SAVE-BACKUP.md](docs/PERIODIC-SAVE-BACKUP.md) - Back up saves from the Android microSD to your PC
- [DOCK-QOL.md](docs/DOCK-QOL.md) - Dock checklist: HDMI audio on TV + external controllers as Player 1
- [DOCKED-CONTROLLERS.md](docs/DOCKED-CONTROLLERS.md) - Per-emulator controller mapping when docked
- [MANTIS-CONTROLLER.md](docs/MANTIS-CONTROLLER.md) - Retro Fighters Mantis pairing on Retroid (+ Mantis app appendix)
- [ES-DE-SETUP.md](docs/ES-DE-SETUP.md) - Set up ES-DE/Daijishō frontend
- [OPENABL.md](docs/OPENABL.md) - Configure boot options

## Repository Structure

```
retroid-utils/
├── scripts/
│   ├── windows/
│   │   ├── Mount-Ext4Partition.ps1     # Ubuntu Live USB instructions
│   │   ├── Backup-RocknixStorage.ps1   # Backup verification & guidance
│   │   ├── Format-MicroSD.ps1          # Format SD as exFAT
│   │   ├── Copy-ToMicroSD.ps1          # Copy library to SD
│   │   ├── Find-SaveFiles.ps1          # Scan and report save file locations
│   │   ├── Backup-RetroidSaves.ps1     # Back up saves from Android microSD to PC
│   │   └── Test-RetroidDockConnection.ps1  # ADB dock audio/gamepad diagnostics
│   └── linux/
│       ├── backup-storage.sh           # Backup commands for Linux
│       ├── organize-roms.sh            # ROM organization helper
│       └── compare-backups.sh          # Find missing ROMs
├── configs/
│   └── es-de/                          # ES-DE configuration examples
├── docs/
│   ├── ROCKNIX-TO-ANDROID.md           # Migration guide
│   ├── EMULATORS.md                    # Emulator download/config
│   ├── CONTROLLER-SETUP.md             # Disable touch overlays
│   ├── DOCK-QOL.md                     # Dock HDMI audio + controller strategy
│   ├── DOCKED-CONTROLLERS.md           # Per-emulator docked controller setup
│   ├── MANTIS-CONTROLLER.md            # Retro Fighters Mantis controller pairing
│   ├── SAVE-IMPORT.md                  # Import saves to emulators
│   ├── PERIODIC-SAVE-BACKUP.md         # Android microSD save backups
│   ├── ES-DE-SETUP.md                  # ES-DE/Daijishō configuration
│   ├── OPENABL.md                      # Boot configuration
│   └── TROUBLESHOOTING.md              # Common issues
└── versions.json                       # Tracked emulator versions
```

## Scripts

### Windows (PowerShell)

| Script | Description |
|--------|-------------|
| `Mount-Ext4Partition.ps1` | Displays Ubuntu Live USB instructions for ext4 access |
| `Backup-RocknixStorage.ps1` | Verifies backup contents and provides guidance |
| `Format-MicroSD.ps1` | Formats microSD as exFAT with safety confirmation |
| `Copy-ToMicroSD.ps1` | Copies organized library to microSD, excluding specified systems |
| `Find-SaveFiles.ps1` | Scans for save files and prints summary with import instructions |
| `Backup-RetroidSaves.ps1` | Inventories ROM systems and backs up saves from the Android microSD |
| `Test-RetroidDockConnection.ps1` | Read-only ADB report for dock audio routing and gamepads |

### Linux (Bash)

| Script | Description |
|--------|-------------|
| `backup-storage.sh` | Performs the actual file copy operations |
| `compare-backups.sh` | Compares two ROM directories to find missing titles |
| `organize-roms.sh` | Organizes ROMs into ES-DE-compatible folder structure |

## Supported Emulators

| System | Emulator | Source |
|--------|----------|--------|
| Multi-system | RetroArch | Play Store |
| PS1 | DuckStation | Play Store |
| PS2 | NetherSX2 | GitHub APK |
| GameCube/Wii | Dolphin / MMJR | Play Store / GitHub |
| PSP | PPSSPP | Play Store |
| N64 | Mupen64Plus FZ | Play Store |
| NDS | DraStic | Play Store |
| 3DS | Lime3DS | GitHub APK |

See [EMULATORS.md](docs/EMULATORS.md) for download links and configuration details.

## Contributing

Contributions are welcome! Please feel free to submit issues and pull requests.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [ROCKNIX](https://github.com/ROCKNIX/distribution) - The custom firmware this migrates from
- [ES-DE](https://es-de.org/) - EmulationStation Desktop Edition
- The Retroid and emulation communities
