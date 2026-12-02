# CyDev OS Documentation

Start here depending on what you need.

| Document | Purpose |
| --- | --- |
| [architecture.md](architecture.md) | System design, boot flow, and repository layout |
| [build-guide.md](build-guide.md) | How the ISO is remastered and repacked |
| [installation.md](installation.md) | Download, verify, USB, and VM installation |
| [customization.md](customization.md) | Branding, desktop, terminal, and key bindings |
| [custom-scripts.md](custom-scripts.md) | `cy-audit`, `cy-welcome`, and `cydev-menu` |
| [testing.md](testing.md) | Test plan, expected results, and limitations |
| [troubleshooting.md](troubleshooting.md) | Common problems and fixes |
| [faq.md](faq.md) | Frequently asked questions |
| [panduan-presentasi.md](panduan-presentasi.md) | Presentation, demo commands, release & screenshot guide (Indonesian) |
| [panduan-screenshot.md](panduan-screenshot.md) | Detailed screenshot & testing checklist (Indonesian) |
| [video-script.md](video-script.md) | Presentation/demo outline (Indonesian) |
| [credits.md](credits.md) | Upstream projects and acknowledgements |
| [laporan.md](laporan.md) | Final project report (Indonesian) |

## Quick facts

- Base distribution: Fedora 44, x86_64
- Live filesystem: EROFS (`LiveOS/squashfs.img`)
- Desktop: niri + Noctalia
- Terminal: cool-retro-term (default), kitty (fallback)
- Boot: BIOS and UEFI via GRUB, live USB or VM
- Remaster tools: `fsck.erofs`, `mkfs.erofs`, `xorriso`, Lorax
