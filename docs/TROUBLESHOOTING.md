# Troubleshooting Guide

Common issues and solutions for Retroid Pocket Flip 2 Android emulation.

## Table of Contents

1. [Backup/Migration Issues](#backupmigration-issues)
2. [MicroSD Issues](#microsd-issues)
3. [ES-DE Issues](#es-de-issues)
4. [Emulator Issues](#emulator-issues)
5. [Performance Issues](#performance-issues)
6. [Save/Savestate Issues](#savesavestate-issues)
7. [Display/Video Issues](#displayvideo-issues)
8. [Control Issues](#control-issues)

---

## Backup/Migration Issues

### ext4 partition not mounting on Linux

**Symptom:** MicroSD partition doesn't appear in file manager

**Solutions:**
- Run `lsblk` to identify device (look for ~475GB partition)
- Try manual mount: `sudo mount /dev/sdc2 /mnt/storage`
- Check kernel messages: `dmesg | tail`
- Ensure partition isn't corrupted: `sudo fsck.ext4 /dev/sdc2`

### SCP transfer fails to connect

**Symptom:** "Connection refused" or "Connection timed out" errors

**Solutions:**
- **Pull from Windows** (recommended): Windows firewalls often block incoming SSH
  ```powershell
  scp -r user@linux-ip:~/retroid-backup/* E:\Flip2-Backup\
  ```
- Get Linux IP: `hostname -I` on the Linux machine
- Get Windows IP: `ipconfig` in PowerShell
- Ensure SSH is running on Linux: `sudo systemctl status ssh`
- If SSH not installed: `sudo apt install openssh-server && sudo systemctl start ssh`

### SCP transfer interrupted

**Symptom:** Copy stopped partway through (computer slept, network dropped)

**Solutions:**
- Use rsync to resume without re-copying existing files:
  ```bash
  rsync -avz --progress user@linux-ip:~/retroid-backup/ /mnt/e/Flip2-Backup/
  ```
- Or simply re-run scp; it will overwrite but that's safe for backup copies

### Files show lock icons / permission denied on Linux

**Symptom:** Can't copy files from ROCKNIX partition

**Solutions:**
- Use `sudo` to copy files owned by ROCKNIX user:
  ```bash
  sudo cp -rv /media/$USER/STORAGE/games-internal/roms ~/retroid-backup/
  ```
- Fix ownership after copying:
  ```bash
  sudo chown -R $USER:$USER ~/retroid-backup/
  ```

### Backup taking very long

**Symptom:** Copy seems frozen during large transfers

**Solutions:**
- Large collections (400GB+) take 30-60+ minutes depending on USB/drive speed
- Check progress with `ls -la ~/retroid-backup/` in another terminal
- USB 2.0 card readers are much slower than USB 3.0

---

## MicroSD Issues

### MicroSD not detected

**Symptom:** Card doesn't appear in Windows

**Solutions:**
- Try a different USB port
- Try a different card reader
- Check if card works in another device
- Card may be corrupted; try formatting in camera/phone first

### Format fails

**Symptom:** `Format-MicroSD.ps1` errors out

**Solutions:**
- Ensure running as Administrator
- Close all Explorer windows accessing the card
- Try Windows Disk Management manually
- If card is locked, check the physical switch on SD adapter

### "Card is write protected"

**Symptom:** Can't write to microSD

**Solutions:**
- Check physical write-protect switch on SD adapter
- Try a different adapter
- Some card readers have issues with certain cards

### Android can't read microSD

**Symptom:** Card not appearing on Retroid

**Solutions:**
- Ensure formatted as exFAT (not NTFS)
- Try reformatting on the Retroid itself
- Check card is fully inserted
- Try a different microSD card

---

## ES-DE Issues

### Games not appearing

**Symptom:** System shows "0 games" or folders are empty

**Solutions:**
1. Verify ROMs are in correct system folders
2. Check file extensions match expected formats
3. Rescan: Start → Other Settings → Rescan ROM Directory
4. Check ES-DE's `es_systems.xml` for supported extensions

### Metadata/artwork not loading

**Symptom:** Games appear but no box art or descriptions

**Solutions:**
1. Verify `gamelist.xml` exists in system folder
2. Check image paths in gamelist.xml are relative (not `C:\...`)
3. Ensure image files exist in `images/` subfolder
4. File names must match exactly (case-sensitive)

**Example correct gamelist.xml entry:**
```xml
<game>
  <path>./Super Mario World.sfc</path>
  <name>Super Mario World</name>
  <image>./images/Super Mario World-boxart.png</image>
</game>
```

### Videos not playing

**Symptom:** Video previews don't work

**Solutions:**
- ES-DE supports MP4 (H.264) and AVI
- Re-encode videos to 480p or lower
- Check video paths in gamelist.xml
- Disable videos if causing performance issues

### ES-DE crashes on launch

**Symptom:** App closes immediately

**Solutions:**
- Clear app data: Settings → Apps → ES-DE → Clear Data
- Reinstall ES-DE
- Check microSD is accessible
- Remove any corrupted gamelist.xml files

### "No systems found"

**Symptom:** ES-DE shows error about no systems

**Solutions:**
- Verify ROM directory is set correctly
- Ensure at least one ROM exists in a system folder
- Check storage permissions are granted

---

## Emulator Issues

### Emulator won't launch from ES-DE

**Symptom:** Selecting game does nothing or returns to ES-DE

**Solutions:**
1. Verify emulator is installed
2. Check emulator has storage permissions
3. Set correct alternative emulator in ES-DE settings
4. Launch emulator directly first to ensure it works

### "No application found" error

**Symptom:** Android shows no app can open this file

**Solutions:**
- The emulator isn't set as default for that file type
- Configure alternative emulator in ES-DE
- Some emulators need to be opened directly first

### RetroArch cores missing

**Symptom:** RetroArch says no core installed for system

**Solutions:**
1. Open RetroArch directly
2. Main Menu → Load Core → Download Core
3. Download the appropriate core for your system
4. Try launching game again

### NetherSX2/AetherSX2 won't install

**Symptom:** APK installation fails

**Solutions:**
- Enable "Install unknown apps" for file manager
- Download from trusted source (GitHub releases)
- Ensure enough storage space
- Try older version if latest has issues

---

## Performance Issues

### Games running slowly

**Symptom:** Low FPS, stuttering, audio crackling

**General Solutions:**
1. Close background apps
2. Lower internal resolution in emulator
3. Try Vulkan renderer (usually faster)
4. Disable enhancements (texture filtering, etc.)

**Per-emulator tips:**

**PS2 (NetherSX2):**
- Enable "Instant VU1"
- Lower resolution to 1x-1.5x
- Disable "Accurate Date"
- Use CHD format for ISOs

**GameCube/Wii (Dolphin):**
- Use MMJR version for better performance
- Enable Dual Core
- Lower resolution to 1.5x
- Skip EFB access for some games

**N64 (Mupen64Plus FZ):**
- Try different plugins (GlideN64 vs ParaLLEl)
- Lower resolution
- Some games just run poorly

### Docked: HDMI video works but audio from handheld

**Symptom:** TV shows the game; speakers on the Flip 2 still play sound.

**Solutions:**
- **Settings → Handheld Settings → Connect TV** → set **Please select the sound output when connected to DP** to external / DisplayPort (not internal speakers). See [DOCK-QOL.md](DOCK-QOL.md).
- Unplug **USB controllers from the dock hub** and use **Bluetooth** for the pad (USB audio on hubs can hijack routing).
- Try another dock, USB-C adapter, or HDMI cable if routing stays on speakers despite the setting.
- PC diagnostic (USB/wireless debugging): `.\scripts\windows\Test-RetroidDockConnection.ps1`

### Audio crackling/stuttering

**Symptom:** Sound pops, crackles, or desyncs

**Solutions:**
- Increase audio buffer size in emulator settings
- Lower emulation speed if running too fast
- Close background apps
- Some games have audio issues regardless

### Overheating

**Symptom:** Device gets hot, performance drops

**Solutions:**
- Take breaks during extended sessions
- Lower brightness
- Remove case while playing demanding games
- Avoid playing while charging

---

## Save/Savestate Issues

### Saves not persisting

**Symptom:** Progress lost after closing game

**Solutions:**
1. Check emulator's save directory is on microSD
2. Ensure emulator has write permissions
3. Wait for save to complete before closing
4. Some games require saving at save points

### Can't load old saves

**Symptom:** Migrated saves don't work

**Solutions:**
- Save format may differ between emulators
- For RetroArch: file must be named `[ROM name].srm`
- For PS2: memory card format must match
- Try renaming save file to match ROM exactly

### Savestates not working

**Symptom:** "Failed to load state" error

**Solutions:**
- Savestates are emulator-version specific
- States from different emulator versions may not work
- Use in-game saves for long-term storage
- States from different platforms often incompatible

### Wrong save loading

**Symptom:** Loading someone else's save or wrong game

**Solutions:**
- Save files named after ROM file, not game title
- Check for duplicate save files
- Rename saves to match your ROM filenames

---

## Display/Video Issues

### Black screen in games

**Symptom:** Emulator launches but screen stays black

**Solutions:**
- Wait longer (some games have long loading)
- Try different video backend (OpenGL vs Vulkan)
- Check BIOS files are present (PS1, PS2, etc.)
- Verify ROM isn't corrupted

### Wrong aspect ratio

**Symptom:** Image stretched or squished

**Solutions:**
- Configure aspect ratio in emulator (usually 4:3 for retro)
- ES-DE doesn't control game aspect ratio
- Check emulator display settings

### Screen tearing

**Symptom:** Horizontal lines/tears during scrolling

**Solutions:**
- Enable VSync in emulator
- Try different refresh rate
- Some emulators have frame pacing options

### Games too dark/bright

**Symptom:** Gamma seems wrong

**Solutions:**
- Check emulator brightness/gamma settings
- Some emulators have color correction options
- Device display settings might need adjustment

---

## Control Issues

### Controls not responding in games

**Symptom:** Buttons don't work in emulator

**Solutions:**
1. Configure controls in emulator settings
2. Some emulators need controller mapped manually
3. Check if physical controls are detected
4. Restart emulator after connecting controller

### Wrong button mapping

**Symptom:** A does B, B does A, etc.

**Solutions:**
- Remap controls in emulator input settings
- Some emulators have "Nintendo" vs "Xbox" layout options
- Create per-game input profiles if needed

### Analog stick issues

**Symptom:** Drift, dead zones, or sensitivity problems

**Solutions:**
- Calibrate in emulator settings
- Adjust dead zone settings
- Some emulators have analog sensitivity options

### External controller not working

**Symptom:** Bluetooth controller connects but doesn't work

**Solutions:**
- Pair controller in Android Settings first
- Configure controller in emulator
- Some emulators only see internal controls by default
- Try different controller mode (some have Switch/Xbox modes)

---

## Still Having Issues?

### Gather Information

Before seeking help, collect:
- Device model and Android version
- Emulator name and version
- Game name and region
- Exact error message (if any)
- Steps to reproduce

### Resources

- **Retroid Discord:** Community support
- **ES-DE GitLab:** ES-DE specific issues
- **Emulator-specific Discords/Reddits:** For emulator problems
- **Retroid Wiki:** Device-specific guides

### Reset Options

If nothing works:

**Reset single emulator:**
- Settings → Apps → [Emulator] → Clear Data

**Reset ES-DE:**
- Settings → Apps → ES-DE → Clear Data
- Reconfigure ROM directory

**Factory reset (last resort):**
- Settings → System → Reset → Factory Data Reset
- Note: Loses all app data, but microSD content preserved
