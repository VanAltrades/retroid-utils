#!/bin/bash
#
# organize-roms.sh
# Organizes ROMs into ES-DE compatible folder structure.
#
# Usage: ./organize-roms.sh <source_dir> <dest_dir>
# Example: ./organize-roms.sh /mnt/e/Unsorted-ROMs /mnt/e/Flip2-Backup/roms
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${CYAN}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[OK]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# ES-DE standard system folder names and their file extensions
declare -A SYSTEM_EXTENSIONS=(
    ["gba"]=".gba .zip .7z"
    ["gbc"]=".gbc .zip .7z"
    ["gb"]=".gb .zip .7z"
    ["nes"]=".nes .zip .7z .fds"
    ["snes"]=".sfc .smc .zip .7z"
    ["n64"]=".n64 .z64 .v64 .zip .7z"
    ["nds"]=".nds .zip .7z"
    ["3ds"]=".3ds .cia .cxi .app"
    ["psx"]=".cue .bin .chd .pbp .iso .m3u"
    ["ps2"]=".iso .chd .cso .gz"
    ["psp"]=".iso .cso .pbp"
    ["gc"]=".iso .gcz .rvz .ciso .gcm"
    ["wii"]=".iso .wbfs .rvz .ciso"
    ["genesis"]=".md .gen .bin .zip .7z"
    ["megadrive"]=".md .gen .bin .zip .7z"
    ["sega32x"]=".32x .zip .7z"
    ["segacd"]=".cue .bin .chd .iso"
    ["dreamcast"]=".cdi .gdi .chd"
    ["saturn"]=".cue .bin .chd .iso"
    ["mastersystem"]=".sms .zip .7z"
    ["gamegear"]=".gg .zip .7z"
    ["ngp"]=".ngp .ngc .zip .7z"
    ["ngpc"]=".ngp .ngc .zip .7z"
    ["wonderswan"]=".ws .zip .7z"
    ["wonderswancolor"]=".wsc .zip .7z"
    ["pcengine"]=".pce .cue .chd .zip .7z"
    ["atari2600"]=".a26 .bin .zip .7z"
    ["atari5200"]=".a52 .bin .zip .7z"
    ["atari7800"]=".a78 .bin .zip .7z"
    ["lynx"]=".lnx .zip .7z"
    ["jaguar"]=".j64 .jag .zip .7z"
    ["mame"]=".zip .7z"
    ["fbneo"]=".zip .7z"
    ["scummvm"]=".scummvm"
    ["dos"]=".exe .com .bat .dosz"
)

# Check arguments
if [ $# -lt 2 ]; then
    echo "Usage: $0 <source_dir> <dest_dir>"
    echo ""
    echo "Organizes ROMs into ES-DE compatible folder structure based on file extension."
    echo ""
    echo "Arguments:"
    echo "  source_dir  - Directory containing unsorted ROMs"
    echo "  dest_dir    - Destination ROM directory (e.g., /mnt/e/Flip2-Backup/roms)"
    echo ""
    echo "Supported systems:"
    for system in "${!SYSTEM_EXTENSIONS[@]}"; do
        echo "  $system: ${SYSTEM_EXTENSIONS[$system]}"
    done | sort
    exit 1
fi

SOURCE="$1"
DEST="$2"

# Validate paths
if [ ! -d "$SOURCE" ]; then
    print_error "Source directory does not exist: $SOURCE"
    exit 1
fi

mkdir -p "$DEST"

echo ""
echo "========================================"
echo "  ROM Organizer"
echo "========================================"
echo ""
echo "Source:      $SOURCE"
echo "Destination: $DEST"
echo ""

# Function to get system by extension
get_system_for_extension() {
    local ext="$1"
    ext=$(echo "$ext" | tr '[:upper:]' '[:lower:]')
    
    for system in "${!SYSTEM_EXTENSIONS[@]}"; do
        if [[ "${SYSTEM_EXTENSIONS[$system]}" == *"$ext"* ]]; then
            echo "$system"
            return
        fi
    done
    echo ""
}

# Process files
processed=0
skipped=0
unknown=0

find "$SOURCE" -type f | while read -r file; do
    filename=$(basename "$file")
    ext=".$(echo "${filename##*.}" | tr '[:upper:]' '[:lower:]')"
    
    system=$(get_system_for_extension "$ext")
    
    if [ -n "$system" ]; then
        dest_dir="$DEST/$system"
        mkdir -p "$dest_dir"
        
        if [ ! -f "$dest_dir/$filename" ]; then
            cp -v "$file" "$dest_dir/"
            ((processed++))
        else
            print_warning "Skipping duplicate: $filename"
            ((skipped++))
        fi
    else
        print_warning "Unknown extension: $ext ($filename)"
        ((unknown++))
    fi
done

echo ""
echo "========================================"
echo "  Complete"
echo "========================================"
echo ""
echo "Processed: $processed files"
echo "Skipped:   $skipped duplicates"
echo "Unknown:   $unknown files with unrecognized extensions"
