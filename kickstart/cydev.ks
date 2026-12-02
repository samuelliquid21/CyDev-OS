#version=DEVEL
# CyDev OS — Fedora 44 live kickstart
# Cyber & Network Development Operating System
#
# Primary build path is build/remaster.sh. This kickstart is the
# reproducible "from scratch" definition for Lorax/livemedia-creator.

text
cdrom
lang en_US.UTF-8
keyboard us
timezone Asia/Jakarta --utc
xconfig --startxonboot

network --bootproto=dhcp --device=link --activate --hostname=cydev

firewall --enabled --service=mdns
selinux --enforcing

services --enabled="NetworkManager,ModemManager,livesys,livesys-late,sddm" --disabled="sshd"

# livemedia-creator live image settings
shutdown
bootloader --location=none
clearpart --all --initlabel
reqpart
part / --size=8192

%packages
# x86_64 live bootloader packages
@^minimal-environment
shim
shim-ia32
grub2
grub2-efi
grub2-efi-ia32
grub2-efi-x64-cdboot
efibootmgr

# Live system plumbing (Fedora live base)
livesys-scripts
dracut-config-generic
dracut-live
dracut-network
kernel
kernel-modules
kernel-modules-extra
glibc-all-langpacks
anaconda
anaconda-live
anaconda-install-env-deps
@anaconda-tools
-@dial-up
-@input-methods
-@standard
-gfs2-utils
-gnome-boxes

# === CYDEV OS DESKTOP ===
niri
noctalia
quickshell
sddm
qt6-qt5compat
jetbrains-mono-fonts
xorg-x11-server-Xorg
swaybg
cool-retro-term
kitty
thunar
thunar-volman
gvfs
xdg-desktop-portal-gnome
xdg-user-dirs
xorg-x11-server-Xwayland
lxpolkit
polkit
fastfetch

# === DEVELOPMENT ===
gcc
gcc-c++
python3
python3-pip
git
gdb
make
cmake
ninja-build
java-latest-openjdk
nodejs22
nodejs22-bin
nodejs22-npm
nodejs22-npm-bin
podman

# === CYBERSECURITY ===
nmap
nmap-ncat
wireshark
tcpdump
whois
openssl
john
hydra

# === NETWORKING ===
traceroute
bind-utils
iperf3
iproute
iputils
ethtool
mtr
curl
wget2-wget
socat
dnsmasq

# === NETWORK SERVICES / DATABASE ===
nginx
postgresql-server
postgresql
sqlitebrowser

# === MONITORING ===
htop
btop
nload
iftop

# === UTILITIES ===
newt
%end

%post --interpreter=/bin/bash
set -e

# --- Identity ---
echo "cydev" > /etc/hostname
if grep -q '^127\.0\.1\.1' /etc/hosts 2>/dev/null; then
    sed -i 's/^127\.0\.1\.1.*/127.0.1.1 cydev/' /etc/hosts
else
    printf '127.0.1.1 cydev\n' >> /etc/hosts
fi
ln -sf /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
echo "Asia/Jakarta" > /etc/timezone
install -d /etc/dnf/vars /etc/yum/vars
echo "44" > /etc/dnf/vars/releasever
echo "44" > /etc/yum/vars/releasever
mkdir -p /etc/sysconfig
cat > /etc/sysconfig/livesys <<'EOF'
livesys_session="niri"
EOF

cat > /etc/os-release <<'EOF'
NAME="CyDev OS"
VERSION="1.0 (Genesis)"
ID=cydev
ID_LIKE="fedora"
VERSION_ID=1.0
VERSION_CODENAME=genesis
PRETTY_NAME="CyDev OS 1.0 (Genesis)"
ANSI_COLOR="0;38;2;57;255;20"
LOGO=cydev-logo
CPE_NAME="cpe:/o:cydev:cydev:1.0"
HOME_URL="https://github.com/CyDev-OS/CyDev-OS"
DOCUMENTATION_URL="https://github.com/CyDev-OS/CyDev-OS/tree/main/docs"
SUPPORT_URL="https://github.com/CyDev-OS/CyDev-OS/issues"
BUG_REPORT_URL="https://github.com/CyDev-OS/CyDev-OS/issues"
VARIANT="CyDev"
VARIANT_ID=cydev
EOF
cp /etc/os-release /usr/lib/os-release
ln -sf /etc/os-release /etc/fedora-release

cat > /etc/issue <<'EOF'
\S
Kernel \r on an \m

  ______       ____             ____  _____
 / ____/_  __ / __ \___  _   __/ __ \/ ___/
/ /   / / / // / / / _ \ | / / / / /\__ \
/ /___/ /_/ // /_/ /  __/ |/ / /_/ /___/ /
\____/\__, //_____/\___/|___/\____//____/
     /____/
        Cyber & Network Development OS  ::  \S
EOF

cat > /etc/motd <<'EOF'
  CyDev OS  ::  Cyber & Network Development OS

  Quick start:
    cy-audit        Audit network interfaces, gateway, DNS, connectivity
    cydev-menu      Launch the Cyber/Network toolbox (TUI)
    cy-welcome      Show system banner and tool summary
    Mod+Enter       Open the retro terminal (cool-retro-term)

  Docs: https://github.com/CyDev-OS/CyDev-OS/tree/main/docs
EOF

mkdir -p /usr/share/cydev
cat > /usr/share/cydev/banner.txt <<'EOF'
  ______       ____             ____  _____
 / ____/_  __ / __ \___  _   __/ __ \/ ___/
/ /   / / / // / / / _ \ | / / / / /\__ \
/ /___/ /_/ // /_/ /  __/ |/ / /_/ /___/ /
\____/\__, //_____/\___/|___/\____//____/
     /____/
   Cyber & Network Development OS
EOF

# Backgrounds: use the bundled Noctalia wallpaper when no custom art is present.
mkdir -p /usr/share/backgrounds/cydev
if [ ! -f /usr/share/backgrounds/cydev/cydev-wallpaper.png ]; then
    if [ -f /usr/share/noctalia/assets/noctalia-wallpaper.png ]; then
        ln -sf /usr/share/noctalia/assets/noctalia-wallpaper.png \
            /usr/share/backgrounds/cydev/cydev-wallpaper.png
    fi
fi

# --- Custom scripts ---
install -d /usr/local/bin

cat > /usr/local/bin/cy-audit <<'CYEOF'
#!/usr/bin/env bash
set -uo pipefail
OUT_DIR="${HOME}/Reports"
DO_SCAN=0
while [ $# -gt 0 ]; do
    case "$1" in
        -o|--output) OUT_DIR="$2"; shift 2 ;;
        --scan) DO_SCAN=1; shift ;;
        -h|--help) echo "Usage: cy-audit [-o DIR] [--scan]"; exit 0 ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
done
mkdir -p "$OUT_DIR"
REPORT="$OUT_DIR/cy-audit-$(date +%Y%m%d-%H%M%S).txt"
gateway() { ip route show default 2>/dev/null | awk '/default/ {print $3; exit}'; }
{
    echo "============================================================"
    echo "                 CyDev OS Network Audit"
    echo "============================================================"
    echo "Date       : $(date)"
    echo "Host       : $(hostname)"
    echo "Kernel     : $(uname -sr)"
    echo "User       : $(id -un)"
    echo
    echo "=== NETWORK INTERFACES ==="
    ip -brief address 2>/dev/null || ip address
    echo
    echo "=== DEFAULT GATEWAY ==="
    ip route show default 2>/dev/null || echo "(no default route)"
    echo
    echo "=== ROUTES ==="
    ip route show 2>/dev/null
    echo
    echo "=== DNS CONFIGURATION ==="
    if command -v resolvectl >/dev/null 2>&1; then resolvectl status 2>/dev/null; else cat /etc/resolv.conf; fi
    echo
    echo "=== LISTENING PORTS ==="
    if command -v ss >/dev/null 2>&1; then ss -tulpn 2>/dev/null || ss -tuln; else netstat -tulpn 2>/dev/null || echo "(ss/netstat not available)"; fi
    echo
    echo "=== INTERNET CONNECTIVITY ==="
    ping -c 4 -W 2 1.1.1.1 2>&1
    echo
    GW="$(gateway)"
    if [ "$DO_SCAN" -eq 1 ] && [ -n "$GW" ] && command -v nmap >/dev/null 2>&1; then
        echo "=== QUICK SCAN: GATEWAY $GW ==="
        nmap -Pn -T4 --top-ports 100 "$GW" 2>&1
        echo
    fi
    echo "=== END OF REPORT ==="
} 2>&1 | tee "$REPORT"
echo
echo "Report saved: $REPORT"
CYEOF

cat > /usr/local/bin/cy-welcome <<'CYEOF'
#!/usr/bin/env bash
set -uo pipefail
if [ -f /usr/share/cydev/banner.txt ]; then cat /usr/share/cydev/banner.txt; fi
echo
if command -v fastfetch >/dev/null 2>&1; then fastfetch --logo none 2>/dev/null || true; fi
echo
echo "------------------------------------------------------------"
echo " cy-audit      Network audit report"
echo " cydev-menu    Cyber/Network toolbox"
echo " Mod+Enter     Retro terminal (cool-retro-term)"
echo " Mod+Space     Application launcher (Noctalia)"
echo "------------------------------------------------------------"
CYEOF

cat > /usr/local/bin/cydev-menu <<'CYEOF'
#!/usr/bin/env bash
set -uo pipefail
have() { command -v "$1" >/dev/null 2>&1; }
pause() { printf '\nPress Enter...'; read -r _; }
run_action() {
    case "$1" in
        audit) cy-audit ;;
        scan) read -rp 'Target: ' t; [ -n "$t" ] && nmap -Pn -T4 --top-ports 1000 "$t" ;;
        capture) read -rp 'Interface [any]: ' i; read -rp 'Packets [25]: ' c; sudo tcpdump -i "${i:-any}" -c "${c:-25}" -nn ;;
        dns) read -rp 'Domain: ' d; [ -n "$d" ] && { dig +short A "$d"; dig +short AAAA "$d"; } ;;
        web) read -rp 'Port [8000]: ' p; ( cd "${HOME}/Public" 2>/dev/null || cd /tmp; python3 -m http.server "${p:-8000}" ) ;;
        monitor) if have btop; then btop; elif have nload; then nload; else top; fi ;;
        wireshark) wireshark ;;
        info) if have fastfetch; then fastfetch; else uname -a; fi ;;
    esac
}
if have whiptail; then
    while true; do
        c=$(whiptail --title 'CyDev OS Toolbox' --menu 'Select' 20 68 10 \
            audit 'Network audit' scan 'Port scan (nmap)' capture 'Packet capture' \
            dns 'DNS lookup' web 'HTTP server' monitor 'Monitor' wireshark 'Wireshark' \
            info 'System info' quit 'Exit' 3>&1 1>&2 2>&3) || break
        [ -z "$c" ] && break; [ "$c" = quit ] && break
        clear; run_action "$c"; pause
    done
else
    while true; do
        echo "1) audit 2) scan 3) capture 4) dns 5) web 6) monitor 7) wireshark 8) info q) quit"
        read -rp 'Select: ' c
        case "$c" in 1) run_action audit;; 2) run_action scan;; 3) run_action capture;; 4) run_action dns;; 5) run_action web;; 6) run_action monitor;; 7) run_action wireshark;; 8) run_action info;; q|Q) break;; esac
        pause
    done
fi
CYEOF

chmod 755 /usr/local/bin/cy-audit /usr/local/bin/cy-welcome /usr/local/bin/cydev-menu

# --- niri + Noctalia + terminal config (applies to new users via /etc/skel) ---
install -d /etc/skel/.config/niri /etc/skel/.config/kitty /etc/skel/.config/noctalia
cat > /etc/skel/.config/niri/config.kdl <<'EOF'
// CyDev OS — niri session configuration
// Base: niri default-config.kdl (niri 25.11 / 26.04)
// Docs: https://niri-wm.github.io/niri/Configuration:-Introduction

input {
    keyboard {
        xkb {
            layout "us"
        }
        numlock
    }

    touchpad {
        tap
        natural-scroll
    }

    mouse {
        accel-speed 0.0
    }

    warp-mouse-to-focus
}

layout {
    gaps 10
    center-focused-column "never"

    preset-column-widths {
        proportion 0.33333
        proportion 0.5
        proportion 0.66667
    }

    default-column-width { proportion 0.5; }

    focus-ring {
        width 3
        active-color "#39ff14"
        inactive-color "#1d5c52"
    }

    border {
        off
    }

    shadow {
        on
        softness 24
        spread 4
        offset x=0 y=6
        color "#000000aa"
    }

    struts {
        top 6
        bottom 6
        left 6
        right 6
    }
}

prefer-no-csd

screenshot-path "~/Pictures/Screenshots/CyDev %Y-%m-%d %H-%M-%S.png"

// Desktop: wallpaper + Noctalia shell (bar, launcher, notifications).
spawn-at-startup "swaybg" "-i" "/usr/share/backgrounds/cydev/cydev-wallpaper.png" "-m" "fill"
spawn-at-startup "noctalia" "--daemon"
spawn-at-startup "sh" "-c" "~/.config/noctalia/apply.sh"

window-rule {
    match app-id="cool-retro-term"
    draw-border-with-background false
}

binds {
    // Session basics
    Mod+Shift+Slash { show-hotkey-overlay; }
    Mod+Shift+E { quit; }
    Ctrl+Alt+Delete { quit; }
    Mod+Shift+P { power-off-monitors; }

    // Core apps
    Mod+Return hotkey-overlay-title="Retro terminal: cool-retro-term" { spawn "cool-retro-term"; }
    Mod+Shift+Return hotkey-overlay-title="Fallback terminal: kitty" { spawn "kitty"; }
    Mod+Space hotkey-overlay-title="App launcher: Noctalia" { spawn "noctalia" "msg" "panel-toggle" "launcher"; }
    Mod+Shift+W hotkey-overlay-title="Open CyDev toolbox" { spawn "cool-retro-term" "-e" "cydev-menu"; }

    // Windows
    Mod+O repeat=false { toggle-overview; }
    Mod+Q repeat=false { close-window; }
    Mod+Left { focus-column-left; }
    Mod+Down { focus-window-down; }
    Mod+Up { focus-window-up; }
    Mod+Right { focus-column-right; }
    Mod+H { focus-column-left; }
    Mod+J { focus-window-down; }
    Mod+K { focus-window-up; }
    Mod+L { focus-column-right; }

    Mod+Ctrl+Left { move-column-left; }
    Mod+Ctrl+Down { move-window-down; }
    Mod+Ctrl+Up { move-window-up; }
    Mod+Ctrl+Right { move-column-right; }
    Mod+Ctrl+H { move-column-left; }
    Mod+Ctrl+J { move-window-down; }
    Mod+Ctrl+K { move-window-up; }
    Mod+Ctrl+L { move-column-right; }

    Mod+Shift+Left { focus-monitor-left; }
    Mod+Shift+Down { focus-monitor-down; }
    Mod+Shift+Up { focus-monitor-up; }
    Mod+Shift+Right { focus-monitor-right; }

    Mod+Page_Down { focus-workspace-down; }
    Mod+Page_Up { focus-workspace-up; }
    Mod+Ctrl+Page_Down { move-column-to-workspace-down; }
    Mod+Ctrl+Page_Up { move-column-to-workspace-up; }

    Mod+1 { focus-workspace 1; }
    Mod+2 { focus-workspace 2; }
    Mod+3 { focus-workspace 3; }
    Mod+4 { focus-workspace 4; }
    Mod+5 { focus-workspace 5; }
    Mod+Ctrl+1 { move-column-to-workspace 1; }
    Mod+Ctrl+2 { move-column-to-workspace 2; }
    Mod+Ctrl+3 { move-column-to-workspace 3; }
    Mod+Ctrl+4 { move-column-to-workspace 4; }
    Mod+Ctrl+5 { move-column-to-workspace 5; }

    Mod+R { switch-preset-column-width; }
    Mod+Shift+R { switch-preset-column-width-back; }
    Mod+F { maximize-column; }
    Mod+Shift+F { fullscreen-window; }
    Mod+C { center-column; }
    Mod+V { toggle-window-floating; }
    Mod+W { toggle-column-tabbed-display; }

    // Screenshots via Noctalia (region / fullscreen)
    Print { spawn "noctalia" "msg" "screenshot-region"; }
    Ctrl+Print { spawn "noctalia" "msg" "screenshot-fullscreen"; }
    Alt+Print { spawn "noctalia" "msg" "screenshot-window"; }

    // Audio / brightness
    XF86AudioRaiseVolume allow-when-locked=true { spawn-sh "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+ -l 1.0"; }
    XF86AudioLowerVolume allow-when-locked=true { spawn-sh "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-"; }
    XF86AudioMute allow-when-locked=true { spawn-sh "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"; }
    XF86MonBrightnessUp allow-when-locked=true { spawn "brightnessctl" "--class=backlight" "set" "+10%"; }
    XF86MonBrightnessDown allow-when-locked=true { spawn "brightnessctl" "--class=backlight" "set" "10%-"; }
}
EOF

cat > /etc/skel/.config/kitty/kitty.conf <<'EOF'
font_family monospace
font_size 11
background #05080c
foreground #b8ffd0
cursor #39ff14
cursor_text_color #05080c
color0 #05080c
color2 #39ff14
color4 #00e5ff
color8 #1d5c52
window_padding_width 8
background_opacity 0.96
EOF

cat > /etc/skel/.config/noctalia/apply.sh <<'EOF'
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
EOF
chmod 755 /etc/skel/.config/noctalia/apply.sh

cat > /etc/skel/.dmrc <<'EOF'
[Desktop]
Session=niri
EOF

# --- Live user + SDDM autologin into niri ---
# livesys creates liveuser on boot and copies /etc/skel. The extra hook
# re-applies the CyDev identity after livesys rewrites the hostname.
install -d /var/lib/livesys
cat > /var/lib/livesys/livesys-session-extra <<'EOF'
#!/bin/sh
hostnamectl set-hostname cydev 2>/dev/null || echo cydev > /etc/hostname

install -d /etc/sddm.conf.d
cat > /etc/sddm.conf.d/10-cydev.conf <<'SDDM'
[Autologin]
User=liveuser
Session=niri
Relogin=false

[General]
DisplayServer=x11
HaltCommand=/usr/bin/systemctl poweroff
RebootCommand=/usr/bin/systemctl reboot
GreeterEnvironment=QML_XHR_ALLOW_FILE_READ=1

SDDM

if [ -d /home/liveuser ]; then
    cp -a /etc/skel/. /home/liveuser/ 2>/dev/null || true
    chown -R liveuser:liveuser /home/liveuser
    restorecon -RF /home/liveuser/ 2>/dev/null || true
fi
EOF
chmod 755 /var/lib/livesys/livesys-session-extra

install -d /etc/sddm.conf.d
cat > /etc/sddm.conf.d/10-cydev.conf <<'EOF'
[Autologin]
User=liveuser
Session=niri
Relogin=false

[General]
DisplayServer=x11
HaltCommand=/usr/bin/systemctl poweroff
RebootCommand=/usr/bin/systemctl reboot
GreeterEnvironment=QML_XHR_ALLOW_FILE_READ=1

EOF

echo "liveuser ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/90-cydev-live
chmod 440 /etc/sudoers.d/90-cydev-live

install -d /var/lib/AccountsService/users
cat > /var/lib/AccountsService/users/liveuser <<'EOF'
[User]
Language=en_US.UTF-8
XSession=niri
Session=niri
SystemAccount=false
EOF

# --- Welcome banner on first terminal per boot ---
cat > /etc/profile.d/cydev-welcome.sh <<'EOF'
if [ -t 1 ] && [ -x /usr/local/bin/cy-welcome ]; then
    marker="/run/user/$(id -u)/cydev-welcome-shown"
    if [ ! -e "$marker" ]; then
        mkdir -p "$(dirname "$marker")" 2>/dev/null && : > "$marker" 2>/dev/null
        cy-welcome
    fi
fi
EOF
chmod 644 /etc/profile.d/cydev-welcome.sh

grep -q '^TERMINAL=' /etc/environment 2>/dev/null || \
    printf 'TERMINAL=cool-retro-term\nEDITOR=nano\n' >> /etc/environment

cat > /usr/share/applications/cydev-menu.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=CyDev Toolbox
Comment=Cyber and network toolbox
Exec=cool-retro-term -e cydev-menu
Icon=utilities-terminal
Terminal=false
Categories=System;Security;
EOF

# --- Services / defaults ---
systemctl disable gdm 2>/dev/null || true
systemctl enable NetworkManager sddm
systemctl set-default graphical.target
if [ -f /usr/lib/systemd/system/sshd.service ]; then systemctl disable sshd || true; fi

# Remove random seed and machine-id for a clean clone
rm -f /var/lib/systemd/random-seed
rm -f /etc/machine-id
touch /etc/machine-id
rm -f /var/lib/rpm/__db*
rm -f /core*
%end
