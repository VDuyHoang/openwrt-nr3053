#!/bin/bash
# Usage: config.sh --snapshot [openwrt_working_tree]
set -euo pipefail
snapshot=0
WRTDIR=$PWD

while [[ $# -gt 0 ]]; do
    case "$1" in
        --snapshot)
            snapshot=1
            shift
        ;;
        *)
            WRTDIR="$1"
            shift
        ;;
    esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OVERLAY_DIR="$SCRIPT_DIR/overlays"

if [ ! -d "$WRTDIR/target" ]; then
    echo "Not an OpenWrt directory: $WRTDIR" >&2
    exit 1
fi

# Sync target overlay and rootfs files
cp -a "$OVERLAY_DIR/target/." "$WRTDIR/target/"
mkdir -p "$WRTDIR/files"
cp -a "$OVERLAY_DIR/files/." "$WRTDIR/files/"

function patch(){
    local src_patch="$1"
    local dst_patch="$2"
    shopt -s nullglob
    for file in "$src_patch/"*.patch; do
        if git -C "$dst_patch" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
            if git -C "$dst_patch" apply --check "$file" >/dev/null 2>&1; then
                git -C "$dst_patch" apply "$file"
            else
                echo "Skipping already-applied patch: $(basename "$file")"
            fi
        else
            patch -d "$dst_patch" -p1 -N -i "$file"
        fi
    done
}
# Apply patches only if not already applied
patch "$SCRIPT_DIR/patches" "$WRTDIR"
[[ $snapshot -eq 1 ]] && patch "$SCRIPT_DIR/patches/snapshot" "$WRTDIR"
cp "$SCRIPT_DIR/nr3053.base.config" "$WRTDIR/.config"
[[ $snapshot -eq 1 ]] && cat "$SCRIPT_DIR/nr3053.snapshot.config" >> "$WRTDIR/.config"
exit 0