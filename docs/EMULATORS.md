# Emulators for Retroid Pocket Flip 2

This guide covers recommended emulators for the Retroid Pocket Flip 2 (Snapdragon 865).

## What You Need to Install

### Already Installed (Pre-loaded or Play Store)
Most Retroid devices come with these pre-installed:
- ✅ **RetroArch** - Multi-system (NES, SNES, GBA, Genesis, etc.)
- ✅ **DuckStation** - PlayStation 1
- ✅ **PPSSPP** - PlayStation Portable
- ✅ **Dolphin** - GameCube/Wii

### Need to Install from Play Store
| Emulator | System | Play Store Link |
|----------|--------|-----------------|
| **Mupen64Plus FZ** | Nintendo 64 | [Play Store](https://play.google.com/store/apps/details?id=org.mupen64plusae.v3.fzurita) |
| **DraStic** | Nintendo DS | [Play Store](https://play.google.com/store/apps/details?id=com.dsemu.drastic) (~$5, paid) |

### Need to Sideload (APK Download)
These are not on Play Store - download the APK and install manually:

| Emulator | System | Download |
|----------|--------|----------|
| **NetherSX2** | PlayStation 2 | [GitHub Releases](https://github.com/Flavor-Labs/nethersx2-patch/releases) |
| **Lime3DS** | Nintendo 3DS | [GitHub Releases](https://github.com/Lime3DS/Lime3DS/releases) |

**To sideload:**
1. Download the `.apk` file in Chrome on your Retroid
2. When prompted, enable **"Install unknown apps"** for Chrome
3. Tap the downloaded file → **Install**

---

## Quick Reference

| System | Recommended Emulator | Install Method | Performance |
|--------|---------------------|----------------|-------------|
| GBA/SNES/NES/Genesis | RetroArch | Play Store | Excellent |
| PlayStation 1 | DuckStation | Play Store | Excellent |
| PlayStation 2 | NetherSX2 | Sideload APK | Good-Great |
| GameCube | Dolphin MMJR | Sideload APK | Good |
| Wii | Dolphin MMJR | Sideload APK | Varies |
| PSP | PPSSPP | Play Store | Excellent |
| Nintendo 64 | Mupen64Plus FZ | Play Store | Good |
| Nintendo DS | DraStic | Play Store (Paid) | Excellent |
| Nintendo 3DS | Lime3DS | Sideload APK | Varies |

## Detailed Setup

### RetroArch (Multi-System)

**Best for:** GBA, SNES, NES, Genesis/Mega Drive, GB/GBC, Master System, Game Gear, TurboGrafx-16, Atari systems, arcade (FBNeo)

**Install:** [Google Play Store](https://play.google.com/store/apps/details?id=com.retroarch)

**Configuration:**
1. Settings → Directory → File Browser → Set to `/storage/<SD-UUID>/ROMs/`
2. Settings → Directory → Savefile → Set to `/storage/<SD-UUID>/RetroArch/saves/`
3. Settings → Directory → Savestate → Set to `/storage/<SD-UUID>/RetroArch/states/`
4. Settings → Core → Download cores for systems you need

**Recommended Cores:**
- GBA: mGBA
- SNES: Snes9x (or bsnes for accuracy)
- NES: Mesen
- Genesis: Genesis Plus GX
- GB/GBC: Gambatte
- Arcade: FinalBurn Neo

---

### DuckStation (PlayStation 1)

**Best for:** PS1 games with enhanced graphics

**Install:** [Google Play Store](https://play.google.com/store/apps/details?id=com.github.stenzek.duckstation)

**Configuration:**
1. Settings → Game List → Add game directory → `/storage/<SD-UUID>/ROMs/psx/`
2. Settings → Memory Cards → Configure memory card paths
3. Graphics → Internal Resolution → 2x or 3x (Flip 2 handles this well)
4. Graphics → Texture Filtering → xBR (optional, smooths textures)

**Save Location:** Internal storage by default, can be configured

---

### NetherSX2 (PlayStation 2)

**Best for:** PS2 games (community continuation of AetherSX2)

**Install:** Sideload APK from [GitHub](https://github.com/Flavor-Labs/nethersx2-patch/releases)

**Configuration:**
1. Settings → Game Directories → Add `/storage/<SD-UUID>/ROMs/ps2/`
2. Settings → Memory Card → Point to your backed-up memory cards
3. Graphics → Renderer → Vulkan (better performance)
4. Graphics → Internal Resolution → 1.5x or 2x
5. System → Fast Boot → Enable (skips PS2 logo)

**Importing Saves:**
- Copy memory card files from `Saves/PS2/` on your microSD
- Import via Settings → Memory Card → Browse

**Performance Tips:**
- Use CHD format for ISOs (smaller, faster loading)
- Enable "Instant VU1" for better performance on some games
- Disable "Accurate Date" if experiencing slowdowns

---

### Dolphin / Dolphin MMJR (GameCube/Wii)

**Best for:** GameCube and Wii games

**Install:** 
- Official: [Google Play Store](https://play.google.com/store/apps/details?id=org.dolphinemu.dolphinemu)
- MMJR (better performance): [GitHub](https://github.com/Bankaimaster999/Dolphin-MMJR2/releases)

**Configuration:**
1. Add game folder → `/storage/<SD-UUID>/ROMs/gc/` and `/storage/<SD-UUID>/ROMs/wii/`
2. Config → General → Enable Dual Core
3. Graphics → Enhancements → Internal Resolution → 2x
4. Graphics → Backend → Vulkan

**GameCube Save Import:**
- Copy memory card files from `Saves/GameCube/`
- Place in Dolphin's GC folder or import via Memory Card Manager

**Wii Save Import:**
- Copy NAND backup from `Saves/Wii/`
- May need to use Dolphin's NAND management tools

**Performance Tips:**
- MMJR version typically performs better on Android
- Some games require specific settings (check Dolphin wiki)
- Disable "Store EFB Copies to Texture Only" if seeing graphical issues

---

### PPSSPP (PlayStation Portable)

**Best for:** PSP games with enhanced graphics

**Install:** [Google Play Store](https://play.google.com/store/apps/details?id=org.ppsspp.ppsspp)

**Configuration:**
1. Settings → System → Game Directories → Add `/storage/<SD-UUID>/ROMs/psp/`
2. Graphics → Rendering Resolution → 3x or 4x
3. Graphics → Backend → Vulkan
4. Graphics → Texture Scaling → xBRZ (optional)

**Save Import:**
- Copy SAVEDATA folder contents from `Saves/PSP/`
- Place in PPSSPP's PSP/SAVEDATA directory

---

### Mupen64Plus FZ (Nintendo 64)

**Best for:** N64 games with plugin flexibility

**Install:** [Google Play Store](https://play.google.com/store/apps/details?id=org.mupen64plusae.v3.fzurita)

**Configuration:**
1. Manage ROM Files → Add `/storage/<SD-UUID>/ROMs/n64/`
2. Profiles → Emulation → GlideN64 (best compatibility)
3. Display → Resolution → 2x or 3x

**Performance Tips:**
- ParaLLEl RDP plugin offers more accuracy but may be slower
- Some games work better with specific plugins

---

### DraStic (Nintendo DS)

**Best for:** DS games (paid, but best performance)

**Install:** [Google Play Store](https://play.google.com/store/apps/details?id=com.dsemu.drastic) (Paid)

**Configuration:**
1. Menu → Change Options → Edit Game Folders → Add `/storage/<SD-UUID>/ROMs/nds/`
2. Options → External Controller → Configure your controls
3. Video → High-Resolution 3D → Enable

**Free Alternative:** melonDS (via RetroArch or standalone)

---

### Lime3DS (Nintendo 3DS)

**Best for:** 3DS games

**Install:** Sideload APK from [GitHub](https://github.com/Lime3DS/Lime3DS/releases)

**Configuration:**
1. Add game directory → `/storage/<SD-UUID>/ROMs/3ds/`
2. Graphics → Internal Resolution → 2x
3. Graphics → Backend → Vulkan

**Notes:**
- 3DS emulation is demanding; not all games run full speed
- Decrypted ROMs required (.3ds, .cia)
- Some games may require specific settings

---

## ES-DE Emulator Configuration

When using ES-DE as your frontend, configure emulator associations:

1. Open ES-DE Settings
2. Navigate to "Other Settings" → "Alternative Emulators"
3. Set per-system:
   - ps2 → NetherSX2
   - gc → Dolphin MMJR
   - wii → Dolphin MMJR
   - psp → PPSSPP
   - n64 → Mupen64Plus FZ
   - nds → DraStic
   - 3ds → Lime3DS

## Downloading APKs

For emulators not on the Play Store, download APKs from these trusted sources:

| Emulator | Source |
|----------|--------|
| NetherSX2 | https://github.com/Flavor-Labs/nethersx2-patch/releases |
| Dolphin MMJR | https://github.com/Bankaimaster999/Dolphin-MMJR2/releases |
| Lime3DS | https://github.com/Lime3DS/Lime3DS/releases |
| RetroArch (APK) | https://buildbot.libretro.com/stable/ |

## Sideloading APKs

1. Enable "Install unknown apps" for your file manager in Android Settings
2. Download the APK to your device
3. Open the APK file and tap "Install"
4. Grant any requested permissions

## Troubleshooting

### Games won't launch from ES-DE
- Verify the emulator is installed
- Check emulator association in ES-DE settings
- Ensure the emulator has storage permissions

### Poor performance
- Close background apps
- Try Vulkan renderer if available
- Lower internal resolution
- Check emulator-specific settings

### Saves not loading
- Verify save files are in the correct location
- Check the emulator's save directory settings
- Some emulators use different save formats
