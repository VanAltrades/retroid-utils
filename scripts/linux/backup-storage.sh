#!/bin/bash
#
# backup-storage.sh
# Backs up ROMs, saves, metadata, and emulator configs from a ROCKNIX storage partition.
#
# Usage: ./backup-storage.sh <mount_path> <destination>
# Example: ./backup-storage.sh /mnt/wsl/PHYSICALDRIVE2p2 /mnt/e/Flip2-Backup
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Print colored message
print_status() {
    echo -e "${CYAN}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[OK]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check arguments
if [ $# -lt 2 ]; then
    echo "Usage: $0 <mount_path> <destination>"
    echo ""
    echo "Arguments:"
    echo "  mount_path   - Path to mounted ROCKNIX storage (e.g., /mnt/wsl/PHYSICALDRIVE2p2)"
    echo "  destination  - Backup destination path (e.g., /mnt/e/Flip2-Backup)"
    echo ""
    echo "Example:"
    echo "  $0 /mnt/wsl/PHYSICALDRIVE2p2 /mnt/e/Flip2-Backup"
    exit 1
fi

MOUNT_PATH="$1"
DEST="$2"

# Validate mount path exists
if [ ! -d "$MOUNT_PATH" ]; then
    print_error "Mount path does not exist: $MOUNT_PATH"
    print_error "Make sure the ext4 partition is mounted via WSL."
    exit 1
fi

# Create destination directory
print_status "Creating backup destination: $DEST"
mkdir -p "$DEST"

echo ""
echo "========================================"
echo "  ROCKNIX Storage Backup"
echo "========================================"
echo ""
echo "Source:      $MOUNT_PATH"
echo "Destination: $DEST"
echo ""

# Function to copy directory with error handling
copy_dir() {
    local src="$1"
    local dst="$2"
    local name="$3"
    
    if [ -d "$src" ]; then
        print_status "Copying $name..."
        cp -rv "$src" "$dst" 2>/dev/null && print_success "$name copied" || print_warning "$name copy had issues"
    else
        print_warning "$name not found at $src (skipping)"
    fi
}

# ============================================
# 1. ROMs and Metadata
# ============================================
echo ""
print_status "=== ROMs and Metadata ==="

if [ -d "$MOUNT_PATH/roms" ]; then
    print_status "Copying ROMs directory (this may take a while)..."
    print_status "Includes: ROMs, gamelist.xml, images, videos, manuals"
    
    # Use rsync if available for better progress, otherwise cp
    if command -v rsync &> /dev/null; then
        rsync -av --progress "$MOUNT_PATH/roms/" "$DEST/roms/"
    else
        cp -rv "$MOUNT_PATH/roms" "$DEST/"
    fi
    
    print_success "ROMs directory copied"
else
    print_error "ROMs directory not found at $MOUNT_PATH/roms"
    print_error "Is this a valid ROCKNIX storage partition?"
    exit 1
fi

# ============================================
# 2. RetroArch Saves and States
# ============================================
echo ""
print_status "=== RetroArch Saves ==="

# Check common save locations
if [ -d "$MOUNT_PATH/roms/saves" ]; then
    copy_dir "$MOUNT_PATH/roms/saves" "$DEST/saves" "ROM saves folder"
fi

if [ -d "$MOUNT_PATH/roms/savestates" ]; then
    copy_dir "$MOUNT_PATH/roms/savestates" "$DEST/savestates" "ROM savestates folder"
fi

if [ -d "$MOUNT_PATH/.config/retroarch/saves" ]; then
    copy_dir "$MOUNT_PATH/.config/retroarch/saves" "$DEST/retroarch-saves" "RetroArch saves"
fi

if [ -d "$MOUNT_PATH/.config/retroarch/states" ]; then
    copy_dir "$MOUNT_PATH/.config/retroarch/states" "$DEST/retroarch-states" "RetroArch states"
fi

# ============================================
# 3. Standalone Emulator Saves
# ============================================
echo ""
print_status "=== Standalone Emulator Saves ==="

# PS2 (AetherSX2/PCSX2)
if [ -d "$MOUNT_PATH/.config/aethersx2/memcards" ]; then
    copy_dir "$MOUNT_PATH/.config/aethersx2/memcards" "$DEST/ps2-memcards" "PS2 memory cards (AetherSX2)"
elif [ -d "$MOUNT_PATH/.config/PCSX2/memcards" ]; then
    copy_dir "$MOUNT_PATH/.config/PCSX2/memcards" "$DEST/ps2-memcards" "PS2 memory cards (PCSX2)"
fi

# GameCube/Wii (Dolphin)
if [ -d "$MOUNT_PATH/.config/dolphin-emu/GC" ]; then
    copy_dir "$MOUNT_PATH/.config/dolphin-emu/GC" "$DEST/dolphin-gc" "GameCube saves"
fi

if [ -d "$MOUNT_PATH/.config/dolphin-emu/Wii" ]; then
    copy_dir "$MOUNT_PATH/.config/dolphin-emu/Wii" "$DEST/dolphin-wii" "Wii saves"
fi

# PSP (PPSSPP)
if [ -d "$MOUNT_PATH/.config/ppsspp/PSP/SAVEDATA" ]; then
    copy_dir "$MOUNT_PATH/.config/ppsspp/PSP/SAVEDATA" "$DEST/psp-saves" "PSP saves"
fi

# N64 (Mupen64Plus)
if [ -d "$MOUNT_PATH/.config/mupen64plus/save" ]; then
    copy_dir "$MOUNT_PATH/.config/mupen64plus/save" "$DEST/n64-saves" "N64 saves"
fi

# DraStic (NDS)
if [ -d "$MOUNT_PATH/.config/drastic/backup" ]; then
    copy_dir "$MOUNT_PATH/.config/drastic/backup" "$DEST/nds-saves" "NDS saves (DraStic)"
fi

# ============================================
# 4. Summary
# ============================================
echo ""
echo "========================================"
print_success "Backup Complete!"
echo "========================================"
echo ""
echo "Backed up to: $DEST"
echo ""

# Show what was backed up
print_status "Contents:"
ls -la "$DEST"

echo ""
print_status "Total size:"
du -sh "$DEST"

echo ""
print_status "Next steps:"
echo "  1. Verify the backup contents"
echo "  2. Run compare-backups.sh to check for missing ROMs"
echo "  3. Format your microSD as exFAT"
echo "  4. Copy the library to the formatted microSD"
