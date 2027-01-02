# External Controller Setup (Docked Mode)

This guide explains how to configure external USB or Bluetooth controllers as the primary input when your Retroid Pocket Flip 2 is docked or connected to a TV.

**Start here for the full dock picture (HDMI audio + controller strategy):** [DOCK-QOL.md](DOCK-QOL.md)

## The Problem

When you dock your Retroid and connect an external controller:
- The external controller may register as **Player 2, 3, or 4**
- The Retroid's built-in controls remain **Player 1**
- You want the external controller to be **Player 1**

## Solution tiers (pick one workflow)

| Priority | Approach | When to use |
|----------|----------|-------------|
| **Best overall** | **[DockPad](https://github.com/Adonzin/DockPad)** | External pad acts as built-in input — keep handheld emulator configs; test on Flip 2 |
| **Quick toggle** | Notification shade **controller off** or **Handheld Settings → Input → Input Control** | No extra app; may still need emulator device pick once |
| **Manual** | Per-emulator tables below | DuckStation auto-map, RetroArch profiles, etc. |
| **Retro Fighters Mantis BT** | [MANTIS-CONTROLLER.md](MANTIS-CONTROLLER.md) | Pair with **Circle + Home** (green); emulators still need DockPad or P1 mapping |
| **Experimental** | [padshift](https://github.com/hamadrehman/padshift) (RP5-focused) | Only if DockPad does not work for you |

If you only read one section for docked couch play, use **DockPad** + the checklist in [DOCK-QOL.md](DOCK-QOL.md). The rest of this file is the **per-emulator manual** path (Tier 3).

---

## RetroArch

RetroArch has the most flexible controller management.

### Option 1: Remap Controller Ports

1. Connect your external controller
2. Open RetroArch
3. **Settings → Input → Port 1 Controls**
4. At the top, find **"Device Index"**
5. Change it from the Retroid's internal controller to your external controller
6. The external controller is now Player 1

### Option 2: Use Controller Profiles

1. **Settings → Input → Input User 1 Binds**
2. Set **"User 1 Device Type"** → Your controller type
3. **"Bind All"** → Press buttons on your external controller
4. Save the configuration

### Quick Swap Method

While in a game:
1. Press **Menu** (hotkey combo) to open Quick Menu
2. **Controls → Port 1 Controls → Device Index**
3. Select your external controller
4. **Manage Core Options → Save Game Options** to remember for this game

---

## DuckStation (PlayStation 1)

### Set External Controller as Player 1

1. Connect your external controller
2. Open DuckStation (not from a game)
3. **Settings → Controllers**
4. Tap **"Controller 1"**
5. Find **"Device"** or **"Input Device"**
6. Select your external controller from the dropdown
7. The Retroid's controls can be assigned to Controller 2 if desired

### Automatic Detection

DuckStation may auto-detect external controllers. If your USB controller works immediately as Player 1, no changes needed.

---

## Dolphin / Dolphin MMJR (GameCube/Wii)

### GameCube Controller Configuration

1. Open Dolphin
2. **Settings → GameCube Input**
3. Tap **"GameCube Controller 1"**
4. Find the **"Device"** dropdown at the top
5. Select your external controller (may show as "XInput/0" or similar)
6. Remap buttons if needed

### Wii Remote Configuration

1. **Settings → Wii Input**
2. Tap **"Wii Remote 1"**
3. Set to **"Emulated"** (not Real Wii Remote)
4. Select your external controller as the device
5. Configure button mappings

### MMJR Specifics

MMJR may have settings under:
- **Settings → Input Binding → Gamepad Bindings**
- Look for a device selector at the top

---

## PPSSPP (PlayStation Portable)

### Set External Controller

1. Open PPSSPP
2. **Settings → Controls → Control Mapping**
3. At the top, find **"Device"** or look for a controller icon
4. If multiple controllers are listed, select your external one
5. Remap buttons by tapping each action and pressing the external controller button

### Alternative: Disable Retroid Controls

1. **Settings → Controls → Control Mapping**
2. Unbind all actions from the Retroid's internal controller
3. Only your external controller will work

---

## NetherSX2 (PlayStation 2)

### Configure Controller Ports

1. Open NetherSX2
2. **Settings → Controllers**
3. Tap **"Port 1"**
4. Find **"Input Device"** or **"Controller Device"**
5. Select your external controller
6. Optionally, assign Retroid's controls to Port 2

---

## Mupen64Plus FZ (Nintendo 64)

### Set External Controller

1. Open Mupen64Plus FZ
2. Tap **☰ menu → Profiles → Controller 1**
3. Find **"Input Device"** or **"Use external gamepad"**
4. Select your external controller
5. Remap buttons if needed under the same profile

---

## Android System-Level Settings

Some controller priority issues can be resolved at the Android level.

### Check Connected Controllers

1. Go to Android **Settings**
2. **Connected devices** or **Bluetooth & devices**
3. See list of connected controllers
4. The first connected controller is often Player 1

### Workaround: Disconnect/Reconnect

1. Disconnect your external controller
2. If using Bluetooth, turn off Retroid's internal controller (if possible)
3. Connect external controller first
4. It may now register as Player 1

### Retroid-specific settings (Flip 2)

- **Quick Settings** (notification shade): toggle to **disable internal / handheld controls** when docked — often the fastest fix for Player 1 on an external pad.
- **Settings → Handheld Settings → Input → Input Control** — disable joystick, handle test, calibration ([manual](https://www.notice-facile.com/en/manual/2761070/retroid+pocket+flip+2)).
- Older docs may say **Retroid Settings**; on Flip 2 Android 13 this is **Handheld Settings** under the main Settings app.

---

## Recommended USB Controllers

These controllers work well with Android/Retroid when docked:

| Controller | Connection | Notes |
|------------|------------|-------|
| Xbox Series X/S | USB or Bluetooth | Excellent compatibility |
| Xbox One | USB or Bluetooth | Great compatibility |
| PS4 DualShock 4 | USB or Bluetooth | Works well, may need mapping |
| PS5 DualSense | USB or Bluetooth | Good support |
| 8BitDo Pro 2 | USB or Bluetooth | Designed for Android |
| 8BitDo SN30 Pro | USB or Bluetooth | Great for retro games |

**Tip:** USB connection is often more reliable than Bluetooth for latency and compatibility.

---

## Troubleshooting

### External controller not detected

1. Try a different USB port on your dock
2. Ensure the controller is in pairing/PC mode (not Switch/PS mode)
3. Some controllers have mode switches - try different modes
4. Restart the emulator after connecting

### Wrong buttons mapped

1. Each emulator has its own button mapping
2. Use the emulator's remap function
3. Some controllers have Nintendo layout (swapped A/B) - check for layout options

### Input lag when docked

1. Use USB instead of Bluetooth
2. Ensure your TV is in Game Mode
3. Reduce emulator's internal resolution
4. Close background apps

### Controller works but Retroid controls also active

1. This is expected - Android sees both as controllers
2. Remap Retroid's controls to Player 2 in emulator settings
3. Or leave it - only the controller you're holding will register inputs

---

## Quick Reference

| Emulator | Setting Location | Key Setting |
|----------|------------------|-------------|
| RetroArch | Settings → Input → Port 1 Controls | Device Index |
| DuckStation | Settings → Controllers → Controller 1 | Device |
| Dolphin | Settings → GameCube Input | Device dropdown |
| PPSSPP | Settings → Controls | Device selector |
| NetherSX2 | Settings → Controllers → Port 1 | Input Device |
| Mupen64Plus | Profiles → Controller 1 | Input Device |
