#!/usr/bin/env bash
#
# build/build-iso.sh — build CyDev OS from scratch with Lorax
# (livemedia-creator), the official Fedora remastering tool.
#
# This is the alternative to build/remaster.sh. It needs root and either
# KVM (fast) or a Fedora host for --no-virt mode.
#
#   sudo ./build/build-iso.sh
#   LMC_NO_VIRT=1 sudo ./build/build-iso.sh   # force --no-virt
#
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KS_FILE="$PROJECT_DIR/kickstart/cydev.ks"
OUTPUT_DIR="$PROJECT_DIR/output"
RELEASEVER="${RELEASEVER:-44}"

[ "$(id -u)" -eq 0 ] || { echo "Run as root: sudo $0" >&2; exit 1; }
command -v livemedia-creator >/dev/null 2>&1 || {
    echo "livemedia-creator not found. Install: dnf install lorax lorax-lmc-novirt" >&2
    exit 1
}

mkdir -p "$OUTPUT_DIR"

# livemedia-creator runs the kickstart in its own chroot and cannot see the
# project tree. Embed the Echo SDDM theme as a %post script so the Lorax
# build matches the remaster build.
WORK_DIR="$PROJECT_DIR/build/work"
THEME_DIR="$PROJECT_DIR/configs/sddm/echo-sddm"
if [ -d "$THEME_DIR" ]; then
    mkdir -p "$WORK_DIR"
    THEME_KS="$WORK_DIR/cydev-theme.ks"
    cp "$KS_FILE" "$THEME_KS"
    {
        cat <<'EOF'

%post
install -d /usr/share/sddm/themes/echo-sddm/assets/backgrounds
EOF
        while IFS= read -r -d '' file; do
            rel="${file#"$THEME_DIR"/}"
            printf "base64 -d > '/usr/share/sddm/themes/echo-sddm/%s' <<'CYDEV_B64'\n" "$rel"
            base64 -w 76 "$file"
            printf 'CYDEV_B64\n'
        done < <(find "$THEME_DIR" -type f -print0 | sort -z)
        cat <<'EOF'
chmod -R 755 /usr/share/sddm/themes/echo-sddm
install -d /etc/sddm.conf.d
printf '[Theme]\nCurrent=echo-sddm\n' > /etc/sddm.conf.d/20-theme.conf
%end
EOF
    } >> "$THEME_KS"
    KS_FILE="$THEME_KS"
    echo "Injected Echo SDDM theme into $THEME_KS"
else
    echo "Warning: $THEME_DIR not found; building with the embedded SDDM theme" >&2
fi

ARGS=(
    --make-iso
    --ks "$KS_FILE"
    --resultdir "$OUTPUT_DIR"
    --project "CyDev OS"
    --releasever "$RELEASEVER"
    --volid "CYDEV_OS"
    --iso-only
    --iso-name "CyDev-OS-44-x86_64.iso"
)

if [ "${LMC_NO_VIRT:-0}" = "1" ] || [ ! -e /dev/kvm ]; then
    echo "Using --no-virt (no KVM available or LMC_NO_VIRT=1)"
    ARGS+=( --no-virt )
fi

echo "Running: livemedia-creator ${ARGS[*]}"
exec livemedia-creator "${ARGS[@]}"
