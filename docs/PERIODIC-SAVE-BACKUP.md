# Periodic Save Backups (Android)

Back up **save data only** from your Retroid Pocket Flip 2 game card while it is connected to a Windows PC. ROMs and scraped artwork are not copied — run this when you want a snapshot of progress.

## When to run this

- After a long play session or before reflashing / factory reset
- Before reformatting the microSD
- Every few weeks if you care about not losing hours of progress

This is a **manual** script. Open PowerShell, run it, confirm the destination, and eject the card.

## Prerequisites

1. **Saves on the microSD** — Emulators must be configured to write saves to folders on the game card, not only to internal storage. If a game saves to internal storage, this script will not see those files while the SD is in the PC reader.

   Recommended layout (created by `Copy-ToMicroSD.ps1`):

   ```
   G:\ (card root)
   ├── ROMs\          ← game libraries per system
   ├── RetroArch\
   │   ├── saves\     ← battery saves (.srm, etc.)
   │   └── states\    ← save states (optional backup)
   └── Saves\
       ├── PS2\
       ├── GameCube\
       ├── Wii\
       ├── PSP\
       └── ...
   ```

   Point each emulator’s save / memory card directory at the matching folder on the card. See [EMULATORS.md](EMULATORS.md) and [SAVE-IMPORT.md](SAVE-IMPORT.md) for per-emulator paths.

2. **PowerShell** — If script execution is blocked, use one of:

   ```powershell
   Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
   ```

   or a one-off:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\windows\Backup-RetroidSaves.ps1
   ```

3. **Card reader** — Remove the microSD from the Retroid and insert it into the PC (or use a USB adapter). MTP/USB debugging from the handheld is **not** supported by this script.

## Running the backup

From the repo root:

```powershell
.\scripts\windows\Backup-RetroidSaves.ps1
```

The script will:

1. List removable drives that contain `ROMs\` (or ask you to pick one)
2. Print **ROM systems** found on the card (folder names under `ROMs\`)
3. Scan known save locations plus **loose** save files inside `ROMs\<system>\` (e.g. memory cards under `ROMs\psx`)
4. Ask for a **destination** parent folder (e.g. `E:\Retroid-Save-Backups`)
5. After you confirm, create a timestamped subfolder and copy saves there

### Non-interactive example

```powershell
.\scripts\windows\Backup-RetroidSaves.ps1 -Source "G:\" -Destination "E:\Retroid-Save-Backups"
```

You will still be asked to confirm before files are copied unless you use `-WhatIf` to preview only:

```powershell
.\scripts\windows\Backup-RetroidSaves.ps1 -Source "G:\" -Destination "E:\Retroid-Save-Backups" -WhatIf
```

### Skip save states

Save states are large and often break across emulator versions. To copy only battery saves and standalone memory cards:

```powershell
.\scripts\windows\Backup-RetroidSaves.ps1 -IncludeStates $false
```

## Backup output layout

Each run creates a new folder:

```
E:\Retroid-Save-Backups\
└── 2026-12-31_184455\
    ├── backup-manifest.txt
    ├── RetroArch\
    │   ├── saves\
    │   └── states\      (if included)
    ├── Saves\
    │   └── PS2\
    └── ROMs\
        └── psx\         (only if loose saves were found there)
```

`backup-manifest.txt` records the source drive, ROM systems counted, and every save container copied.

## Restoring from a backup

Copy the relevant subfolder from a timestamped backup back onto the card at the **same path** relative to the card root (e.g. restore `RetroArch\saves\*` to `G:\RetroArch\saves\`). Overwrite only when you intend to roll back progress.

For standalone emulators, restore under `Saves\<System>\` and ensure the emulator setting still points at that path on Android.

## Limits

| Situation | This script |
|-----------|-------------|
| Saves on internal storage only | Not visible — reconfigure emulator paths to the SD |
| Saves only while SD was in the device via MTP | Use card reader instead |
| ROCKNIX ext4 partition | Use [ROCKNIX-TO-ANDROID.md](ROCKNIX-TO-ANDROID.md) / Ubuntu backup, not this script |
| Full ROM library backup | Copy `ROMs\` separately ( Explorer, robocopy, or your own snapshot tool ) |

## Related scripts

| Script | Purpose |
|--------|---------|
| `Backup-RetroidSaves.ps1` | Periodic **save** backup from Android microSD |
| `Find-SaveFiles.ps1` | Scan a **ROCKNIX / migration** backup folder and list saves |
| `Copy-ToMicroSD.ps1` | One-time library + saves copy from PC backup to card |