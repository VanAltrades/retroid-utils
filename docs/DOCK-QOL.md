# Dock Quality of Life (HDMI + Controllers)

Guide for using the **Retroid Pocket Flip 2** (and similar Retroid Android handhelds) with an official or third-party USB-C dock: TV video, **audio on the TV**, and **external controllers as Player 1** without redoing emulator setup every session.

This doc separates what Retroid already provides, what community tools add, what stays manual per emulator, and what might be automated later from a PC.

## Quick dock checklist

Run through this when you sit down at the TV:

| Step | Action |
|------|--------|
| 1 | Dock the Flip 2 (USB-C video dock or adapter that supports **1080p60**). |
| 2 | **Settings → Handheld Settings → Connect TV** — enable **Turn off handheld console's screen**, **No auto sleep**, and set **Please select the sound output when connected to DP** to **external / DisplayPort** (not internal speakers). |
| 3 | If audio still comes from the handheld, unplug any **USB controller from the dock hub** and pair the pad over **Bluetooth** instead (USB audio gadgets can steal routing). |
| 4 | For **Player 1 on an external pad** without per-game remapping, use **[DockPad](#tier-1-dockpad-system-wide-external--built-in)** or disable built-in controls (see [controller tiers](#controller-priority-when-docked)). |
| 5 | Connect USB or Bluetooth controller; open your game. |

Detailed sections below.

---

## Part 1: HDMI video and audio

### Expected behavior

- Video leaves the **front USB-C** port via DisplayPort Alt Mode (dock or adapter).
- When **Connect TV** audio is set correctly, sound should go to the **HDMI/DP sink** (TV or soundbar), and the handheld speakers should **not** be the primary output.
- Retroid documents this under **Handheld Settings → Connect TV**, including **Please select the sound output when connected to DP** ([Retro Handhelds Flip 2 setup](https://retrohandhelds.gg/retroid-pocket-flip-2-setup-guide/), [Flip 2 user manual](https://www.notice-facile.com/en/manual/2761070/retroid+pocket+flip+2)).

### Fix: sound still from the handheld while HDMI works

**1. Retroid sound output (do this first)**

1. Open **Settings**.
2. **Handheld Settings → Connect TV**.
3. Set **Please select the sound output when connected to DP** to route audio to the **external display** (wording may be “DP” / external — not the internal speaker).
4. Optionally enable **Turn off handheld console's screen** and **No auto sleep** so closing the lid does not stop TV play ([AverageTechNerds dock notes](https://averagetechnerds.com/retroid-pocket-flip-2-emulation-setup/)).

**2. USB controller on the dock hub hijacking audio**

Multiple users reported **no HDMI audio until a USB controller was unplugged from the dock**; after switching the pad to Bluetooth, TV audio worked ([r/retroid thread](https://www.reddit.com/r/retroid/comments/1mvoo2a/retroid_docked_to_tv_no_audio/)). If your dock passes USB hub + HDMI, try:

- Controller **directly** to the handheld’s USB-C when possible, or
- **Bluetooth** for the gamepad while HDMI carries audio only.

**3. Hardware path**

- Use a dock/cable that carries **DP + audio** (cheap adapters sometimes give video-only).
- Try another HDMI cable or port; some Flip 2 owners fixed silent DP with a different adapter ([r/Retroidpocketflip2](https://www.reddit.com/r/Retroidpocketflip2/comments/1wm3vx8/retroid_pocket_flip_2_no_audio_through_displayport/)).
- On the TV, disable conflicting **HDMI-CEC** or soundbar paths if you have ruled out the handheld.

**4. Volume**

- Raise **media volume** on the Retroid while docked; output device can be correct but quiet.

### Can a PC script force HDMI audio when docked?

**Not reliably today**, for reasons that matter if you want automation later:

| Approach | Automation potential | Notes |
|----------|---------------------|--------|
| **Handheld Settings → Connect TV** | Manual (OEM UI) | **Supported and intended** fix on Flip 2. |
| **Standard Android `adb shell cmd audio`** | Poor on Android 13 | No documented public subcommand to pick HDMI vs speaker for phones/handhelds. |
| **`AudioManager.setParameters` / HDMI device constants** | App only; vendor-specific | Needs an APK with permissions; empty or ignored on many devices ([Stack Overflow discussion](https://stackoverflow.com/questions/31909040/android-force-hdmi-audio)). |
| **Retroid “Run script as Root”** (Handheld Settings → Advanced) | Unknown / device-specific | Retroid exposes advanced entries on some firmware; undocumented for audio routing — treat as experimental only. |
| **DockPad** | Partial | Can automate **Connect TV → turn off handheld screen** after wake on Retroid; **not** a dedicated HDMI audio toggle ([DockPad README](https://github.com/Adonzin/DockPad)). |
| **This repo: `Test-RetroidDockConnection.ps1`** | Diagnostic only | With **USB or wireless debugging**, reports current audio policy and connected gamepads from the PC; does **not** change routing. |

**Conclusion:** Document and use **Connect TV → sound output when connected to DP**. A future **on-device** helper (Tasker/MacroDroid + Accessibility, or a small Retroid-aware APK) is more realistic than a Windows script “switching” HDMI audio without Retroid’s cooperation.

### PC diagnostic script (today)

With the Retroid connected and **USB debugging** or **wireless debugging** enabled:

```powershell
.\scripts\windows\Test-RetroidDockConnection.ps1
```

Use this to capture **audio routing** and **input device** state while reproducing the dock issue. Save the output if you open a Retroid support ticket or a GitHub issue in this repo.

---

## Part 2: Controller priority when docked

### The problem

Android sees **two gamepads**: the Flip 2’s built-in controls and your **USB/Bluetooth** pad. Emulators are usually configured for **built-in = Player 1**. When docked, you want the **external** pad to drive Player 1 (Switch-style), without:

- Disabling internal controls in three menus every time, and  
- Remapping **every emulator** (and undoing it for handheld play).

Community write-ups match this on Flip 2 and Pocket 5 ([r/EmulationOnAndroid](https://www.reddit.com/r/EmulationOnAndroid/comments/1wovjqk/is_there_a_way_to_make_docking_external/), [r/retroid](https://www.reddit.com/r/retroid/comments/1pcvho9/can_i_use_my_controller_as_player_one/)).

### Solution tiers (pick your workflow)

| Tier | Effort | Handheld ↔ dock swap | Best for |
|------|--------|----------------------|----------|
| **1. DockPad** | One-time app setup | External feeds **built-in input**; emulators unchanged | **Recommended** dock + couch play |
| **2. Quick Settings / OEM toggle** | Tap each dock session | Turn off internal gamepad | Simple, no extra APK |
| **3. Per-emulator profiles** | Per emulator, saved presets | Switch profile when docked | Fine-grained control |
| **4. padshift** (RP5-focused) | Install APK | BT connect → hand off P1 | Experimental on Flip 2 |
| **5. Retro Fighters Mantis (BT)** | Pair per [MANTIS-CONTROLLER.md](MANTIS-CONTROLLER.md) | Hardware pad only — emu P1 still needs DockPad or per-emulator setup |

Details: [DOCKED-CONTROLLERS.md](DOCKED-CONTROLLERS.md) (per-emulator tables) and [MANTIS-CONTROLLER.md](MANTIS-CONTROLLER.md) (Bluetooth + Mantis Buddy).

---

### Tier 1: DockPad (system-wide external → built-in)

**[DockPad](https://github.com/Adonzin/DockPad)** (rootless, community APK) routes **Player 1’s external controller** into the **same Linux input device** the built-in controls use, so Dolphin, RetroArch, NetherSX2, PPSSPP, etc. keep existing handheld mappings.

- **Tested on Retroid Pocket 5**; Flip 2 shares **Android 13 + SM8250** and Retroid input stack — community reports it working on other Retroid handhelds; **verify on your Flip 2**.
- **Players 2–4:** virtual devices (`DockPad Controller 2–4`) — configure **once** per emulator for multiplayer.
- **Dock extras:** Quick Settings tiles, optional **turn on when controller connects**, Retroid **handheld screen off after wake** when docked.
- **Caveats:** Some BT controller features (extra buttons, rumble on some 8BitDo models) never reach Android on Retroid; use DockPad’s button test and shortcuts.

Install and pairing: releases on the GitHub repo; wireless debugging pairing is walkthrough-guided inside the app.

---

### Tier 2: Disable built-in controls (OEM)

Fastest built-in option when you **don’t** use DockPad:

1. **Quick Settings** (notification shade): toggle **controller / controller style** to **disable internal controls** ([r/retroid suggestion](https://www.reddit.com/r/retroid/comments/1pcvho9/can_i_use_my_controller_as_player_one/)).
2. **Handheld Settings → Input → Input Control** — disable joystick or run handle test ([Flip 2 manual](https://www.notice-facile.com/en/manual/2761070/retroid+pocket+flip+2)).

Then connect the external pad; you may still need **one emulator profile** if the app cached the old device order.

**Undock:** turn internal controls back on the same way.

---

### Tier 3: Per-emulator Player 1 (documented defaults)

When DockPad is not an option, each emulator needs **Port 1 / Controller 1 → external device**. Use **saved profiles** (RetroArch remaps, DuckStation auto-map, etc.) so dock ↔ handheld is a profile switch, not a full remap.

See [DOCKED-CONTROLLERS.md](DOCKED-CONTROLLERS.md).

---

### Tier 4: padshift (experimental)

**[padshift](https://github.com/hamadrehman/padshift)** — small rootless Kotlin app aimed at **RP5**: when a Bluetooth controller connects, internal controls yield Player 1. Community-built and **narrowly tested**; treat Flip 2 as **try at your own risk** if DockPad does not fit.

---

### Tier 5: What does *not* solve emulator P1

- **Retro Fighters Mantis** pairing only connects the pad at the OS level; emulators may still treat built-in controls as Player 1 until you use **DockPad** or per-emulator device settings. See [MANTIS-CONTROLLER.md](MANTIS-CONTROLLER.md).
- **Mantis Gamepad Pro** (app) maps touch controls for **native Android games** — appendix in the same doc; not for Dolphin/RetroArch P1.
- **Retroid Game Assist** overlay — key mapping for touch; same limitation for standalone emulators.

---

## Multiplayer (Player 2–4)

Even with DockPad, **couch multiplayer** usually needs:

- DockPad players 2–4 assigned in emulator multiplayer menus **once**, or  
- Per-emulator port assignment (RetroArch Port 2 device index, etc.).

There is **no** known Flip 2-wide API to auto-map four pads across all emulators without a translation layer (DockPad is the closest).

---

## Automation roadmap (this repository)

What we can add over time:

| Item | Status | Notes |
|------|--------|--------|
| Dock checklist + audio/controller research | **Done** (this doc) | |
| `Test-RetroidDockConnection.ps1` | **Done** | ADB diagnostics from PC |
| Retroid Connect TV via ADB intents | **Blocked** | Needs firmware intent/settings keys |
| Tasker/MacroDroid “dock mode” profile export | **Future** | If community shares reliable triggers (USB host, display mirror) |
| Flip 2-validated DockPad section | **Community feedback** | Please report Flip 2 + dock + controller combos in issues |

---

## Recommended reading

| Doc | Contents |
|-----|----------|
| [DOCKED-CONTROLLERS.md](DOCKED-CONTROLLERS.md) | Per-emulator Player 1 settings, USB controller list |
| [MANTIS-CONTROLLER.md](MANTIS-CONTROLLER.md) | Mantis Gamepad Pro + Bluetooth on Retroid |
| [CONTROLLER-SETUP.md](CONTROLLER-SETUP.md) | Disable touch overlays for handheld play |
| [TROUBLESHOOTING.md](TROUBLESHOOTING.md) | Bluetooth not working, performance |

## External references

- [DockPad](https://github.com/Adonzin/DockPad) — external controllers as built-in input  
- [Retro Handhelds — Flip 2 setup](https://retrohandhelds.gg/retroid-pocket-flip-2-setup-guide/) — Connect TV and audio  
- [padshift](https://github.com/hamadrehman/padshift) — RP5 Bluetooth handoff (experimental elsewhere)