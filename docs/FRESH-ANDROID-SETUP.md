# Fresh Android Emulation Setup

This guide covers setting up Android emulation from scratch on the Retroid Pocket Flip 2, without migrating from ROCKNIX.

## Overview

If you're starting fresh (no existing ROCKNIX library), this guide walks you through:
1. Preparing your microSD card
2. Organizing your ROM collection
3. Installing emulators
4. Setting up ES-DE as your frontend
5. Scraping metadata

## Prerequisites

- Retroid Pocket Flip 2 running Android
- MicroSD card (256GB+ recommended)
- ROM files (legally obtained from games you own)
- PC for initial setup

## Phase 1: Prepare MicroSD Card

### Format as exFAT

If your microSD is new or you want to start fresh:

**Using Windows:**
1. Insert microSD into PC
2. Open Disk Management (`diskmgmt.msc`)
3. Right-click the microSD → Format
4. File system: exFAT
5. Allocation unit size: 128KB (default is fine too)
6. Volume label: GAMES

**Using the script (optional):**
```powershell
.\Format-MicroSD.ps1
```

### Create Folder Structure

Create this structure on your microSD:

```
GAMES (G:\)
├── ROMs\
│   ├── gba\
│   ├── gbc\
│   ├── gb\
│   ├── nes\
│   ├── snes\
│   ├── n64\
│   ├── nds\
│   ├── 3ds\
│   ├── psx\
│   ├── ps2\
│   ├── psp\
│   ├── gc\
│   ├── wii\
│   ├── genesis\
│   ├── dreamcast\
│   └── ... (other systems)
└── RetroArch\
    ├── saves\
    └── states\
```

## Phase 2: Add Your ROMs

### Organize by System

Place ROMs in their corresponding system folders:

| System | Folder | File Types |
|--------|--------|------------|
| Game Boy Advance | `gba/` | .gba, .zip |
| Game Boy / Color | `gb/`, `gbc/` | .gb, .gbc, .zip |
| NES | `nes/` | .nes, .zip |
| SNES | `snes/` | .sfc, .smc, .zip |
| Nintendo 64 | `n64/` | .n64, .z64, .v64 |
| Nintendo DS | `nds/` | .nds |
| Nintendo 3DS | `3ds/` | .3ds, .cia |
| PlayStation 1 | `psx/` | .cue/.bin, .chd, .pbp |
| PlayStation 2 | `ps2/` | .iso, .chd, .cso |
| PSP | `psp/` | .iso, .cso |
| GameCube | `gc/` | .iso, .gcz, .rvz |
| Wii | `wii/` | .iso, .wbfs, .rvz |
| Genesis/Mega Drive | `genesis/` | .md, .gen, .zip |
| Dreamcast | `dreamcast/` | .cdi, .gdi, .chd |

### ROM Format Recommendations

**CHD Format** (Compressed Hunks of Data)
- Best for disc-based games (PS1, PS2, Dreamcast, etc.)
- Significantly smaller than ISO/BIN
- Fast loading on Android
- Convert with `chdman` tool

**ZIP for Cartridge Games**
- GBA, SNES, NES, Genesis work great zipped
- RetroArch can load directly from zip
- Saves storage space

## Phase 3: Install Emulators

### From Google Play Store

Install these directly from Play Store:

| Emulator | For | Link |
|----------|-----|------|
| RetroArch | GBA, SNES, NES, etc. | [Play Store](https://play.google.com/store/apps/details?id=com.retroarch) |
| DuckStation | PlayStation 1 | [Play Store](https://play.google.com/store/apps/details?id=com.github.stenzek.duckstation) |
| PPSSPP | PSP | [Play Store](https://play.google.com/store/apps/details?id=org.ppsspp.ppsspp) |
| Mupen64Plus FZ | Nintendo 64 | [Play Store](https://play.google.com/store/apps/details?id=org.mupen64plusae.v3.fzurita) |
| Dolphin | GameCube/Wii | [Play Store](https://play.google.com/store/apps/details?id=org.dolphinemu.dolphinemu) |
| DraStic | Nintendo DS | [Play Store](https://play.google.com/store/apps/details?id=com.dsemu.drastic) (paid) |

### Sideload APKs

For better performance or missing emulators:

| Emulator | For | Download |
|----------|-----|----------|
| NetherSX2 | PlayStation 2 | [GitHub](https://github.com/Flavor-Labs/nethersx2-patch/releases) |
| Dolphin MMJR | GameCube/Wii | [GitHub](https://github.com/Bankaimaster999/Dolphin-MMJR2/releases) |
| Lime3DS | Nintendo 3DS | [GitHub](https://github.com/Lime3DS/Lime3DS/releases) |

**To sideload:**
1. Enable "Install unknown apps" for your file manager
2. Download the APK
3. Open and install

### Configure Each Emulator

See [EMULATORS.md](EMULATORS.md) for detailed setup instructions for each emulator.

**Quick setup for each:**
1. Add ROM directory (your microSD `ROMs/<system>/` folder)
2. Grant storage permissions
3. Configure controls
4. Set save directory

## Phase 4: Install ES-DE

### Download and Install

1. Download from [es-de.org](https://es-de.org/#Download)
2. Install the APK on your Retroid

### First Launch

1. Grant storage permissions
2. Select ROM directory: `/storage/<SD-UUID>/ROMs/`
3. ES-DE will scan for games

### Configure Emulator Associations

1. Start → Other Settings → Alternative Emulators
2. Set each system to its emulator:

| System | Set To |
|--------|--------|
| gba | RetroArch mGBA |
| snes | RetroArch Snes9x |
| psx | DuckStation |
| ps2 | AetherSX2/NetherSX2 |
| gc | Dolphin |
| wii | Dolphin |
| psp | PPSSPP |
| n64 | Mupen64Plus FZ |
| nds | DraStic |

## Phase 5: Scrape Metadata

Since you're starting fresh, you'll want to scrape artwork and info.

### Using ES-DE's Built-in Scraper

1. Press Start → Scraper
2. Create account at [screenscraper.fr](https://screenscraper.fr/) (free, recommended)
3. Enter credentials in ES-DE scraper settings
4. Select what to scrape:
   - Box art (2D and 3D)
   - Screenshots
   - Videos (optional, uses more space)
   - Game info and descriptions
5. Choose systems to scrape
6. Start scraping

**Tips:**
- Scrape overnight for large collections
- Videos use significant storage (can skip)
- ScreenScraper has rate limits; account helps

### Alternative: Skraper (PC Tool)

For faster scraping from your PC:

1. Download [Skraper](https://www.skraper.net/) (free)
2. Point it at your ROMs folder on microSD
3. Configure output format for EmulationStation
4. Scrape all systems
5. Generates `gamelist.xml` and media folders

## Phase 6: Final Setup

### Test Each System

Launch at least one game from each system to verify:
- Emulator launches correctly
- Controls work
- Performance is acceptable

### Configure Saves

Ensure saves go to your microSD:

**RetroArch:**
- Settings → Directory → Savefile → `/storage/<SD-UUID>/RetroArch/saves/`
- Settings → Directory → Savestate → `/storage/<SD-UUID>/RetroArch/states/`

**Standalone emulators:** Configure save paths in each emulator's settings

### Customize ES-DE

- Install themes (Start → UI Settings → Theme Downloader)
- Configure screensaver
- Set up favorites and collections

## Recommended Settings by System

### PlayStation 2 (NetherSX2)
- Renderer: Vulkan
- Internal Resolution: 1.5x-2x
- Fast Boot: On

### GameCube/Wii (Dolphin MMJR)
- Backend: Vulkan
- Internal Resolution: 2x
- Dual Core: On

### PSP (PPSSPP)
- Backend: Vulkan
- Rendering Resolution: 3x-4x
- Texture Scaling: xBRZ

### N64 (Mupen64Plus FZ)
- Plugin: GlideN64
- Resolution: 2x

## Storage Recommendations

| Collection Size | Recommended Card |
|----------------|------------------|
| Casual (100-200 games) | 128GB |
| Medium (500+ games) | 256GB |
| Large (1000+ games) | 512GB |
| Complete sets | 1TB |

**Space usage estimates:**
- GBA/SNES/NES games: ~50MB average
- PS1 games (CHD): ~300MB average
- PS2 games (CHD): ~1-3GB each
- GameCube games (RVZ): ~500MB-1.5GB each

## Troubleshooting

See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for common issues.

### Quick Fixes

**Games not appearing in ES-DE:**
- Check ROMs are in correct folders
- Rescan ROM directory (Start → Other Settings)

**Emulator won't launch:**
- Verify emulator is installed
- Check storage permissions

**Poor performance:**
- Try Vulkan renderer
- Lower resolution
- Close background apps

## Next Steps

- Explore ES-DE themes
- Set up per-game settings for problematic titles
- Create game collections
- Configure cloud save backup (optional)
