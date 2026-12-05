<div align="center">

<img src="assets/wallpapers/cydev-wallpaper.png" alt="CyDev OS wallpaper" width="100%" />

# CyDev OS

**Cyber & Network Development Operating System**

A Fedora 44 remaster for students and practitioners who learn security,
networking, and development on a single, ready-to-use live system.

[![Status](https://img.shields.io/badge/status-active-brightgreen?style=for-the-badge)](#)
[![Base](https://img.shields.io/badge/base-Fedora%2044-294172?style=for-the-badge&logo=fedora&logoColor=white)](#)
[![Desktop](https://img.shields.io/badge/desktop-niri%20%2B%20Noctalia-39ff14?style=for-the-badge)](#)
[![Arch](https://img.shields.io/badge/arch-x86__64-informational?style=for-the-badge)](#)
[![License](https://img.shields.io/badge/license-GPL--3.0-green?style=for-the-badge)](LICENSE)
[![Made in Indonesia](https://img.shields.io/badge/made%20in-Indonesia-red?style=for-the-badge)](#)

[![Build ISO](https://img.shields.io/badge/build-ISO-blue?style=flat-square)](#build-from-source)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen?style=flat-square)](CONTRIBUTING.md)

**Built with 🖤 by [HIP-HIP-HORE](#-team) · UPN "Veteran" Jakarta**

[Overview](#-overview) ·
[Features](#-features) ·
[Quick Start](#-quick-start) ·
[Build](#-build-from-source) ·
[Team](#-team) ·
[Docs](#-documentation)

</div>

---

## 🔭 Overview

CyDev OS is a remastered **Fedora 44** live image built for cyber security and
network development practice. It ships a lightweight Wayland desktop, a
CRT-style terminal, a curated security/network toolkit, and small helper
commands that tie the tools together.

| Property | Detail |
| --- | --- |
| **Base** | Fedora 44 (x86_64), live ISO |
| **Desktop** | niri scrollable-tiling compositor + Noctalia shell |
| **Terminal** | cool-retro-term (default), kitty (fallback) |
| **Boot** | BIOS and UEFI, live USB or virtual machine |
| **Build** | Reproducible remaster pipeline with Lorax/EROFS + xorriso |
| **Session** | `liveuser` · passwordless sudo · `niri` |

> ⚡ Boot it, plug in, and start learning — no install required.

## ✨ Features

| Area | Included |
| --- | --- |
| 🖥️ Desktop | niri, Noctalia, swaybg, SDDM (Echo theme), XWayland, Thunar |
| 💻 Terminal | cool-retro-term, kitty |
| 🛡️ Security | nmap, Wireshark, tcpdump, hydra, john, whois, OpenSSL |
| 🌐 Networking | iproute, traceroute, mtr, iperf3, socat, dnsmasq, dig |
| 🗄️ Network services | nginx, PostgreSQL, SQLite Browser |
| ⚙️ Development | gcc/g++, Python 3, Node.js/npm, Java, git, gdb, cmake, podman |
| 📊 Monitoring | btop, htop, nload, iftop |
| 🧰 Custom commands | `cy-audit`, `cy-welcome`, `cydev-menu` |

## 📥 Download

CyDev OS 44 is distributed through **SourceForge** because the ISO exceeds the
GitHub release asset limit (2 GiB per file).

| File | Size | Link |
| --- | --- | --- |
| `CyDev-OS-44-x86_64.iso` | 4.1 GiB | [**Download ISO**](https://sourceforge.net/projects/hiphiphore-cydev-os44/files/CyDev-OS-44-x86_64.iso/download) |
| `SHA256SUMS` | 89 B | [Download checksum](https://sourceforge.net/projects/hiphiphore-cydev-os44/files/SHA256SUMS/download) |

> 📦 Browse all files: [SourceForge — CyDev-OS](https://sourceforge.net/projects/hiphiphore-cydev-os44/files/)

**System information**

| Specification | Details |
| --- | --- |
| Version | 44 |
| Architecture | x86_64 |
| Base OS | Fedora 44 Workstation |
| Desktop | niri + Noctalia |
| Distribution | SourceForge |

**Verify the download**

```bash
sha256sum -c SHA256SUMS
# CyDev-OS-44-x86_64.iso: OK
```

## 🚀 Quick start

Download the ISO from the mirror listed in
[docs/installation.md](docs/installation.md), verify `SHA256SUMS`, then write
it to a USB drive or boot it in a virtual machine.

```bash
# Clone the repository
git clone https://github.com/samuelliquid21/CyDev-OS.git
cd CyDev-OS

# Download + verify the ISO
./install.sh --iso

# Write it to a USB device (destructive!)
./install.sh --usb /dev/sdX

# Or boot it in QEMU
./install.sh --vm
```

**Default live login:** user `liveuser`, passwordless sudo, session `niri`.

## 🔨 Build from source

The primary pipeline remasters the official Fedora Live ISO:

```bash
sudo dnf install -y $(grep -v '^#' packages/build-deps.txt)
# place Fedora-Workstation-Live-44-*.iso in iso/
sudo ./build/remaster.sh
```

**Output:** `output/CyDev-OS-44-x86_64.iso` and `output/SHA256SUMS`.

An alternative "from scratch" build uses the official Fedora tool Lorax:

```bash
sudo ./build/build-iso.sh
```

See [docs/build-guide.md](docs/build-guide.md) for details.

## 🧰 Custom commands

| Command | Description |
| --- | --- |
| `cy-audit` | Network audit report: interfaces, routes, DNS, ports, connectivity |
| `cy-welcome` | Retro banner and quick tool summary |
| `cydev-menu` | TUI toolbox for scanning, capture, DNS, HTTP server, monitoring |

### ⌨️ Key bindings (niri)

| Keys | Action |
| --- | --- |
| `Mod+Enter` | Retro terminal |
| `Mod+Space` | Application launcher |
| `Mod+Shift+W` | CyDev toolbox |
| `Mod+Shift+E` | Exit session |

## 📁 Repository layout

```text
assets/       wallpapers and icons
branding/     os-release, issue, motd, banner, logos
build/        remaster.sh, build-iso.sh, post-config.sh
configs/      niri, Noctalia, SDDM theme, kitty, cool-retro-term
docs/         project documentation
iso/          place the base Fedora ISO here (not committed)
kickstart/    cydev.ks for the Lorax build
packages/     package lists and build dependencies
scripts/      cy-audit, cy-welcome, cydev-menu, release.sh
tests/        smoke checks
```

## 👥 Team

<div align="center">

### HIP-HIP-HORE

**Universitas Pembangunan Nasional "Veteran" Jakarta**

*"I use Fedora btw."*

</div>

CyDev OS was designed and built by **HIP-HIP-HORE**, a student team from
**UPN "Veteran" Jakarta**, as a hands-on project in Linux remastering, system
integration, and security tooling. The project is a learning platform: every
script, config, and build step is documented so the next generation can pick it
up and improve it.

Want to join the mission? Read [CONTRIBUTING.md](CONTRIBUTING.md).

## 📚 Documentation

- [Architecture](docs/architecture.md) — system design and boot flow
- [Build guide](docs/build-guide.md) — how the ISO is remastered
- [Installation](docs/installation.md) — download, verify, USB, and VM
- [Customization](docs/customization.md) — branding, desktop, and terminal
- [Custom scripts](docs/custom-scripts.md) — `cy-audit`, `cy-welcome`, `cydev-menu`
- [Testing](docs/testing.md) — test plan and expected results
- [Troubleshooting](docs/troubleshooting.md) — common problems and fixes
- [FAQ](docs/faq.md) — frequently asked questions
- [Credits](docs/credits.md) — upstream projects and acknowledgements

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Please read
[CONTRIBUTING.md](CONTRIBUTING.md) and our
[Code of Conduct](CODE_OF_CONDUCT.md) before opening a pull request.

## 📄 License

CyDev OS is released under the **GNU General Public License v3.0**.
See [LICENSE](LICENSE).

Fedora, niri, Noctalia, and all bundled packages keep their own licenses.

<div align="center">

**⭐ If you find CyDev OS useful, give the repository a star! ⭐**

Made with ❤️ in Jakarta, Indonesia

</div>
