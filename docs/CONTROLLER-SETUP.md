# Controller Setup for Retroid Pocket Flip 2

This guide explains how to disable touch controller overlays and configure physical controls for each emulator on the Retroid Pocket Flip 2.

## The Problem

By default, most Android emulators show touch screen controls (virtual buttons overlaid on screen). On handhelds like the Retroid Pocket Flip 2 with physical controls, you want to:
1. **Disable the touch overlay** (remove the visual clutter)
2. **Map physical buttons** (D-pad, face buttons, triggers, analog sticks)

---

## RetroArch

RetroArch usually auto-detects the Retroid's physical controls.

### Disable Touch Overlay
1. **Settings → Input → On-Screen Overlay**
2. Set **"Display Overlay"** → **OFF**

### Verify Physical Controls
1. **Settings → Input → Port 1 Controls**
2. Controls should be auto-mapped
3. If not, tap **"Set All Controls"** and press each button when prompted

---

## DuckStation (PlayStation 1)

### Disable Touch Overlay
1. Open DuckStation (not from a game, just the app)
2. **Settings → Controllers**
3. Find **"Touchscreen Controller"** or **"Enable Touchscreen Controller"**
4. **Toggle OFF** or set to **"None"**

### Configure Physical Controls
1. **Settings → Controllers → Controller 1**
2. Select **"Digital Controller"** or **"Analog Controller"** type
3. DuckStation should auto-detect Retroid controls
4. If not working, tap **"Automatic Mapping"** or manually bind each button

### If Controls Don't Respond
1. **Settings → General → Enable SDL Input** → Make sure enabled
2. Restart DuckStation
3. Try **Settings → Controllers → Controller 1 → Input Profile → "Retroid"** (if available)

---

## Dolphin / Dolphin MMJR (GameCube/Wii)

### Disable Touch Overlay
1. Open Dolphin app
2. **Settings (gear icon) → General Settings → Input**
3. Find **"Use Phone's Touchscreen as Controller"** or **"On-Screen Controls"**
4. **Toggle OFF**

**Alternative method:**
1. While in a game, tap the back arrow or menu
2. Look for **"Touchscreen"** or overlay toggle
3. Disable it

### Configure Physical Controls
1. **Settings → GameCube Input** (or Wii Input)
2. Tap **"GameCube Controller 1"** (or Emulated Wii Remote)
3. Dolphin usually auto-maps correctly
4. If not, tap each button field and press the physical button

### For MMJR Version
Settings location may differ slightly:
1. **Settings → Input Binding**
2. Set **"Input Overlay"** → **OFF**
3. Configure controller under **"Gamepad Bindings"**

---

## PPSSPP (PlayStation Portable)

### Disable Touch Overlay
1. Open PPSSPP
2. **Settings → Controls → Control Mapping**
3. Find **"On-screen touch controls"** or **"Show touch controls"**
4. **Toggle OFF**

**Alternative:**
1. **Settings → Controls → On-screen Controls**
2. Set **"Visible"** → **OFF** (or opacity to 0%)

### Configure Physical Controls
1. **Settings → Controls → Control Mapping**
2. PPSSPP usually auto-detects Retroid controls
3. If needed, tap each action and press the physical button to remap

---

## NetherSX2 (PlayStation 2)

### Disable Touch Overlay
1. Open NetherSX2
2. **Settings → Controllers → Touchscreen Controller Settings**
3. Set **"Visibility"** → **OFF** or **"Disabled"**

**Alternative:**
1. **Settings → Interface → Show Touchscreen Controller** → **OFF**

### Configure Physical Controls
1. **Settings → Controllers → Port 1**
2. Select **"DualShock 2"** as controller type
3. Tap **"Automatic Mapping"** to detect Retroid controls
4. If that fails, manually tap each button and press physical button

---

## Mupen64Plus FZ (Nintendo 64)

### Disable Touch Overlay
1. Open Mupen64Plus FZ
2. Tap **hamburger menu (☰)** → **Profiles**
3. Select **"TouchScreen"** profile
4. Set **"Enabled"** → **OFF**

**Alternative:**
1. **Settings → Display → "Built-in touchscreen controller"** → **OFF**

### Configure Physical Controls
1. **☰ Menu → Profiles → Controller 1**
2. Select or create a profile
3. Enable **"Use external gamepad"** or **"Physical Controller"**
4. Map buttons as needed

---

## DraStic (Nintendo DS)

### Disable Touch Overlay
1. Open DraStic
2. **Menu → Options → External Controller → Virtual Gamepad**
3. Set **"Show when no gamepad connected"** → **NO**
4. Or set **"Gamepad Opacity"** → **0%**

### Configure Physical Controls
1. **Menu → Options → External Controller → Map External Controls**
2. Map each button to physical controls

**Note:** DS games require touchscreen for some inputs. You may want to keep touch enabled for the DS touch screen area only.

---

## General Troubleshooting

### Physical controls don't work at all
1. **Check Retroid's controller mode:** Some Retroids have a hardware switch or setting for "Mouse" vs "Controller" mode
2. Look in **Android Settings → System → Retroid Settings** for controller options
3. Try restarting the emulator after changing settings

### Controls work but buttons are wrong
1. Use the emulator's **"Remap"** or **"Control Mapping"** feature
2. Some emulators have Nintendo (SNES layout) vs Xbox (swapped A/B) options

### Overlay reappears after restarting
1. Make sure to **save settings** (some emulators have an explicit save button)
2. Close the emulator fully (not just backgrounding it)
3. Some emulators have per-game settings that override global settings

### Analog sticks not detected
1. Some emulators need analog sticks enabled separately
2. Check for **"Analog Mode"** or **"Dual Analog"** settings
3. Verify the game supports analog input (older systems often don't)

---

## Quick Reference

| Emulator | Setting Location | Key Setting |
|----------|-----------------|-------------|
| RetroArch | Settings → Input → On-Screen Overlay | Display Overlay → OFF |
| DuckStation | Settings → Controllers | Touchscreen Controller → OFF |
| Dolphin | Settings → Input | On-Screen Controls → OFF |
| PPSSPP | Settings → Controls | Show touch controls → OFF |
| NetherSX2 | Settings → Controllers | Touchscreen → Disabled |
| Mupen64Plus FZ | Profiles → TouchScreen | Enabled → OFF |
| DraStic | Options → External Controller | Gamepad Opacity → 0% |
