#!/usr/bin/env bash
#
# scripts/release.sh — publish a CyDev OS source release on GitHub.
#
# The ISO is usually larger than the GitHub release asset limit (2 GiB),
# so this script attaches checksums and docs, and prints mirror upload
# instructions for the ISO itself.
#
# Usage:
#   ./scripts/release.sh --tag v1.0.0 [--iso output/CyDev-OS-44-x86_64.iso]
#
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TAG=""
TITLE=""
ISO=""
DRAFT=""

while [ $# -gt 0 ]; do
    case "$1" in
        --tag) TAG="${2:-}"; shift ;;
        --title) TITLE="${2:-}"; shift ;;
        --iso) ISO="${2:-}"; shift ;;
        --draft) DRAFT="--draft" ;;
        -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done

[ -n "$TAG" ] || { echo "Missing --tag (example: --tag v1.0.0)" >&2; exit 2; }
TITLE="${TITLE:-CyDev OS ${TAG#v}}"

cd "$PROJECT_DIR"

command -v git >/dev/null 2>&1 || { echo "git not found" >&2; exit 1; }
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    echo "Not a git repository. Run: git init -b main && git add . && git commit" >&2
    exit 1
}

NOTES="$PROJECT_DIR/output/RELEASE_NOTES.md"
mkdir -p "$PROJECT_DIR/output"
cat > "$NOTES" <<EOF
# CyDev OS $TAG

Cyber & Network Development OS based on Fedora 44.

## Highlights
- niri + Noctalia Wayland desktop + Echo SDDM login theme
- cool-retro-term as the default retro terminal
- Security & lightweight analysis: nmap, Wireshark, tcpdump, hydra, john, YARA, p0f, sslscan, Impacket, lynis, sleuthkit
- VPN, privacy & notes: Proton VPN, OpenVPN, WireGuard, Tor, proxychains-ng, QOwnNotes, KeePassXC
- Network services & dev: nginx, dnsmasq, PostgreSQL, SQLite Browser, VS Code, Neovim, Node.js 22, Python 3, Podman
- Custom commands: cy-audit, cy-welcome, cy-about, cydev-menu, cy-fx, cy-install
- Reproducible remastering with EROFS and xorriso (Live session + Anaconda disk installer)

## Install
See docs/installation.md. Download the ISO from the mirror (e.g. SourceForge),
verify with SHA256SUMS, then write to USB or boot it in a VM.
EOF

ASSETS=("$NOTES")
if [ -n "$ISO" ]; then
    [ -f "$ISO" ] || { echo "ISO not found: $ISO" >&2; exit 1; }
    ( cd "$(dirname "$ISO")" && sha256sum "$(basename "$ISO")" > SHA256SUMS )
    ASSETS+=("$(dirname "$ISO")/SHA256SUMS")
    SIZE=$(stat -c %s "$ISO")
    LIMIT=$((2 * 1024 * 1024 * 1024))
    if [ "$SIZE" -lt "$LIMIT" ]; then
        ASSETS+=("$ISO")
    else
        echo
        echo "ISO is $(du -h "$ISO" | cut -f1), larger than the 2 GiB GitHub asset limit."
        echo "Upload it to a mirror (SourceForge / Internet Archive / Google Drive):"
        echo "  $ISO"
        echo "Then set CYDEV_ISO_URL in docs/installation.md, README.md, and install.sh to that link."
        echo "SHA256SUMS will be published instead."
        echo
    fi
fi

if ! command -v gh >/dev/null 2>&1; then
    echo "GitHub CLI (gh) not found. Create the release manually:"
    echo "  git tag -a $TAG -m \"$TITLE\" && git push origin $TAG"
    echo "  # then upload: ${ASSETS[*]}"
    exit 0
fi

echo "Creating GitHub release $TAG"
gh release create "$TAG" "${ASSETS[@]}" \
    --title "$TITLE" --notes-file "$NOTES" $DRAFT
