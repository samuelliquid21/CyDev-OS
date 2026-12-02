# Build Guide

CyDev OS can be built in two ways:

1. **Remaster** the official Fedora Live ISO (recommended, fast, no KVM needed).
2. **Build from scratch** with Lorax `livemedia-creator` using the kickstart.

## Requirements

- Fedora 44 host (or a Fedora container with privileged mounts).
- Root access (`sudo`).
- About 25 GB free disk space.
- Network access to Fedora repositories.
- The official Fedora Workstation Live 44 ISO in `iso/`.

Install build dependencies:

```bash
sudo dnf install -y $(grep -vE '^[[:space:]]*(#|$)' packages/build-deps.txt)
```

## Why Lorax and EROFS?

Fedora's official remastering tool is **Lorax**. Cubic and Linux Live Kit are
Ubuntu/Debian tools, and Archiso is Arch-only, so none of them apply to
Fedora. `livemedia-creator` (Lorax) is the closest Fedora equivalent to Cubic;
`mkksiso` (also Lorax) injects kickstarts and files into an existing ISO.

Fedora 44 live media stores the root filesystem as **EROFS**, not SquashFS.
The remaster script handles this with `fsck.erofs` and `mkfs.erofs`.

## Primary pipeline: build/remaster.sh

```bash
# Put the base ISO in iso/ first
sudo ./build/remaster.sh

# Rebuild only branding/config, skip package installation
sudo ./build/remaster.sh --skip-install

# Force re-extraction of the base live filesystem
sudo ./build/remaster.sh --fresh

# Start from a clean work directory
sudo ./build/remaster.sh --clean

# Use a different base ISO
BASE_ISO=/path/to/Fedora-Workstation-Live-44.iso sudo ./build/remaster.sh
```

### What the script does

1. Extracts `LiveOS/squashfs.img` (EROFS) and `/boot/grub2/grub.cfg`.
2. Extracts the root filesystem with SELinux labels and xattrs preserved.
3. Bind-mounts `/proc`, `/sys`, `/dev`; copies DNS into the chroot.
4. Installs `packages/cydev-packages.txt` with dnf.
5. Copies branding, scripts, the Echo SDDM theme, and `/etc/skel` configs.
6. Runs `build/post-config.sh` inside the chroot:
   - hostname, timezone, live session, SDDM autologin, livesys hook,
   - services, welcome banner, cleanup.
7. Rebuilds the EROFS image with `mkfs.erofs`.
8. Patches the GRUB menu title and `CDLABEL`.
9. Repacks with `xorriso`, preserving the boot catalog.
10. Writes `output/CyDev-OS-44-x86_64.iso` and `output/SHA256SUMS`.

### Output

```text
output/CyDev-OS-44-x86_64.iso
output/SHA256SUMS
```

## Alternative: build/build-iso.sh (Lorax)

```bash
sudo ./build/build-iso.sh
# or force no-virt mode
LMC_NO_VIRT=1 sudo ./build/build-iso.sh
```

This uses `kickstart/cydev.ks` with `livemedia-creator --make-iso`. It needs
KVM for reasonable speed; without KVM the script adds `--no-virt`.
Because `livemedia-creator` cannot read the project tree from its chroot, the
script embeds the Echo SDDM theme into a temporary copy of the kickstart.

## Customizing the package set

Edit `packages/cydev-packages.txt`, one package per line. Lines starting with
`#` are ignored.

## Changing the desktop or scripts

Edit the files under `configs/` and `scripts/`. The remaster script copies them
into the image at build time; no manual chroot work is needed.

## Rebuilding without reinstalling packages

During development, use:

```bash
sudo ./build/remaster.sh --skip-install
```

A normal run also reuses `build/work/rootfs` when it exists, so a failed build
resumes quickly; it re-runs `dnf install` (idempotent). `--skip-install` skips
the package step entirely, and `--fresh` discards the rootfs and re-extracts
the base filesystem.

## Notes

- The ISO is larger than the GitHub release asset limit (2 GiB). Host it on a
  mirror and publish `SHA256SUMS`; see `RELEASE.md`.
- Always test the produced ISO in QEMU or on a spare USB drive before
  distributing it.
