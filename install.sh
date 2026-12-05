#!/usr/bin/env bash
#
# install.sh — get and use the CyDev OS ISO.
#
# Usage:
#   ./install.sh                 Download and verify the ISO
#   ./install.sh --iso DIR       Download to DIR
#   ./install.sh --usb /dev/sdX  Write the ISO to a USB device (destructive)
#   ./install.sh --vm            Boot the ISO in QEMU
#   ./install.sh --check         Verify an already downloaded ISO
#   ./install.sh --mirror URL    Use a custom ISO mirror
#
# The ISO is distributed from a mirror (SourceForge / Internet Archive /
# Google Drive) because GitHub release assets are limited to 2 GiB.
# Override the default with CYDEV_ISO_URL.
#
set -euo pipefail

ISO_NAME="CyDev-OS-44-x86_64.iso"
ISO_URL="${CYDEV_ISO_URL:-https://sourceforge.net/projects/hiphiphore-cydev-os44/files/${ISO_NAME}/download}"
SUMS_URL="${CYDEV_SUMS_URL:-https://sourceforge.net/projects/hiphiphore-cydev-os44/files/SHA256SUMS/download}"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/cydev"
MODE="download"
TARGET=""

log()  { printf '\033[1;32m[CyDev]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[CyDev]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[CyDev]\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
    sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
    exit 0
}

while [ $# -gt 0 ]; do
    case "$1" in
        --iso) MODE="download"; [ $# -ge 2 ] && { TARGET="$2"; shift; } ;;
        --usb) MODE="usb"; TARGET="${2:-}"; [ -n "$TARGET" ] || die "--usb needs a device, e.g. /dev/sdb"; shift ;;
        --vm) MODE="vm" ;;
        --check) MODE="check" ;;
        --mirror) ISO_URL="${2:-}"; [ -n "$ISO_URL" ] || die "--mirror needs a URL"; shift ;;
        -h|--help) usage ;;
        *) die "Unknown option: $1 (use --help)" ;;
    esac
    shift
done

need() { command -v "$1" >/dev/null 2>&1 || die "Missing command: $1"; }
need curl
need sha256sum

if [ "$MODE" = "download" ] && [ -n "$TARGET" ]; then
    CACHE_DIR="$TARGET"
fi
mkdir -p "$CACHE_DIR"
ISO_PATH="$CACHE_DIR/$ISO_NAME"

download() {
    [ -f "$ISO_PATH" ] && { log "ISO already present: $ISO_PATH"; return; }
    log "Downloading ISO from $ISO_URL"
    if ! curl -fL --progress-bar -o "$ISO_PATH.part" "$ISO_URL"; then
        rm -f "$ISO_PATH.part"
        die "Download failed. Set CYDEV_ISO_URL to a working mirror (Google Drive/SourceForge/etc)."
    fi
    mv "$ISO_PATH.part" "$ISO_PATH"
}

verify() {
    local sums="$CACHE_DIR/SHA256SUMS"
    if [ ! -f "$sums" ]; then
        curl -fLs -o "$sums" "$SUMS_URL" 2>/dev/null || true
    fi
    if [ -f "$sums" ] && grep -q "$ISO_NAME" "$sums"; then
        log "Verifying SHA256"
        ( cd "$CACHE_DIR" && grep " $ISO_NAME\$" "$sums" | sha256sum -c - )
    else
        warn "SHA256SUMS not available; computing checksum:"
        ( cd "$CACHE_DIR" && sha256sum "$ISO_NAME" )
        warn "Compare it with the checksum published on the download page."
    fi
}

suda() {
    if [ "$(id -u)" -eq 0 ]; then "$@"; else sudo "$@"; fi
}

case "$MODE" in
    download)
        download
        verify
        log "ISO ready: $ISO_PATH"
        echo "  Write to USB : ./install.sh --usb /dev/sdX"
        echo "  Boot in QEMU : ./install.sh --vm"
        ;;
    check)
        [ -f "$ISO_PATH" ] || die "ISO not found: $ISO_PATH"
        verify
        ;;
    usb)
        [ -b "$TARGET" ] || die "Not a block device: $TARGET"
        download
        verify
        if lsblk -no MOUNTPOINT "$TARGET" 2>/dev/null | grep -q .; then
            die "$TARGET has mounted partitions. Unmount them first."
        fi
        warn "ALL DATA ON $TARGET WILL BE ERASED."
        read -r -p "Type WRITE to continue: " confirm
        [ "$confirm" = "WRITE" ] || die "Aborted."
        log "Writing $ISO_PATH to $TARGET"
        suda dd if="$ISO_PATH" of="$TARGET" bs=8M status=progress oflag=sync
        sudo sync
        log "Done. You can now boot from $TARGET."
        ;;
    vm)
        command -v qemu-system-x86_64 >/dev/null 2>&1 || die "qemu-system-x86_64 not found"
        download
        verify
        QEMU_ARGS=(-m 4096 -smp 2 -cdrom "$ISO_PATH" -boot d -nic user)
        if [ -e /dev/kvm ] && [ -r /dev/kvm ] && [ -w /dev/kvm ]; then
            QEMU_ARGS+=(-enable-kvm)
        else
            warn "KVM not available; using software emulation (slow)."
        fi
        log "Booting CyDev OS in QEMU"
        exec qemu-system-x86_64 "${QEMU_ARGS[@]}"
        ;;
esac
