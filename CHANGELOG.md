# Changelog

All notable changes to CyDev OS are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and the project uses [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-02

### Added

- Initial CyDev OS release based on Fedora 44 (x86_64).
- niri + Noctalia Wayland desktop with custom key bindings.
- SDDM display manager with autologin into the niri session.
- Echo SDDM login theme (MIT) with JetBrains Mono.
- cool-retro-term as the default terminal, kitty as fallback.
- Security toolset: nmap, Wireshark, tcpdump, hydra, john, whois, OpenSSL.
- Network toolset: iproute, traceroute, mtr, iperf3, socat, dnsmasq, dig.
- Network services: nginx, PostgreSQL, SQLite Browser.
- Development toolset: gcc/g++, Python 3, Node.js/npm, Java, git, gdb, cmake, podman.
- Monitoring tools: btop, htop, nload, iftop.
- Custom commands: `cy-audit`, `cy-welcome`, `cydev-menu`.
- Branding: logo, wallpaper, os-release, issue, motd, banner.
- Remaster pipeline using EROFS, mkfs.erofs and xorriso.
- Alternative Lorax/livemedia-creator kickstart build.
- ISO installer helper (`install.sh`) and release helper (`scripts/release.sh`).
- Project documentation and Indonesian final report.

### Notes

- The ISO is distributed from a mirror because GitHub release assets are
  limited to 2 GiB per file.
- The live user has passwordless sudo; this is intentional for the lab use case.
