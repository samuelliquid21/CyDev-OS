# Installation

CyDev OS is distributed as a live ISO (just like Fedora Workstation Live).
You can boot it from a USB drive or a virtual machine to test everything in
the live session, and optionally install/partition it to disk anytime using
**Install CyDev OS** (`cy-install` / Anaconda).

## Download

The ISO is hosted on an external mirror (recommended: **SourceForge**) because
GitHub release assets are limited to 2 GiB per file.

- **ISO (SourceForge)**: [CyDev-OS-44-x86_64.iso](https://sourceforge.net/projects/hiphiphore-cydev-os44/files/CyDev-OS-44-x86_64.iso/download) (4.1 GiB)
- **Checksum**: [SHA256SUMS](https://sourceforge.net/projects/hiphiphore-cydev-os44/files/SHA256SUMS/download)
- **All files**: [SourceForge — CyDev-OS](https://sourceforge.net/projects/hiphiphore-cydev-os44/files/)

You can also use the helper:

```bash
git clone https://github.com/samuelliquid21/CyDev-OS.git
cd CyDev-OS

# Use the default URL from the repository
./install.sh --iso

# Or point at your SourceForge mirror
./install.sh --mirror "https://sourceforge.net/projects/hiphiphore-cydev-os44/files/CyDev-OS-44-x86_64.iso/download" --iso
```

## Verify

Always verify the ISO before writing it:

```bash
sha256sum -c SHA256SUMS
# or
./install.sh --check
```

## Write to a USB drive

> This erases the target device.

```bash
lsblk                       # identify the USB device, for example /dev/sdb
sudo ./install.sh --usb /dev/sdb
```

The script asks you to type `WRITE` before erasing the device.

Manual alternative:

```bash
sudo dd if=CyDev-OS-44-x86_64.iso of=/dev/sdX bs=8M status=progress oflag=sync
sudo sync
```

## Boot in a virtual machine

```bash
sudo dnf install -y qemu-system-x86
./install.sh --vm
```

Manual QEMU command:

```bash
qemu-system-x86_64 \
  -m 4096 -smp 2 \
  -cdrom CyDev-OS-44-x86_64.iso \
  -boot d \
  -nic user
```

Add `-enable-kvm` when `/dev/kvm` is available.

For VirtualBox, enable **Settings → Display → 3D Acceleration** before booting.
niri needs GL/DRM; without 3D acceleration the session can show a black screen.

## First boot

1. The GRUB menu shows **Start CyDev OS**.
2. SDDM autologins the `liveuser` account.
3. The niri session starts with Noctalia.
4. Press `Mod+Enter` to open the retro terminal.

Default credentials:

| Item | Value |
| --- | --- |
| User | `liveuser` |
| Password | none (passwordless login) |
| sudo | passwordless |
| Session | `niri` |

## Persistence & Disk Installation

The live session is read-only: changes are lost on reboot. This is intentional
for a lab image. To install CyDev OS permanently with custom disk partitions,
launch **Install CyDev OS** from the Noctalia launcher (`Mod+R` / `Mod+Space`)
or run `cy-install` in the terminal to start the Fedora Anaconda installer.

## Disk requirements

| Target | Minimum |
| --- | --- |
| USB drive | 4 GB |
| VM RAM | 2 GB (4 GB recommended) |
| VM disk | none required for live boot |
