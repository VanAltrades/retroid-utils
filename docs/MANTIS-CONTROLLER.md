# Retro Fighters Mantis Controller on Retroid

This guide covers pairing and using the **Retro Fighters Mantis** wireless gamepad ([Retro Fighters product page](https://retrofighters.com/our-collection/mantis-mini-bluetooth/)) on the **Retroid Pocket Flip 2**.

**Name clash:** This is **not** the **Mantis Gamepad Pro** Android app (touch mapping). That app is documented in a separate section at the bottom.

For docked **emulator Player 1** (Dolphin, RetroArch, etc.), see [DOCK-QOL.md](DOCK-QOL.md) and [DOCKED-CONTROLLERS.md](DOCKED-CONTROLLERS.md) after you pair the pad.

---

## Official pairing modes (Retro Fighters quick start)

Per the [Mantis Wireless Gamepad instruction manual](https://manuals.plus/retro/mantis-wireless-gamepad-manual) (Retro Fighters quick start), each platform uses a **different button combo** and **LED color**:

| Platform | Enter pairing mode | LED while pairing |
|----------|-------------------|-------------------|
| **Android** | Hold **Circle (○)** + **Home** for **2 seconds** | **Green** flashing |
| PS4 | Hold **Home** for **2 seconds** | **Blue** flashing |
| Xbox / PC (Bluetooth) | Hold **Square (□)** + **Home** for **2 seconds** | **Red** flashing |

**On Retroid, always use the Android combo** (Circle + Home → green lights). Do not use the PS4-only or Xbox/PC combos unless you are intentionally pairing to those systems.

**PS4 first-time note (from manual):** The first time you pair to a **PS4**, connect with **USB-C** to the console before wireless pairing. This does **not** apply to Android/Retroid pairing.

### Button names on the Mantis (manual layout)

| Manual label | On the pad |
|--------------|------------|
| **Home** | Center PlayStation-style Home button |
| **Circle (“O”)** | Right face button (PlayStation Circle) |
| **Square** | Top face button |
| **Share** | Share (left of touchpad) |
| **Options** | Options (right of touchpad) |

Back of the controller: **P1** / **P2** programmable buttons, trigger stops, mode switch (PS4/PC), Xinput/Dinput switch (wired PC use).

---

## Pair with Retroid Pocket Flip 2 (Bluetooth)

1. On the Flip 2, turn **Bluetooth** on: **Settings → Bluetooth** (or **Connected devices**).
2. On the Mantis, enter **Android pairing mode**: hold **Circle + Home** for **2 seconds** until the LEDs flash **green**.
3. On the Retroid, wait for the controller to appear in the available device list (name varies; often includes “Mantis” or “Wireless Controller”).
4. Tap the entry to pair; accept any pairing prompt on the handheld.
5. When paired, LED behavior returns to normal per the manual (platform/mode dependent).

**Verify**

- Move around the **Android home screen** with the D-pad / stick.
- Optional: **Settings → Handheld Settings → Input → Input Control → handle test**.

**Dock tip:** If **HDMI video works but sound stays on the handheld**, a **USB** pad on the dock hub can steal audio routing. Prefer **Bluetooth** for the Mantis when using TV output ([DOCK-QOL.md](DOCK-QOL.md)).

**Wired USB-C:** With a cable to the Retroid or dock, the pad can work in wired mode. On **PC**, wired defaults to **Xinput** (manual); Android behavior depends on the USB port—Bluetooth is still the usual path for dock + TV.

---

## Power, reconnect, and reset (manual)

| Action | Steps (from Retro Fighters quick start) |
|--------|----------------------------------------|
| **Power off** | Hold **Home** for **5 seconds** |
| **Reconnect to last device** | While **off**, hold **Home** for **5 seconds** — reconnects to the **last paired device** (no new pairing scan) |
| **Factory-style reset** | Press the **top-left small button** on the front (manual: “reset your gamepad”) |

**Charging / battery (manual)**

- Low battery: white LED flashes slowly.
- Empty: gamepad shuts off automatically.
- Charging: white LED flashes while charging; **solid** when fully charged.

---

## Other manual features (optional)

### Back-button programming (on the Mantis itself)

Not the same as Android “Player 1” in emulators. This programs the physical **P1/P2** back paddles on the controller.

1. Press **top-right small button (program)** + **P** on the back **together**.
2. LED turns **purple** and flashes; motors rumble once (program mode).
3. Press the button(s) you want assigned to P1/P2 (up to **42** combinations per button per manual).
4. Press **P** again to save; motors rumble once; LEDs return to normal.

To **clear** a programmed back button: enter program mode the same way, then press **P** instead of a face button (per manual revision notes on the quick start sheet).

### Joystick calibration (only if sticks misbehave)

1. Gamepad **off**.
2. Hold **X + Share + Home** for **3 seconds** until **red** RGB indicates calibration mode.
3. Rotate **each stick** fully **3 times** at steady speed; press **L2/R2 triggers three times each**.
4. Press **Options** to exit; gamepad then turns off.

### PC Xinput / Dinput (wired to PC)

On PC, wired mode defaults to **Xinput** (red lights). Use the **switch on the back** for **Dinput** (green lights); motors rumble once when switching.

---

## Using the Mantis with emulators on Retroid

After Bluetooth pairing at the OS level:

- **Standalone emulators** see the pad as a standard Bluetooth gamepad. You may still need **Player 1 = external device** or **DockPad** when docked ([DOCK-QOL.md](DOCK-QOL.md)).
- **Motion, speaker, touchpad** on the Mantis are only fully supported in **PS4 mode** per the manual—not something Retroid emulators typically use.

---

## Troubleshooting

| Issue | Try |
|-------|-----|
| Retroid never sees the pad | Use **Circle + Home** (green), not Home-only (PS4/blue) |
| Paired before, won’t connect | Controller **off** → hold **Home 5 s** to reconnect to last device; or forget device in Android Bluetooth and pair again with Circle + Home |
| Wrong layout in emulators | Remap in the emulator, or use **DockPad** |
| Stick drift / odd sticks | Manual **joystick calibration** (above) |
| Pad acts dead | Charge via USB-C; check white LED behavior; try **top-left reset** |

---

## Reference

- [Retro Fighters Mantis — quick start / instruction manual](https://manuals.plus/retro/mantis-wireless-gamepad-manual) (pairing combos, LEDs, reset, calibration)
- [Retro Fighters — Mantis product page](https://retrofighters.com/our-collection/mantis-mini-bluetooth/)

---

## Appendix: Mantis Gamepad Pro (Android app)

**Mantis Gamepad Pro** ([Play Store](https://play.google.com/store/apps/details?id=app.mantispro.gamepad)) is unrelated to the Retro Fighters hardware. It maps **touch controls** for native Android games via **Mantis Buddy** (wireless debugging / overlay).

| Use the app | Do not use the app for |
|-------------|-------------------------|
| Play Store games with on-screen controls only | Replacing Retro Fighters BT pairing |
| Button mapping to touch targets | Emulator Player 1 when docked |

Brief setup: install app → enable **Developer options** → **USB debugging**, **Wireless debugging**, **Allow screen overlay on settings** → pair **Mantis Buddy** with the wireless debugging **pairing code** → add games in the app. Official walkthrough: [Mantis setup video](https://www.youtube.com/watch?v=tSw1Kx00khw).

For docked emulation, pair the **Retro Fighters controller** in Android Bluetooth (above) and configure emulators or **DockPad**—you do **not** need Mantis Gamepad Pro unless you play touch-only Android titles.