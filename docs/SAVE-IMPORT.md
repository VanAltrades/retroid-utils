# Importing Saves to Android Emulators

This guide explains how to import your ROCKNIX save files into each Android emulator so you can continue where you left off.

## Step 1: Find Your Save Files

Run the save file scanner to see what saves you have and where they're located:

```powershell
# Scan your backup folder
.\scripts\windows\Find-SaveFiles.ps1 -Path "E:\Flip2-Backup"

# Or scan the microSD card
.\scripts\windows\Find-SaveFiles.ps1 -Path "G:\"
```

This prints a table showing:
- Which systems have save files
- File counts and sizes
- Exact paths
- Which emulator needs them
- Where to configure the import in each emulator

## Overview

Your backup (from ROCKNIX) should contain these save folders:

```
E:\Flip2-Backup\
├── retroarch-saves\      # RetroArch .srm files
├── retroarch-states\     # RetroArch save states
├── ps2-memcards\         # AetherSX2 memory cards
├── dolphin-gc\           # GameCube memory cards
├── dolphin-wii\          # Wii NAND saves
├── psp-saves\            # PPSSPP save data
└── ...
```

After copying to microSD, these are at:
```
G:\RetroArch\saves\
G:\RetroArch\states\
G:\Saves\PS2\
G:\Saves\GameCube\
G:\Saves\Wii\
G:\Saves\PSP\
```

---

## RetroArch Saves

RetroArch saves are `.srm` files named after the ROM file.

### Configure Save Directory

1. Open RetroArch
2. **Settings → Directory → Savefile Directory**
3. Navigate to your microSD → **RetroArch → saves**
4. Select the folder

### Configure Savestate Directory

1. **Settings → Directory → Savestate Directory**
2. Navigate to microSD → **RetroArch → states**
3. Select the folder

### Verify

1. Load a game you previously played
2. Try loading a save (in-game save menu or RetroArch Quick Menu → Load State)
3. If saves don't load, verify filenames match exactly (case-sensitive)

### Troubleshooting

**Saves not found:**
- Save files must match ROM filename exactly: `Super Mario World.sfc` needs `Super Mario World.srm`
- Check for file extension differences (.srm vs .sav)
- Some cores use different save extensions

**Save states don't load:**
- Save states are version-specific; states from different RetroArch versions may not work
- Use in-game saves for cross-version compatibility

---

## DuckStation (PlayStation 1)

DuckStation uses virtual memory cards (.mcd files).

### Locate Your ROCKNIX Saves

ROCKNIX PS1 saves were in: `/.config/duckstation/memcards/`

If you backed these up, they should be `.mcd` files.

### Import Memory Cards

1. Open DuckStation
2. **Settings → Memory Cards**
3. For **Memory Card 1**, tap **Browse**
4. Navigate to your backup location and select the `.mcd` file
5. Repeat for Memory Card 2 if applicable

### Alternative: Use Per-Game Memory Cards

1. **Settings → Memory Cards → Card Mode** → **Per-Game**
2. **Settings → Memory Cards → Directory** → Point to your saves folder
3. DuckStation will auto-load saves matching game names

---

## NetherSX2 (PlayStation 2)

NetherSX2 uses memory card files (.ps2 or raw format).

### Locate Your ROCKNIX Saves

ROCKNIX PS2 saves were in: `/.config/aethersx2/memcards/`

Files are typically named `Mcd001.ps2` and `Mcd002.ps2`.

### Import Memory Cards

1. Open NetherSX2
2. **Settings → Memory Card**
3. Tap **Slot 1** → **Browse**
4. Navigate to `Saves/PS2/` on your microSD
5. Select your memory card file
6. Repeat for Slot 2 if you used both slots

### Alternative: Copy to Default Location

1. Use a file manager to copy your `.ps2` memory card files
2. Place them in NetherSX2's default location:
   - Internal storage: `/Android/data/xyz.aethersx2.android/files/memcards/`
3. NetherSX2 will auto-detect them

---

## Dolphin (GameCube)

Dolphin uses `.gci` (individual saves) or `.raw` (full memory card images).

### Locate Your ROCKNIX Saves

ROCKNIX GameCube saves were in: `/.config/dolphin-emu/GC/`

### Option 1: Copy Memory Card Files

1. Use a file manager to find Dolphin's folder:
   - `/Android/data/org.dolphinemu.dolphinemu/files/GC/`
   - For MMJR: `/Android/data/org.mm.jr2/files/GC/` (or similar)
2. Copy your backed-up memory card files here
3. Restart Dolphin

### Option 2: Use Memory Card Manager

1. Open Dolphin
2. **Tools → Memory Card Manager** (may be under three-dot menu)
3. Import your memory card or individual saves

### Option 3: Point to Custom Directory

1. **Settings → GameCube → Memory Card Path**
2. Navigate to `Saves/GameCube/` on your microSD

---

## Dolphin (Wii)

Wii saves are stored in a NAND structure.

### Locate Your ROCKNIX Saves

ROCKNIX Wii saves were in: `/.config/dolphin-emu/Wii/`

### Import NAND

This is more complex as Wii uses a NAND filesystem:

1. Find Dolphin's Wii folder:
   - `/Android/data/org.dolphinemu.dolphinemu/files/Wii/`
2. Copy your entire backed-up `Wii/` folder contents here
3. Restart Dolphin

### Individual Game Saves

For individual `.bin` save files:
1. **Tools → Import Wii Save** (if available on Android version)
2. Or manually copy to `Wii/title/` folder structure

---

## PPSSPP (PlayStation Portable)

PPSSPP saves are folders with PARAM.SFO and data files.

### Locate Your ROCKNIX Saves

ROCKNIX PSP saves were in: `/.config/ppsspp/PSP/SAVEDATA/`

### Import Saves

1. Use a file manager to copy your SAVEDATA contents
2. Place them in PPSSPP's save location:
   - Default: `/PSP/SAVEDATA/` on internal storage or SD card
   - Or: `/Android/data/org.ppsspp.ppsspp/files/PSP/SAVEDATA/`

3. Each save is a folder like `UCUS98632DATA00/`

### Configure Save Directory (Alternative)

1. Open PPSSPP
2. **Settings → System → PSP Settings → "Save location"**
3. Point to your `Saves/PSP/` folder on the microSD

---

## Mupen64Plus FZ (Nintendo 64)

N64 saves are `.sra`, `.eep`, `.fla`, `.mpk` files depending on the game's save type.

### Locate Your ROCKNIX Saves

ROCKNIX N64 saves were in: `/.config/mupen64plus/save/` or within RetroArch saves.

### If From RetroArch

RetroArch N64 saves are `.srm` files. Mupen64Plus FZ may not directly read these.

**Workaround:** Continue using RetroArch for N64 games with existing saves, or:
1. Some save converters exist online
2. The saves may need manual conversion

### Configure Save Directory

1. Open Mupen64Plus FZ
2. **☰ → Settings → Data Storage**
3. Set **"Game Save Folder"** to your saves location

---

## DraStic (Nintendo DS)

### Locate Your ROCKNIX Saves

ROCKNIX DS saves were in RetroArch: `/.config/retroarch/saves/`

DS saves are `.dsv` or `.sav` files.

### Import Saves

1. Open DraStic
2. **Menu → Options → Other → Edit Save Data Path**
3. Point to your DS saves folder

**Or manually copy:**
1. Copy `.dsv` files to DraStic's save folder:
   - `/DraStic/backup/`
2. Rename files to match ROM names if needed

---

## Quick Reference Table

| Emulator | Save Format | Setting Location | Destination |
|----------|-------------|------------------|-------------|
| RetroArch | `.srm`, `.state` | Settings → Directory → Savefile | Custom folder |
| DuckStation | `.mcd` | Settings → Memory Cards | Browse to file |
| NetherSX2 | `.ps2` | Settings → Memory Card → Slot 1/2 | Browse to file |
| Dolphin (GC) | `.raw`, `.gci` | Settings → GameCube | GC folder |
| Dolphin (Wii) | NAND folder | Manual copy | Wii folder |
| PPSSPP | Folder structure | Settings → System | SAVEDATA folder |
| Mupen64Plus FZ | `.sra`, etc. | Settings → Data Storage | Custom folder |
| DraStic | `.dsv`, `.sav` | Options → Edit Save Data Path | backup folder |

---

## Troubleshooting

### Save file not detected

1. **Check filename** - must match ROM filename exactly (case-sensitive on Android)
2. **Check extension** - different emulators use different extensions
3. **Check location** - verify you're pointing to the right folder

### Game saves but save doesn't appear

1. Some emulators need to close fully to write saves
2. Check if emulator is writing to a different location (internal vs SD card)
3. Verify SD card has write permissions

### Save loads but progress is old

1. You may have multiple save files - check for duplicates
2. ROCKNIX may have saved to a different slot/file than expected

### Savestate won't load

1. Savestates are emulator-version-specific
2. States from ROCKNIX RetroArch likely won't work in Android RetroArch
3. Use in-game saves (memory card, battery saves) for migration
4. Savestates are best for same-device, same-version use

### Memory card says corrupted

1. File may have been partially copied - recopy from backup
2. Format differs between emulator versions - try creating new card and importing individual saves
