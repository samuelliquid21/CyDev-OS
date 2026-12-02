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

# Microsoft VS Code (not shipped in Fedora repos)
repo --name="code" --baseurl="https://packages.microsoft.com/yumrepos/vscode" --gpgkey="https://packages.microsoft.com/keys/microsoft.asc"
# Proton VPN (official repo, not shipped in Fedora repos)
repo --name="protonvpn" --baseurl="https://repo.protonvpn.com/fedora-44-stable" --nogpgcheck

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
Thunar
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
neovim
vim-enhanced
gdb
make
cmake
ninja-build
java-latest-openjdk
nodejs22
nodejs22-bin
nodejs22-npm
nodejs22-npm-bin
code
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
aircrack-ng
ettercap
masscan
arp-scan
hping3
dsniff
python3-scapy
radare2
binwalk
gobuster
nuclei
ffuf
hashcat
medusa
ncrack
# Lightweight analysis / forensics
yara
p0f
tcpflow
ssldump
ngrep
nethogs
dnstop
netsniff-ng
sslscan
python3-impacket
lynis
rkhunter
chkrootkit
foremost
sleuthkit
ghex
hexedit
bless
zmap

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

# === VPN / PRIVACY ===
proton-vpn-gnome-desktop
openvpn
wireguard-tools
NetworkManager-openvpn
NetworkManager-openvpn-gnome
tor
torsocks
proxychains-ng
gnome-keyring
libsecret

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

# === TERMINAL EFFECTS / FUN ===
cmatrix
cava
cbonsai
lolcat
cowsay
figlet
sl
nyancat
toilet
chafa
asciiquarium

# === UTILITIES ===
newt
virtualbox-guest-additions
qownnotes
keepassxc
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
HOME_URL="https://github.com/samuelliquid21/CyDev-OS"
DOCUMENTATION_URL="https://github.com/samuelliquid21/CyDev-OS/tree/main/docs"
SUPPORT_URL="https://github.com/samuelliquid21/CyDev-OS/issues"
BUG_REPORT_URL="https://github.com/samuelliquid21/CyDev-OS/issues"
VARIANT="CyDev"
VARIANT_ID=cydev
EOF
cp /etc/os-release /usr/lib/os-release
printf 'CyDev OS release 1.0 (Genesis)\n' > /etc/fedora-release
ln -sf /etc/fedora-release /etc/system-release
ln -sf /etc/fedora-release /etc/redhat-release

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
        Hip-Hip-Hore  ·  INFORMATIKANS-B  ·  UPN "Veteran" Jakarta
EOF

cat > /etc/motd <<'EOF'
  CyDev OS  ::  Cyber & Network Development OS
  Hip-Hip-Hore  ·  INFORMATIKANS-B  ·  UPN "Veteran" Jakarta

  Quick start:
    cy-audit        Audit network interfaces, gateway, DNS, connectivity
    cydev-menu      Launch the Cyber/Network toolbox (TUI)
    cy-fx           Terminal effects (cmatrix, cava, cbonsai, ...)
    cy-install      Install CyDev OS to a hard disk (Anaconda)
    cy-welcome      Show system banner and tool summary
    cy-about        About CyDev OS and the team
    Mod+T / Mod+Enter   Open the retro terminal (cool-retro-term)
    Mod+R / Mod+Space   Open the app launcher (Noctalia)
    Mod+E               Open the file manager (Thunar)
    Mod+1..0            Switch workspace
    Mod+Shift+1..0      Move window to workspace
    Mod+M               Exit niri

  Docs: https://github.com/samuelliquid21/CyDev-OS/tree/main/docs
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

mkdir -p /etc/fastfetch /etc/skel/.config/fastfetch
cat > /usr/share/cydev/fastfetch-logo.txt <<'EOF'
   ______       ____             ____  _____
  / ____/_  __ / __ \___  _   __/ __ \/ ___/
 / /   / / / // / / / _ \ | / / / / /\__ \
 / /___/ /_/ // /_/ /  __/ |/ / /_/ /___/ /
 \____/\__, //_____/\___/|___/\____//____/
      /____/
    Cyber & Network Development OS
EOF
cat > /usr/share/cydev/fastfetch.jsonc <<'EOF'
{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": {
    "type": "file",
    "source": "/usr/share/cydev/fastfetch-logo.txt",
    "padding": { "top": 0, "left": 1, "right": 2 }
  },
  "display": { "separator": "  " },
  "modules": [
    "title", "os", "kernel", "uptime", "packages", "shell", "wm", "de",
    "terminal", "cpu", "memory", "disk",
    { "type": "localip", "showIpv4": true, "showIpv6": false, "showMac": false },
    "break", "colors"
  ]
}
EOF
cp /usr/share/cydev/fastfetch.jsonc /etc/fastfetch/config.jsonc
cp /usr/share/cydev/fastfetch.jsonc /etc/skel/.config/fastfetch/config.jsonc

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
echo '  Hip-Hip-Hore  ·  INFORMATIKANS-B  ·  UPN "Veteran" Jakarta'
echo
if command -v fastfetch >/dev/null 2>&1; then
    fastfetch --config /usr/share/cydev/fastfetch.jsonc 2>/dev/null || fastfetch --logo none 2>/dev/null || true
fi
echo
echo "------------------------------------------------------------"
echo " cy-audit      Network audit report"
echo " cydev-menu    Cyber/Network toolbox"
echo " cy-fx         Terminal effects (cmatrix, cava, ...)"
echo " cy-install    Install CyDev OS to disk"
echo " cy-about      About CyDev OS"
echo " Mod+T / Mod+Enter   Retro terminal (cool-retro-term)"
echo " Mod+R / Mod+Space   Application launcher (Noctalia)"
echo " Mod+E               File manager (Thunar)"
echo " Mod+1..0            Switch workspace"
echo " Mod+Shift+1..0      Move window to workspace"
echo " Mod+M               Exit niri"
echo "------------------------------------------------------------"
CYEOF

cat > /usr/local/bin/cy-about <<'CYEOF'
#!/usr/bin/env bash
set -uo pipefail
VER="$(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-}")"
cat <<'EOF'
============================================================
  CyDev OS — Cyber & Network Development OS
============================================================

TENTANG
-------
CyDev OS adalah distribusi Linux live berbasis Fedora 44 yang
dirancang untuk belajar, riset, dan bekerja di bidang keamanan
siber, jaringan, dan pengembangan perangkat lunak. Sistem ini
memakai desktop Wayland niri dengan shell Noctalia: ringan,
cepat, dan sangat nyaman dipakai dengan keyboard.

KENAPA DIBUAT
-------------
Banyak distro security sudah lengkap tetapi berat dan kurang
nyaman untuk ngoding sehari-hari. CyDev OS mencoba menyatukan
dua dunia itu: tools cyber/network yang siap pakai, plus
lingkungan development modern (Node.js/npm, Python, GCC, Git,
VS Code, Neovim) dalam satu ISO live yang bisa langsung dicoba
di VM tanpa perlu install ke disk.

Fokusnya sederhana: satu sistem untuk belajar, uji coba, dan
kerja — dari scan jaringan, capture paket, analisis malware,
sampai bikin aplikasi web atau skrip otomasi.

ISI UTAMA
---------
  Desktop    : niri (Wayland) + Noctalia, keybind gaya Hyprland
  Dev        : Node.js 22 + npm, Python 3 + pip, GCC/G++, Git,
               CMake, Ninja, Java, Podman, VS Code, Neovim
  Cyber      : nmap, netcat, Wireshark, tcpdump, aircrack-ng,
               ettercap, masscan, arp-scan, hping3, dsniff,
               Scapy, radare2, binwalk, gobuster, nuclei, ffuf,
               hashcat, Hydra, John, Medusa, ncrack
  Network    : dig, traceroute, iperf3, mtr, socat, dnsmasq,
               nginx, PostgreSQL, SQLite
  Monitoring : htop, btop, nload, iftop
  VPN/Privasi: Proton VPN, OpenVPN, WireGuard, Tor, proxychains
  Analisis   : YARA, p0f, tcpflow, ssldump, ngrep, nethogs,
               sslscan, Impacket, sleuthkit, foremost
  Catatan    : QOwnNotes, KeePassXC
  Efek       : cmatrix, cava, cbonsai, asciiquarium, nyancat

PENGEMBANG
----------
  Kelompok : Hip-Hip-Hore
  Kelas    : INFORMATIKANS-B
  Kampus   : UPN "Veteran" Jakarta
  Anggota  :
  - Rafif Eiffel
  - Given

TERIMA KASIH
------------
Terima kasih kepada dosen pengampu, asisten praktikum, dan
seluruh pihak yang telah membantu pengembangan CyDev OS.
Terima kasih juga kepada komunitas open source Fedora, niri,
Noctalia, dan semua proyek yang menjadi fondasi sistem ini.

LISENSI
-------
Proyek ini dirilis dengan lisensi yang tercantum pada file
LICENSE. Kode dan konfigurasi boleh dipelajari, dimodifikasi,
dan disebarluaskan sesuai ketentuan lisensi tersebut.

TAUTAN
------
  Repo        : https://github.com/samuelliquid21/CyDev-OS
  Dokumentasi : https://github.com/samuelliquid21/CyDev-OS/tree/main/docs
  Masalah     : https://github.com/samuelliquid21/CyDev-OS/issues

VERSI
-----
EOF
printf '  %s\n' "${VER:-CyDev OS}"
echo
echo "Gunakan 'cy-welcome' untuk banner, 'cydev-menu' untuk toolbox."
echo "============================================================"
CYEOF

cat > /usr/local/bin/cy-fx <<'CYEOF'
#!/usr/bin/env bash
set -uo pipefail
TITLE="CyDev OS - Terminal Effects"
have() { command -v "$1" >/dev/null 2>&1; }
pause() { printf '\nTekan Enter untuk kembali...'; read -r _; }
run_effect() {
    case "$1" in
        matrix) if have cmatrix; then cmatrix; else echo "cmatrix belum terpasang"; fi ;;
        cava) if have cava; then cava; else echo "cava belum terpasang"; fi ;;
        bonsai) if have cbonsai; then cbonsai -l; else echo "cbonsai belum terpasang"; fi ;;
        aquarium) if have asciiquarium; then asciiquarium; else echo "asciiquarium belum terpasang"; fi ;;
        nyan) if have nyancat; then nyancat; else echo "nyancat belum terpasang"; fi ;;
        banner) if have figlet && have lolcat; then figlet -f big "CyDev OS" | lolcat; elif have figlet; then figlet -f big "CyDev OS"; else echo "CyDev OS"; fi ;;
        cow) if have cowsay && have lolcat; then echo "CyDev OS siap dipakai!" | cowsay | lolcat; elif have cowsay; then echo "CyDev OS siap dipakai!" | cowsay; else echo "CyDev OS siap dipakai!"; fi ;;
        sl) if have sl; then sl; else echo "sl belum terpasang"; fi ;;
        *) echo "Efek tidak dikenal: $1" ;;
    esac
}
if have whiptail; then
    while true; do
        c=$(whiptail --title "$TITLE" --menu 'Pilih efek' 20 68 10 \
            matrix 'Hujan karakter Matrix' cava 'Visualizer audio' \
            bonsai 'Bonsai ASCII' aquarium 'Aquarium ASCII' nyan 'Nyan Cat' \
            banner 'Banner CyDev' cow 'Cowsay + lolcat' sl 'Kereta sl' \
            quit 'Keluar' 3>&1 1>&2 2>&3) || break
        [ -z "$c" ] && break; [ "$c" = quit ] && break
        clear; run_effect "$c"; pause
    done
else
    while true; do
        echo "1) matrix 2) cava 3) bonsai 4) aquarium 5) nyan 6) banner 7) cow 8) sl q) quit"
        read -rp 'Pilih: ' c
        case "$c" in 1) run_effect matrix;; 2) run_effect cava;; 3) run_effect bonsai;; 4) run_effect aquarium;; 5) run_effect nyan;; 6) run_effect banner;; 7) run_effect cow;; 8) run_effect sl;; q|Q) break;; esac
        pause
    done
fi
CYEOF

cat > /usr/local/bin/cy-install <<'CYEOF'
#!/usr/bin/env bash
set -uo pipefail
if ! command -v liveinst >/dev/null 2>&1; then
    echo "liveinst tidak ditemukan di image ini." >&2
    echo "Pastikan paket anaconda-live terpasang." >&2
    exit 1
fi
if [ "$(id -u)" -eq 0 ]; then exec liveinst "$@"; fi
if command -v pkexec >/dev/null 2>&1; then exec pkexec liveinst "$@"; fi
exec sudo liveinst "$@"
CYEOF

mkdir -p /usr/share/applications
cat > /usr/share/applications/cydev-install.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Install CyDev OS
Comment=Install CyDev OS to a hard disk
Exec=/usr/local/bin/cy-install
Icon=system-software-install
Terminal=false
Categories=System;
Keywords=install;anaconda;setup;disk;
EOF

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
        info) if have fastfetch; then fastfetch --config /usr/share/cydev/fastfetch.jsonc 2>/dev/null || fastfetch --logo none; else uname -a; fi ;;
        about) if have cy-about; then cy-about; else echo "cy-about not found"; fi ;;
        effects) if have cy-fx; then cy-fx; else echo "cy-fx not found"; fi ;;
    esac
}
if have whiptail; then
    while true; do
        c=$(whiptail --title 'CyDev OS Toolbox' --menu 'Select' 20 68 10 \
            audit 'Network audit' scan 'Port scan (nmap)' capture 'Packet capture' \
            dns 'DNS lookup' web 'HTTP server' monitor 'Monitor' wireshark 'Wireshark' \
            info 'System info' effects 'Terminal effects' about 'About CyDev OS' quit 'Exit' 3>&1 1>&2 2>&3) || break
        [ -z "$c" ] && break; [ "$c" = quit ] && break
        clear; run_action "$c"; pause
    done
else
    while true; do
        echo "1) audit 2) scan 3) capture 4) dns 5) web 6) monitor 7) wireshark 8) info 9) effects 10) about q) quit"
        read -rp 'Select: ' c
        case "$c" in 1) run_action audit;; 2) run_action scan;; 3) run_action capture;; 4) run_action dns;; 5) run_action web;; 6) run_action monitor;; 7) run_action wireshark;; 8) run_action info;; 9) run_action effects;; 10) run_action about;; q|Q) break;; esac
        pause
    done
fi
CYEOF

chmod 755 /usr/local/bin/cy-audit /usr/local/bin/cy-welcome /usr/local/bin/cy-about /usr/local/bin/cy-fx /usr/local/bin/cy-install /usr/local/bin/cydev-menu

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
    // Session (Hyprland-style)
    Mod+Shift+Slash { show-hotkey-overlay; }
    Mod+M repeat=false { quit; }
    Mod+Shift+Q repeat=false { quit; }
    Mod+Shift+E repeat=false { quit; }
    Ctrl+Alt+Delete { quit; }
    Mod+Shift+P { power-off-monitors; }

    // Core apps
    Mod+Return hotkey-overlay-title="Terminal: cool-retro-term" { spawn "cool-retro-term"; }
    Mod+T hotkey-overlay-title="Terminal: cool-retro-term" { spawn "cool-retro-term"; }
    Mod+Shift+Return hotkey-overlay-title="Terminal: kitty" { spawn "kitty"; }
    Mod+E hotkey-overlay-title="File manager: Thunar" { spawn "thunar"; }
    Mod+R hotkey-overlay-title="App launcher: Noctalia" { spawn "noctalia" "msg" "panel-toggle" "launcher"; }
    Mod+Space hotkey-overlay-title="App launcher: Noctalia" { spawn "noctalia" "msg" "panel-toggle" "launcher"; }
    Mod+Shift+W hotkey-overlay-title="Open CyDev toolbox" { spawn "cool-retro-term" "-e" "cydev-menu"; }

    // Windows (Hyprland-style)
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

    // Workspaces 1-10: Super+number = switch, Super+Shift+number = move window
    Mod+1 { focus-workspace 1; }
    Mod+2 { focus-workspace 2; }
    Mod+3 { focus-workspace 3; }
    Mod+4 { focus-workspace 4; }
    Mod+5 { focus-workspace 5; }
    Mod+6 { focus-workspace 6; }
    Mod+7 { focus-workspace 7; }
    Mod+8 { focus-workspace 8; }
    Mod+9 { focus-workspace 9; }
    Mod+0 { focus-workspace 10; }

    Mod+Shift+1 { move-column-to-workspace 1; }
    Mod+Shift+2 { move-column-to-workspace 2; }
    Mod+Shift+3 { move-column-to-workspace 3; }
    Mod+Shift+4 { move-column-to-workspace 4; }
    Mod+Shift+5 { move-column-to-workspace 5; }
    Mod+Shift+6 { move-column-to-workspace 6; }
    Mod+Shift+7 { move-column-to-workspace 7; }
    Mod+Shift+8 { move-column-to-workspace 8; }
    Mod+Shift+9 { move-column-to-workspace 9; }
    Mod+Shift+0 { move-column-to-workspace 10; }

    // Keep niri's Ctrl variants too
    Mod+Ctrl+1 { move-column-to-workspace 1; }
    Mod+Ctrl+2 { move-column-to-workspace 2; }
    Mod+Ctrl+3 { move-column-to-workspace 3; }
    Mod+Ctrl+4 { move-column-to-workspace 4; }
    Mod+Ctrl+5 { move-column-to-workspace 5; }
    Mod+Ctrl+6 { move-column-to-workspace 6; }
    Mod+Ctrl+7 { move-column-to-workspace 7; }
    Mod+Ctrl+8 { move-column-to-workspace 8; }
    Mod+Ctrl+9 { move-column-to-workspace 9; }
    Mod+Ctrl+0 { move-column-to-workspace 10; }

    Mod+Shift+R { switch-preset-column-width; }
    Mod+Ctrl+R { switch-preset-column-width-back; }
    Mod+F { fullscreen-window; }
    Mod+Shift+F { maximize-column; }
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
