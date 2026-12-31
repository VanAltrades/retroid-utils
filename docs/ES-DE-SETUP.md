# Frontend Setup Guide (Daijishō / ES-DE)

A frontend provides a unified interface for browsing and launching games across multiple emulators.

## Which Frontend?

| Frontend | Cost | Availability | ROCKNIX Metadata |
|----------|------|--------------|------------------|
| **Daijishō** | Free | Play Store | ✅ Can import gamelist.xml |
| **ES-DE** | ~$6/month | Patreon only | ✅ Native support |

**Recommendation:** Use **Daijishō** - it's free, available on Play Store, and works great with ROCKNIX libraries.

---

# Daijishō Setup (Recommended)

## Installation

1. Open **Google Play Store** on your Retroid
2. Search for **"Daijishō"**
3. Install the app

## First Launch Configuration

### 1. Add Platforms

1. Open Daijishō
2. Tap **☰ menu** (hamburger icon, top-left)
3. Tap **"Platforms"**
4. You'll see a list of ~122 consoles
5. **Check the boxes** for systems you have ROMs for:
   - ✅ Nintendo Entertainment System
   - ✅ Super Nintendo
   - ✅ Game Boy Advance
   - ✅ PlayStation
   - ✅ PlayStation 2
   - ✅ Nintendo 64
   - ✅ PlayStation Portable
   - ✅ GameCube
   - ✅ (etc.)
6. Tap **Save** or **Done**

### 2. Configure ROM Paths for Each Platform

For each platform you added:

1. Tap on the platform (e.g., "Game Boy Advance")
2. Tap the **gear icon** or **Settings**
3. Find **"Files path"** or **"ROM directory"**
4. Navigate to: **SD Card → roms → gba** (folder name matches system)
5. Select the folder and confirm

Repeat for each platform.

### 3. Set Emulator for Each Platform

For each platform:

1. Tap platform → **Settings** (gear icon)
2. Find **"Player"** or **"Launch with"** or **"Emulator"**
3. Select the correct app:

| Platform | Set Emulator To |
|----------|-----------------|
| NES, SNES, GBA, Genesis, GB/GBC | **RetroArch** |
| PlayStation | **DuckStation** |
| PlayStation 2 | **NetherSX2** (must install first) |
| PlayStation Portable | **PPSSPP** |
| Nintendo 64 | **Mupen64Plus FZ** (must install first) |
| GameCube | **Dolphin** or **Dolphin MMJR** |
| Wii | **Dolphin** or **Dolphin MMJR** |
| Nintendo DS | **DraStic** (must install first) |

### 4. Import Existing Artwork (Optional)

If your ROCKNIX library has scraped artwork:

1. Platform Settings → **"Sync media"** or **"Import artwork"**
2. Point to the `images/` folder inside each system folder
3. Daijishō should detect box art and screenshots

**Note:** Daijishō can read ES-DE/EmulationStation `gamelist.xml` files in some versions. Check for an import option.

## Daijishō Tips

- **Swipe right** on home screen to access settings
- **Long press** a game for options
- **Themes:** Settings → Appearance → Theme
- **Grid vs List:** Settings → Appearance → Layout

---

# ES-DE Setup (Paid Alternative)

**Note:** ES-DE for Android is only available through Patreon subscription (~$6/month). If you want free, use Daijishō above.

## Why ES-DE?

- **Unified Interface:** Browse all your games in one place
- **Metadata Support:** Box art, screenshots, videos, descriptions
- **ROCKNIX Compatible:** Uses the same `gamelist.xml` and media folder structure
- **Theme Support:** Customizable themes for different looks
- **Easy Configuration:** Per-system emulator selection

## Installation

### Download
Get the Android APK through [ES-DE Patreon](https://www.patreon.com/es_de)

### Install
1. Download the APK to your Retroid Pocket Flip 2
2. Open the APK file (may need to enable "Install unknown apps")
3. Tap "Install"

## First Launch Configuration

### 1. Grant Permissions
When ES-DE first launches, it will request storage permissions:
- Allow access to your microSD card
- This is required to read your ROM files

### 2. Set ROM Directory
ES-DE will prompt you to select your ROM directory:
1. Navigate to your microSD card
2. Select the `ROMs` folder (e.g., `/storage/XXXX-XXXX/ROMs/`)
3. ES-DE will scan for games

### 3. Automatic Metadata Detection
If you migrated from ROCKNIX, ES-DE automatically detects:
- `gamelist.xml` files in each system folder
- Images in `images/` subfolders
- Videos in `videos/` subfolders
- Manuals in `manuals/` subfolders

Your existing scraped metadata should appear immediately!

## Folder Structure

ES-DE expects this structure (compatible with ROCKNIX):

```
ROMs/
├── gba/
│   ├── gamelist.xml
│   ├── images/
│   │   ├── Game Name-boxart.png
│   │   ├── Game Name-screenshot.png
│   │   └── Game Name-titlescreen.png
│   ├── videos/
│   │   └── Game Name.mp4
│   ├── manuals/
│   │   └── Game Name.pdf
│   └── Game Name.gba
├── snes/
│   ├── gamelist.xml
│   ├── images/
│   └── ...
└── ...
```

## Emulator Configuration

### Setting Default Emulators

1. Open ES-DE
2. Press Start → "Other Settings"
3. Select "Alternative Emulators"
4. For each system, choose your preferred emulator:

| System | Recommended Setting |
|--------|---------------------|
| gba | RetroArch mGBA |
| snes | RetroArch Snes9x |
| psx | DuckStation (Standalone) |
| ps2 | AetherSX2 (Standalone) |
| gc | Dolphin (Standalone) |
| wii | Dolphin (Standalone) |
| psp | PPSSPP (Standalone) |
| n64 | Mupen64Plus FZ (Standalone) |
| nds | DraStic (Standalone) |
| 3ds | Citra (Standalone) |

### Per-Game Emulator Override

For specific games that work better with a different emulator:
1. Highlight the game
2. Press Select → "Edit This Game's Metadata"
3. Scroll to "Alternative Emulator"
4. Choose the emulator for this specific game

## Scraping (If Needed)

If you're missing metadata or setting up fresh:

### Built-in Scraper
1. Press Start → "Scraper"
2. Choose scraper source (ScreenScraper recommended)
3. Configure what to scrape:
   - Box art (front/back)
   - Screenshots
   - Videos
   - Descriptions
4. Start scraping

### ScreenScraper Account
For best results, create a free account at [screenscraper.fr](https://screenscraper.fr/):
- Higher rate limits
- Better match accuracy
- Required for some media types

## Themes

### Installing Themes
1. Press Start → "UI Settings" → "Theme Downloader"
2. Browse available themes
3. Select a theme to download
4. Apply via "UI Settings" → "Theme"

### Recommended Themes
- **Art Book Next** - Clean, modern look
- **Carbon** - Dark, minimal interface
- **Slate** - Sleek grid-based layout
- **Epic Noir** - Cinematic presentation

## Tips & Tricks

### Quick Navigation
- **L/R Triggers:** Jump between letters
- **L2/R2:** Jump between systems
- **Select:** Game options menu
- **Start:** Main menu

### Favorites
- Press **Y** on a game to toggle favorite
- Access favorites from the main menu

### Collections
Create custom game collections:
1. Start → "Game Collection Settings"
2. Create custom collection
3. Add games by pressing **Y** while highlighting them

### Random Game
- Start → "Other Settings" → "Random Game" to launch a random game

## Troubleshooting

### Games Not Appearing
- Verify ROM files are in the correct system folder
- Check file extensions match expected formats
- ES-DE needs to rescan after adding games (Start → "Other Settings" → "Rescan ROM Directory")

### Metadata Not Loading
- Ensure `gamelist.xml` exists in the system folder
- Check image/video paths in gamelist.xml are relative
- File names must match exactly (case-sensitive on some systems)

### Emulator Won't Launch
- Verify emulator is installed
- Check emulator has storage permissions
- Try setting the alternative emulator explicitly

### Videos Not Playing
- ES-DE supports MP4 (H.264) and AVI formats
- Large videos may cause slowdowns
- Try re-encoding videos to lower resolution

### Performance Issues
- Disable video playback in UI settings
- Use a simpler theme
- Reduce animation effects

## Updating ES-DE

1. Download new APK from [es-de.org](https://es-de.org)
2. Install over existing version (settings preserved)
3. No need to re-scrape or reconfigure

## Resources

- [ES-DE Official Site](https://es-de.org/)
- [ES-DE User Guide](https://gitlab.com/es-de/emulationstation-de/-/blob/master/USERGUIDE.md)
- [ES-DE FAQ](https://gitlab.com/es-de/emulationstation-de/-/blob/master/FAQ.md)
