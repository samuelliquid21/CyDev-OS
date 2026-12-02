# CyDev OS

**Cyber & Network Development Operating System** — a Fedora 44 remaster for
students and practitioners who learn security and network engineering on a
single, ready-to-use live system.

![Status](https://img.shields.io/badge/status-active-brightgreen)
![Base](https://img.shields.io/badge/base-Fedora%2044-blue)
![Desktop](https://img.shields.io/badge/desktop-niri%20%2B%20Noctalia-39ff14)
![Arch](https://img.shields.io/badge/arch-x86__64-informational)
![License](https://img.shields.io/badge/license-GPL--3.0-green)

![CyDev OS wallpaper](assets/wallpapers/cydev-wallpaper.png)

## Overview

CyDev OS is a remastered Fedora 44 live image built for cyber security and
network development practice. It ships a lightweight Wayland desktop, a
CRT-style terminal, a curated security/network toolkit, and small helper
commands that tie the tools together.

- **Base**: Fedora 44 (x86_64), live ISO
- **Desktop**: niri scrollable-tiling compositor + Noctalia shell
- **Terminal**: cool-retro-term (default), kitty (fallback)
- **Boot**: BIOS and UEFI, live USB or VM
- **Build**: reproducible remaster pipeline with Lorax/EROFS and xorriso

## Features

| Area | Included |
| --- | --- |
| Desktop | niri, Noctalia, swaybg, SDDM (Echo theme), XWayland, Thunar |
| Terminal | cool-retro-term, kitty |
| Security | nmap, Wireshark, tcpdump, hydra, john, whois, OpenSSL |
| Networking | iproute, traceroute, mtr, iperf3, socat, dnsmasq, dig |
| Network services | nginx, PostgreSQL, SQLite Browser |
| Development | gcc/g++, Python 3, Node.js/npm, Java, git, gdb, cmake, podman |
| Monitoring | btop, htop, nload, iftop |
| Custom commands | `cy-audit`, `cy-welcome`, `cydev-menu` |

## Quick start

Download the ISO from the mirror listed in
[docs/installation.md](docs/installation.md), verify `SHA256SUMS`, then write
it to a USB drive or boot it in a virtual machine.

```bash
git clone https://github.com/samuelliquid21/CyDev-OS.git
cd CyDev-OS

./install.sh --iso          # download + verify the ISO
./install.sh --usb /dev/sdX # write it to a USB device (destructive)
./install.sh --vm           # boot it in QEMU
```

Default live login: user `liveuser`, passwordless sudo, session `niri`.

## Build from source

The primary pipeline remasters the official Fedora Live ISO:

```bash
sudo dnf install -y $(grep -v '^#' packages/build-deps.txt)
# place Fedora-Workstation-Live-44-*.iso in iso/
sudo ./build/remaster.sh
```

Output: `output/CyDev-OS-44-x86_64.iso` and `output/SHA256SUMS`.

An alternative "from scratch" build uses the official Fedora tool Lorax:

```bash
sudo ./build/build-iso.sh
```

See [docs/build-guide.md](docs/build-guide.md) for details.

## Custom commands

| Command | Description |
| --- | --- |
| `cy-audit` | Network audit report: interfaces, routes, DNS, ports, connectivity |
| `cy-welcome` | Retro banner and quick tool summary |
| `cydev-menu` | TUI toolbox for scanning, capture, DNS, HTTP server, monitoring |

Key bindings (niri):

| Keys | Action |
| --- | --- |
| `Mod+Enter` | Retro terminal |
| `Mod+Space` | Application launcher |
| `Mod+Shift+W` | CyDev toolbox |
| `Mod+Shift+E` | Exit session |

## Repository layout

```text
assets/       wallpapers and icons
branding/     os-release, issue, motd, banner, logos
build/        remaster.sh, build-iso.sh, post-config.sh
configs/      niri, Noctalia, SDDM theme, kitty, cool-retro-term
docs/         project documentation and report
iso/          place the base Fedora ISO here (not committed)
kickstart/    cydev.ks for the Lorax build
packages/     package lists and build dependencies
scripts/      cy-audit, cy-welcome, cydev-menu, release.sh
tests/        smoke checks
```

## Documentation

- [Architecture](docs/architecture.md)
- [Build guide](docs/build-guide.md)
- [Installation](docs/installation.md)
- [Customization](docs/customization.md)
- [Custom scripts](docs/custom-scripts.md)
- [Testing](docs/testing.md)
- [Troubleshooting](docs/troubleshooting.md)
- [FAQ](docs/faq.md)
- [Presentation & demo guide (Indonesian)](docs/panduan-presentasi.md)
- [Screenshot & VM checklist (Indonesian)](docs/panduan-screenshot.md)
- [Project report (Indonesian)](docs/laporan.md)

## License

CyDev OS is released under the GNU General Public License v3.0.
See [LICENSE](LICENSE).

Fedora, niri, Noctalia, and all bundled packages keep their own licenses.
