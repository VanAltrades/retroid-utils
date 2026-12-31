#!/bin/bash
#
# compare-backups.sh
# Compares two ROM directories to find missing titles.
#
# Usage: ./compare-backups.sh <source_dir> <dest_dir>
# Example: ./compare-backups.sh /mnt/e/ROM-Backups /mnt/e/Flip2-Backup/roms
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

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check arguments
if [ $# -lt 2 ]; then
    echo "Usage: $0 <source_dir> <dest_dir>"
    echo ""
    echo "Compares two ROM directories to find files in SOURCE that are missing from DEST."
    echo "Comparison is done by base filename (ignoring extensions) to handle zip vs unzipped ROMs."
    echo ""
    echo "Arguments:"
    echo "  source_dir  - Directory containing your ROM backup/zips (e.g., /mnt/e/ROM-Backups)"
    echo "  dest_dir    - Directory containing extracted ROMs (e.g., /mnt/e/Flip2-Backup/roms)"
    echo ""
    echo "Example:"
    echo "  $0 /mnt/e/ROM-Backups /mnt/e/Flip2-Backup/roms > missing-roms.txt"
    exit 1
fi

SOURCE="$1"
DEST="$2"

# Validate paths
if [ ! -d "$SOURCE" ]; then
    print_error "Source directory does not exist: $SOURCE"
    exit 1
fi

if [ ! -d "$DEST" ]; then
    print_error "Destination directory does not exist: $DEST"
    exit 1
fi

echo ""
echo "========================================"
echo "  ROM Collection Comparison"
echo "========================================"
echo ""
echo "Source (backup): $SOURCE"
echo "Destination:     $DEST"
echo ""

total_missing=0
total_systems=0

# Function to get base names without extensions
get_basenames() {
    local dir="$1"
    if [ -d "$dir" ]; then
        find "$dir" -maxdepth 1 -type f | while read -r file; do
            basename "$file" | sed 's/\.[^.]*$//'
        done | sort -u
    fi
}

# Iterate through system folders in destination
for dest_system in "$DEST"/*/; do
    if [ ! -d "$dest_system" ]; then
        continue
    fi
    
    system_name=$(basename "$dest_system")
    
    # Skip special folders
    if [[ "$system_name" == "saves" || "$system_name" == "savestates" || "$system_name" == "images" || "$system_name" == "videos" || "$system_name" == "manuals" ]]; then
        continue
    fi
    
    source_system="$SOURCE/$system_name"
    
    if [ -d "$source_system" ]; then
        ((total_systems++))
        
        # Get file lists
        source_files=$(mktemp)
        dest_files=$(mktemp)
        
        get_basenames "$source_system" > "$source_files"
        get_basenames "$dest_system" > "$dest_files"
        
        # Find files in source that are not in dest
        missing=$(comm -23 "$source_files" "$dest_files")
        
        if [ -n "$missing" ]; then
            missing_count=$(echo "$missing" | wc -l)
            ((total_missing += missing_count))
            
            echo -e "${YELLOW}=== $system_name ===${NC}"
            echo "$missing" | while read -r rom; do
                echo "  - $rom"
            done
            echo ""
        fi
        
        rm -f "$source_files" "$dest_files"
    fi
done

# Also check for system folders in source that don't exist in dest
echo ""
print_status "Checking for system folders in source not in destination..."

for source_system in "$SOURCE"/*/; do
    if [ ! -d "$source_system" ]; then
        continue
    fi
    
    system_name=$(basename "$source_system")
    dest_system="$DEST/$system_name"
    
    if [ ! -d "$dest_system" ]; then
        file_count=$(find "$source_system" -maxdepth 1 -type f | wc -l)
        if [ "$file_count" -gt 0 ]; then
            print_warning "System folder '$system_name' exists in source but not in destination ($file_count files)"
        fi
    fi
done

# Summary
echo ""
echo "========================================"
echo "  Summary"
echo "========================================"
echo ""

if [ "$total_missing" -eq 0 ]; then
    print_success "All ROMs from source are present in destination!"
else
    print_warning "Found $total_missing potentially missing ROMs across $total_systems systems"
    echo ""
    echo "To resolve:"
    echo "  1. Extract missing ROMs from your backup zips"
    echo "  2. Copy them to the appropriate system folder in $DEST"
fi
