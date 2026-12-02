#!/usr/bin/env bash
# Apply the CyDev OS Noctalia profile to a running Noctalia daemon.
# Safe to run multiple times; unknown/failed calls are ignored.

set -uo pipefail

WALLPAPER="/usr/share/backgrounds/cydev/cydev-wallpaper.png"

if ! command -v noctalia >/dev/null 2>&1; then
    echo "noctalia not installed" >&2
    exit 1
fi

# Wait up to ~15s for the daemon IPC socket to come up.
for _ in $(seq 1 30); do
    if noctalia msg status >/dev/null 2>&1; then
        break
    fi
    sleep 0.5
done

noctalia msg theme-mode-set dark >/dev/null 2>&1 || true

if [ -f "$WALLPAPER" ]; then
    noctalia msg wallpaper-set "$WALLPAPER" >/dev/null 2>&1 || true
fi

noctalia msg bar-show >/dev/null 2>&1 || true

echo "CyDev OS Noctalia profile applied."
