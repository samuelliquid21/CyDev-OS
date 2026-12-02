#!/usr/bin/env bash
# tests/smoke.sh — static checks that can run on the build host.
# Run: ./tests/smoke.sh
set -uo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

fail=0
ok()   { printf '  ok   %s\n' "$*"; }
bad()  { printf '  FAIL %s\n' "$*"; fail=1; }

echo "== Shell syntax =="
for f in scripts/cy-audit scripts/cy-welcome scripts/cydev-menu \
         scripts/release.sh build/remaster.sh build/build-iso.sh \
         build/post-config.sh install.sh configs/noctalia/apply.sh tests/smoke.sh; do
    if bash -n "$f" 2>/dev/null; then ok "$f"; else bad "$f"; fi
done

echo "== Required files =="
for f in README.md LICENSE kickstart/cydev.ks packages/cydev-packages.txt \
         branding/os-release assets/wallpapers/cydev-wallpaper.png \
         configs/niri/config.kdl scripts/cy-audit scripts/cydev-menu; do
    if [ -e "$f" ]; then ok "$f"; else bad "$f"; fi
done

echo "== Branding consistency =="
if grep -q 'NAME="CyDev OS"' branding/os-release; then ok "os-release name"; else bad "os-release name"; fi
if grep -q 'ID=cydev' branding/os-release; then ok "os-release id"; else bad "os-release id"; fi
if grep -q 'Asia/Jakarta' kickstart/cydev.ks; then ok "kickstart timezone"; else bad "kickstart timezone"; fi
if grep -q 'cool-retro-term' configs/niri/config.kdl; then ok "retro terminal keybind"; else bad "retro terminal keybind"; fi
if grep -q 'livesys_session="niri"' build/post-config.sh; then ok "live session niri"; else bad "live session niri"; fi

echo "== Display manager =="
if grep -qx 'sddm' packages/cydev-packages.txt; then ok "sddm package"; else bad "sddm package"; fi
if grep -qx 'xorg-x11-server-Xorg' packages/cydev-packages.txt; then ok "sddm x11 greeter"; else bad "sddm x11 greeter"; fi
if grep -q 'services --enabled=.*sddm' kickstart/cydev.ks; then ok "kickstart enables sddm"; else bad "kickstart enables sddm"; fi
if grep -q 'Session=niri' build/post-config.sh; then ok "sddm autologin niri"; else bad "sddm autologin niri"; fi
if grep -q 'Session=niri' kickstart/cydev.ks; then ok "kickstart sddm autologin"; else bad "kickstart sddm autologin"; fi
if ! grep -q 'AutomaticLogin' build/post-config.sh kickstart/cydev.ks; then ok "gdm autologin removed"; else bad "gdm autologin removed"; fi
if [ -f configs/sddm/echo-sddm/Main.qml ]; then ok "echo sddm theme"; else bad "echo sddm theme"; fi
if grep -qx 'qt6-qt5compat' packages/cydev-packages.txt; then ok "sddm qt6 compat"; else bad "sddm qt6 compat"; fi
if grep -qx 'jetbrains-mono-fonts' packages/cydev-packages.txt; then ok "echo theme font"; else bad "echo theme font"; fi
if grep -q 'Current=echo-sddm' build/post-config.sh; then ok "echo theme active"; else bad "echo theme active"; fi

echo "== ISO present (optional) =="
if find iso -maxdepth 1 -name 'Fedora-*-Live-*.iso' | grep -q .; then
    ok "base ISO found"
else
    printf '  skip base ISO not present\n'
fi

echo
if [ "$fail" -eq 0 ]; then
    echo "All smoke checks passed."
else
    echo "Some checks failed."
fi
exit "$fail"
