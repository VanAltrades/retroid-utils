# OpenABL Boot Configuration

OpenABL (Open Android Boot Loader) is a custom bootloader for Retroid devices that enables dual-booting between Android and custom operating systems like ROCKNIX.

## What is OpenABL?

OpenABL is flashed to the device's internal storage and provides:
- Boot menu for selecting operating systems
- Device model selection (important for display/hardware compatibility)
- Recovery options
- Boot priority configuration

## Accessing the OpenABL Menu

**Method 1: Button Combination**
- Power off the device completely
- Hold **Power + Volume Down** together
- Release when the OpenABL menu appears

**Method 2: From Android**
- If OpenABL is set to show on every boot, it will appear automatically

## Menu Options

### Device Model Selection

OpenABL shows a list of device models. For Retroid Pocket Flip 2:

| Option | Use When |
|--------|----------|
| **Retroid Pocket Flip2** | Standard Flip 2 with original display panel |
| **Retroid Pocket Flip2 Visionox** | 12GB RAM variant with Visionox display panel |

**Important:** Selecting the wrong model can cause display issues. If your screen doesn't work:
1. Access OpenABL menu
2. Try the other Flip2 variant
3. Reboot

### Boot Options

| Option | Description |
|--------|-------------|
| **Android** | Boot to stock Android OS |
| **ROCKNIX** / **Custom OS** | Boot to custom OS on microSD (if present) |
| **Recovery** | Enter Android recovery mode |
| **Fastboot** | Enter fastboot mode for flashing |

### Setting Default Boot OS

To change which OS boots automatically:

1. Access the OpenABL menu
2. Highlight your preferred OS (Android or Custom OS)
3. Press the button indicated to "Set as Default"
4. The device will now auto-boot to this OS

## After ROCKNIX Migration

Once you've migrated to Android and reformatted your microSD:

### What Happens
- The microSD no longer contains ROCKNIX boot files
- OpenABL will automatically boot to Android (no ROCKNIX to select)
- OpenABL remains installed in device flash (harmless)

### Options

**Option 1: Keep OpenABL (Recommended)**
- Leave it as-is
- Allows future dual-boot if you want to try another custom OS
- No downside to keeping it installed
- Brief menu flash on boot (or none if Android is default)

**Option 2: Set Android as Default**
1. Access OpenABL menu (Power + Volume Down)
2. Select Android
3. Set as default boot option
4. OpenABL will auto-boot Android without showing menu

**Option 3: Remove OpenABL (Advanced)**
- Requires flashing stock bootloader
- Not recommended unless you have a specific reason
- Instructions available on Retroid forums/wiki

## Troubleshooting

### Can't Access OpenABL Menu
- Ensure device is fully powered off (not just sleeping)
- Try holding Power + Volume Down before pressing power
- Hold both buttons until menu appears (5-10 seconds)

### Wrong Device Model Selected
Symptoms:
- Black/blank screen
- Display colors are wrong
- Touch doesn't work

Fix:
1. Power off completely (hold power 10+ seconds)
2. Access OpenABL menu
3. Select correct device model
4. Reboot

### OpenABL Stuck in Loop
If OpenABL keeps appearing and won't boot:
1. Try selecting Android explicitly
2. Set Android as default
3. If microSD is causing issues, remove it and boot without

### Display Issues After Boot
If screen works in OpenABL but not after booting:
- This is an OS issue, not OpenABL
- For Android: should work normally
- For custom OS: check OS-specific documentation

## Recovery Mode

If Android isn't booting correctly:

1. Access OpenABL menu
2. Select "Recovery"
3. Use recovery options:
   - Wipe cache partition
   - Factory reset (last resort)
   - Sideload updates

## Fastboot Mode

For advanced users who need to flash firmware:

1. Access OpenABL menu
2. Select "Fastboot"
3. Connect to PC via USB
4. Use `fastboot` commands from PC

**Warning:** Fastboot operations can brick your device if done incorrectly.

## Resources

- Retroid Pocket Flip 2 Wiki
- Retroid Discord community
- ROCKNIX Discord (for custom OS questions)
