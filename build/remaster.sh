#!/usr/bin/env bash
#
# build/remaster.sh — CyDev OS remastering pipeline.
#
# Takes the official Fedora Live ISO, extracts the live root filesystem
# (EROFS on Fedora 44), installs the CyDev package set, applies branding
# and scripts, rebuilds the filesystem and repacks a bootable ISO with
# xorriso while preserving the original El Torito/GPT boot setup.
#
# Usage:
#   sudo ./build/remaster.sh                 # full build (reuses extracted rootfs)
#   sudo ./build/remaster.sh --skip-install  # branding-only rebuild
#   sudo ./build/remaster.sh --fresh         # force re-extract the base filesystem
#   sudo ./build/remaster.sh --clean         # wipe work dir first
#   BASE_ISO=/path/to.iso sudo ./build/remaster.sh
#
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="$PROJECT_DIR/build/work"
ROOTFS="$WORK_DIR/rootfs"
SQFS_IMG="$WORK_DIR/squashfs.img"
NEW_SQFS="$WORK_DIR/squashfs-new.img"
GRUB_CFG="$WORK_DIR/grub.cfg"
UEFI_CFG="$WORK_DIR/uefi-grub.cfg"
UEFI_PATCHED="$WORK_DIR/uefi-grub-patched.cfg"
OUT_DIR="$PROJECT_DIR/output"
OUT_ISO="$OUT_DIR/CyDev-OS-44-x86_64.iso"
VOLID="CYDEV_OS"
RELEASEVER="44"

SKIP_INSTALL=0
CLEAN=0
FRESH=0

for arg in "$@"; do
    case "$arg" in
        --skip-install) SKIP_INSTALL=1 ;;
        --fresh) FRESH=1 ;;
        --clean) CLEAN=1; FRESH=1 ;;
        -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
        *) echo "Unknown option: $arg" >&2; exit 2 ;;
    esac
done

log()  { printf '\n\033[1;32m[CyDev]\033[0m %s\n' "$*"; }
warn() { printf '\n\033[1;33m[CyDev]\033[0m %s\n' "$*" >&2; }
die()  { printf '\n\033[1;31m[CyDev]\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || die "Run as root: sudo $0 $*"

for tool in xorriso fsck.erofs mkfs.erofs dnf chroot mount file sha256sum; do
    command -v "$tool" >/dev/null 2>&1 || die "Missing tool: $tool (dnf install erofs-utils xorriso)"
done

if [ -z "${BASE_ISO:-}" ]; then
    BASE_ISO="$(find "$PROJECT_DIR/iso" -maxdepth 1 -type f -name 'Fedora-*-Live-*.iso' | sort | head -1)"
fi
[ -n "${BASE_ISO:-}" ] && [ -f "$BASE_ISO" ] || die "Base ISO not found. Put a Fedora Live ISO in iso/ or set BASE_ISO=."
BASE_ISO="$(readlink -f "$BASE_ISO")"

log "Base ISO : $BASE_ISO"
log "Work dir : $WORK_DIR"
log "Output   : $OUT_ISO"

if [ "$CLEAN" -eq 1 ]; then
    log "Cleaning work directory"
    umount -R "$ROOTFS" 2>/dev/null || true
    rm -rf "$WORK_DIR"
fi
mkdir -p "$WORK_DIR" "$OUT_DIR"

cleanup() {
    for m in dev/pts dev proc sys; do
        if mountpoint -q "$ROOTFS/$m" 2>/dev/null; then
            umount -R "$ROOTFS/$m" 2>/dev/null || true
        fi
    done
}
trap cleanup EXIT

# ---------------------------------------------------------------------------
# 1. Extract the live filesystem and the boot menu from the base ISO
# ---------------------------------------------------------------------------
if [ ! -f "$SQFS_IMG" ]; then
    log "Extracting LiveOS/squashfs.img"
    xorriso -osirrox on -indev "$BASE_ISO" -extract /LiveOS/squashfs.img "$SQFS_IMG"
fi
if [ ! -f "$GRUB_CFG" ]; then
    log "Extracting GRUB menu"
    xorriso -osirrox on -indev "$BASE_ISO" -extract /boot/grub2/grub.cfg "$GRUB_CFG"
fi
if [ ! -f "$UEFI_CFG" ]; then
    log "Extracting UEFI GRUB menu (may be absent)"
    xorriso -osirrox on -indev "$BASE_ISO" -extract /EFI/BOOT/grub.cfg "$UEFI_CFG" 2>/dev/null || true
fi

FS_TYPE="$(file -b "$SQFS_IMG")"
log "Live filesystem: $FS_TYPE"

# ---------------------------------------------------------------------------
# 2. Unpack the live root filesystem
# ---------------------------------------------------------------------------
if [ "$FRESH" -eq 0 ] && [ -d "$ROOTFS" ] && [ -f "$ROOTFS/etc/os-release" ]; then
    log "Reusing existing rootfs: $ROOTFS (use --fresh to re-extract)"
else
    log "Unpacking live root filesystem"
    rm -rf "$ROOTFS"
    mkdir -p "$ROOTFS"
    case "$FS_TYPE" in
        *EROFS*)
            fsck.erofs --extract="$ROOTFS" --xattrs --preserve --overwrite "$SQFS_IMG"
            ;;
        *Squashfs*|*squashfs*)
            unsquashfs -d "$ROOTFS" "$SQFS_IMG"
            ;;
        *)
            die "Unsupported live filesystem: $FS_TYPE"
            ;;
    esac
fi

# ---------------------------------------------------------------------------
# 3. Install the CyDev package set (inside a chroot)
# ---------------------------------------------------------------------------
if [ "$SKIP_INSTALL" -eq 0 ]; then
    log "Binding /proc, /sys, /dev and preparing DNS"
    mount --bind /proc "$ROOTFS/proc"
    mount --bind /sys "$ROOTFS/sys"
    mount --bind /dev "$ROOTFS/dev"
    mkdir -p "$ROOTFS/dev/pts"
    mount --bind /dev/pts "$ROOTFS/dev/pts" 2>/dev/null || true

    RESOLV_BACKUP=""
    if [ -L "$ROOTFS/etc/resolv.conf" ] || [ -f "$ROOTFS/etc/resolv.conf" ]; then
        RESOLV_BACKUP="$(mktemp)"
        cp -a "$ROOTFS/etc/resolv.conf" "$RESOLV_BACKUP" 2>/dev/null || true
    fi
    rm -f "$ROOTFS/etc/resolv.conf"
    cp /etc/resolv.conf "$ROOTFS/etc/resolv.conf"

    if grep -qE '^[[:space:]]*code([[:space:]]|$)' "$PROJECT_DIR/packages/cydev-packages.txt"; then
        log "Configuring Microsoft VS Code repository"
        install -d "$ROOTFS/etc/yum.repos.d" "$ROOTFS/etc/pki/rpm-gpg"
        if [ ! -s "$WORK_DIR/microsoft.asc" ]; then
            curl -fsSL "https://packages.microsoft.com/keys/microsoft.asc" \
                -o "$WORK_DIR/microsoft.asc"
        fi
        install -Dm644 "$WORK_DIR/microsoft.asc" \
            "$ROOTFS/etc/pki/rpm-gpg/RPM-GPG-KEY-microsoft"
        cat > "$ROOTFS/etc/yum.repos.d/vscode.repo" <<'EOF'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
autorefresh=1
type=rpm-md
gpgcheck=1
gpgkey=file:///etc/pki/rpm-gpg/RPM-GPG-KEY-microsoft
EOF
        chroot "$ROOTFS" rpm --import /etc/pki/rpm-gpg/RPM-GPG-KEY-microsoft \
            >/dev/null 2>&1 || true
    fi

    if grep -qE '^[[:space:]]*proton-vpn-gnome-desktop([[:space:]]|$)' \
        "$PROJECT_DIR/packages/cydev-packages.txt"; then
        log "Configuring Proton VPN repository"
        PROTON_BASE="https://repo.protonvpn.com/fedora-44-stable"
        PROTON_REL="$WORK_DIR/protonvpn-stable-release.noarch.rpm"
        if [ ! -s "$PROTON_REL" ]; then
            curl -fsSL \
                "$PROTON_BASE/protonvpn-stable-release/protonvpn-stable-release-1.0.3-1.noarch.rpm" \
                -o "$PROTON_REL" || true
        fi
        if [ -s "$PROTON_REL" ]; then
            install -Dm644 "$PROTON_REL" \
                "$ROOTFS/tmp/protonvpn-stable-release.noarch.rpm"
            chroot "$ROOTFS" dnf -y install \
                /tmp/protonvpn-stable-release.noarch.rpm >/dev/null 2>&1 || true
            rm -f "$ROOTFS/tmp/protonvpn-stable-release.noarch.rpm"
        fi
        if [ ! -f "$ROOTFS/etc/yum.repos.d/protonvpn-stable.repo" ] && \
           [ ! -f "$ROOTFS/etc/yum.repos.d/protonvpn.repo" ]; then
            cat > "$ROOTFS/etc/yum.repos.d/protonvpn.repo" <<'EOF'
[protonvpn]
name=ProtonVPN
baseurl=https://repo.protonvpn.com/fedora-44-stable
enabled=1
gpgcheck=0
EOF
        fi
    fi

    PKGS="$(grep -vE '^[[:space:]]*(#|$)' "$PROJECT_DIR/packages/cydev-packages.txt" | tr '\n' ' ')"
    log "Installing packages (this can take a while)"
    chroot "$ROOTFS" /usr/bin/env \
        dnf -y --releasever="$RELEASEVER" \
        --setopt=install_weak_deps=False \
        install $PKGS

    log "Cleaning package caches"
    chroot "$ROOTFS" dnf clean all >/dev/null 2>&1 || true

    rm -f "$ROOTFS/etc/resolv.conf"
    if [ -n "$RESOLV_BACKUP" ] && [ -s "$RESOLV_BACKUP" ]; then
        cp -a "$RESOLV_BACKUP" "$ROOTFS/etc/resolv.conf" 2>/dev/null || true
    else
        ln -sf /run/systemd/resolve/stub-resolv.conf "$ROOTFS/etc/resolv.conf"
    fi
    rm -f "$RESOLV_BACKUP"
fi

# ---------------------------------------------------------------------------
# 4. Apply branding, configuration and custom scripts
# ---------------------------------------------------------------------------
log "Applying CyDev OS branding and configuration"
install -Dm644 "$PROJECT_DIR/branding/os-release"        "$ROOTFS/etc/os-release"
install -Dm644 "$PROJECT_DIR/branding/os-release"        "$ROOTFS/usr/lib/os-release"
# Keep the traditional *-release file in its expected one-line format so
# Anaconda and other tools that parse it keep working.
printf 'CyDev OS release 1.0 (Genesis)\n' > "$ROOTFS/etc/fedora-release"
ln -sf /etc/fedora-release "$ROOTFS/etc/system-release"
ln -sf /etc/fedora-release "$ROOTFS/etc/redhat-release"
install -Dm644 "$PROJECT_DIR/branding/issue"             "$ROOTFS/etc/issue"
install -Dm644 "$PROJECT_DIR/branding/motd"              "$ROOTFS/etc/motd"
install -Dm644 "$PROJECT_DIR/branding/banner.txt"        "$ROOTFS/usr/share/cydev/banner.txt"
install -Dm644 "$PROJECT_DIR/branding/fastfetch-logo.txt" "$ROOTFS/usr/share/cydev/fastfetch-logo.txt"
install -Dm644 "$PROJECT_DIR/configs/fastfetch/config.jsonc" "$ROOTFS/usr/share/cydev/fastfetch.jsonc"
install -Dm644 "$PROJECT_DIR/configs/fastfetch/config.jsonc" "$ROOTFS/etc/fastfetch/config.jsonc"
install -Dm644 "$PROJECT_DIR/configs/fastfetch/config.jsonc" "$ROOTFS/etc/skel/.config/fastfetch/config.jsonc"
install -Dm644 "$PROJECT_DIR/assets/wallpapers/cydev-wallpaper.png" \
    "$ROOTFS/usr/share/backgrounds/cydev/cydev-wallpaper.png"
install -Dm644 "$PROJECT_DIR/assets/wallpapers/cydev-wallpaper.svg" \
    "$ROOTFS/usr/share/backgrounds/cydev/cydev-wallpaper.svg"
# Extra wallpapers placed by the user under configs/wallpapers/
if [ -d "$PROJECT_DIR/configs/wallpapers" ]; then
    install -d "$ROOTFS/usr/share/backgrounds/cydev" \
        "$ROOTFS/etc/skel/Pictures/Wallpapers"
    for img in "$PROJECT_DIR/configs/wallpapers"/*; do
        [ -f "$img" ] || continue
        install -Dm644 "$img" "$ROOTFS/usr/share/backgrounds/cydev/$(basename "$img")"
        install -Dm644 "$img" "$ROOTFS/etc/skel/Pictures/Wallpapers/$(basename "$img")"
    done
fi
install -Dm644 "$PROJECT_DIR/branding/logos/cydev-logo.png" \
    "$ROOTFS/usr/share/pixmaps/cydev-logo.png"
install -Dm644 "$PROJECT_DIR/branding/logos/cydev-logo.svg" \
    "$ROOTFS/usr/share/icons/hicolor/scalable/apps/cydev-logo.svg"

install -Dm755 "$PROJECT_DIR/scripts/cy-audit"   "$ROOTFS/usr/local/bin/cy-audit"
install -Dm755 "$PROJECT_DIR/scripts/cy-welcome" "$ROOTFS/usr/local/bin/cy-welcome"
install -Dm755 "$PROJECT_DIR/scripts/cy-about"   "$ROOTFS/usr/local/bin/cy-about"
install -Dm755 "$PROJECT_DIR/scripts/cy-fx"      "$ROOTFS/usr/local/bin/cy-fx"
install -Dm755 "$PROJECT_DIR/scripts/cy-install" "$ROOTFS/usr/local/bin/cy-install"
install -Dm644 "$PROJECT_DIR/configs/applications/cydev-install.desktop" \
    "$ROOTFS/usr/share/applications/cydev-install.desktop"
install -Dm755 "$PROJECT_DIR/scripts/cydev-menu" "$ROOTFS/usr/local/bin/cydev-menu"

install -Dm644 "$PROJECT_DIR/configs/niri/config.kdl" \
    "$ROOTFS/etc/skel/.config/niri/config.kdl"
install -Dm644 "$PROJECT_DIR/configs/kitty/kitty.conf" \
    "$ROOTFS/etc/skel/.config/kitty/kitty.conf"
install -Dm755 "$PROJECT_DIR/configs/noctalia/apply.sh" \
    "$ROOTFS/etc/skel/.config/noctalia/apply.sh"
install -Dm644 "$PROJECT_DIR/configs/cool-retro-term/README.md" \
    "$ROOTFS/usr/share/doc/cydev/cool-retro-term.md"

# SDDM login theme (Echo) and its background.
install -d "$ROOTFS/usr/share/sddm/themes/echo-sddm"
cp -a "$PROJECT_DIR/configs/sddm/echo-sddm/." \
    "$ROOTFS/usr/share/sddm/themes/echo-sddm/"
chmod -R 755 "$ROOTFS/usr/share/sddm/themes/echo-sddm"

# A live session should always have a wallpaper, even before user art loads.
if [ ! -s "$ROOTFS/usr/share/backgrounds/cydev/cydev-wallpaper.png" ] && \
   [ -f "$ROOTFS/usr/share/noctalia/assets/noctalia-wallpaper.png" ]; then
    ln -sf /usr/share/noctalia/assets/noctalia-wallpaper.png \
        "$ROOTFS/usr/share/backgrounds/cydev/cydev-wallpaper.png"
fi

rm -rf "$ROOTFS/tmp"/*
install -Dm755 "$PROJECT_DIR/build/post-config.sh" "$ROOTFS/tmp/cydev-post.sh"
log "Running post-configuration"
chroot "$ROOTFS" /bin/bash /tmp/cydev-post.sh
rm -f "$ROOTFS/tmp/cydev-post.sh"

# ---------------------------------------------------------------------------
# 5. Rebuild the live filesystem
# ---------------------------------------------------------------------------
cleanup
log "Rebuilding live filesystem image"
rm -f "$NEW_SQFS"
case "$FS_TYPE" in
    *EROFS*)
        FILE_CTX="$ROOTFS/etc/selinux/targeted/contexts/files/file_contexts"
        if [ -f "$FILE_CTX" ]; then
            mkfs.erofs -zlzma -C65536 -x2 --preserve-mtime \
                --file-contexts="$ROOTFS/etc/selinux/targeted/contexts/files/file_contexts" \
                "$NEW_SQFS" "$ROOTFS" \
                || mkfs.erofs -zlzma -C65536 "$NEW_SQFS" "$ROOTFS"
        else
            mkfs.erofs -zlzma -C65536 "$NEW_SQFS" "$ROOTFS"
        fi
        ;;
    *)
        mksquashfs "$ROOTFS" "$NEW_SQFS" -comp zstd -noappend \
            -processors "$(nproc)"
        ;;
esac

# ---------------------------------------------------------------------------
# 6. Patch the boot menu and repack the ISO
# ---------------------------------------------------------------------------
log "Updating GRUB menu"
GRUB_PATCHED="$WORK_DIR/grub-patched.cfg"
sed -e "s/CDLABEL=[^ ]*/CDLABEL=$VOLID/g" \
    -e "s/Start Fedora-Workstation-Live/Start CyDev OS/g" \
    -e "s/Test this media & start Fedora-Workstation-Live/Test this media \& start CyDev OS/g" \
    -e "s/Start Fedora-Workstation-Live in basic graphics mode/Start CyDev OS in basic graphics mode/g" \
    -e 's/^set default=.*/set default="0"/' \
    -e 's/^set timeout=.*/set timeout=5/' \
    "$GRUB_CFG" > "$GRUB_PATCHED"

MAPS=(
    -map "$NEW_SQFS" /LiveOS/squashfs.img
    -map "$GRUB_PATCHED" /boot/grub2/grub.cfg
)

# The UEFI GRUB config can carry its own label search; keep it in sync with the
# new volume label or UEFI boot drops to a GRUB prompt / black screen.
if [ -s "$UEFI_CFG" ]; then
    log "Updating UEFI GRUB menu"
    sed -e "s/CDLABEL=[^ ]*/CDLABEL=$VOLID/g" \
        -e "s/Fedora-WS-Live-[0-9][^ \"']*/$VOLID/g" \
        -e "s/Fedora-Workstation-Live/CyDev OS/g" \
        "$UEFI_CFG" > "$UEFI_PATCHED"
    MAPS+=(-map "$UEFI_PATCHED" /EFI/BOOT/grub.cfg)
fi

log "Repacking ISO with xorriso"
rm -f "$OUT_ISO"
xorriso -indev "$BASE_ISO" -outdev "$OUT_ISO" \
    -boot_image any replay \
    -volid "$VOLID" \
    "${MAPS[@]}" \
    -commit

log "Writing checksums"
( cd "$OUT_DIR" && sha256sum "$(basename "$OUT_ISO")" > SHA256SUMS )

log "Done"
echo "  ISO      : $OUT_ISO"
echo "  Size     : $(du -h "$OUT_ISO" | cut -f1)"
echo "  Checksum : $OUT_DIR/SHA256SUMS"
echo
echo "Test with: qemu-system-x86_64 -m 4G -smp 2 -cdrom \"$OUT_ISO\""
