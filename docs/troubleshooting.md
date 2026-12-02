# Troubleshooting

## The ISO does not boot

- Verify the checksum: `sha256sum -c SHA256SUMS`.
- Rewrite the USB drive; a partial `dd` produces an unbootable device.
- Try both UEFI and legacy BIOS modes in the firmware settings.
- In QEMU, make sure the ISO is attached with `-cdrom` and `-boot d`.

## Black screen after GRUB

- At the GRUB menu, choose the "basic graphics mode" entry.
- In QEMU, add `-vga std` or `-device virtio-vga`.
- Verify the base ISO boots correctly before remastering.

## Black screen on VirtualBox / QEMU

niri needs a working GL/DRM device. On VirtualBox:

- VM Settings → Display → enable **3D Acceleration** and give the VM at least
  128 MB video memory.
- Without 3D acceleration the SDDM/niri session can show a black screen.

On QEMU, use a GPU-backed display, for example:

```bash
qemu-system-x86_64 -m 4096 -smp 2 -cdrom output/CyDev-OS-44-x86_64.iso -boot d \
  -device virtio-vga-gl -display gtk,gl=on
```

If it is still black, choose "basic graphics mode" in the GRUB menu and check
`journalctl -u sddm`.

## SDDM does not autologin

- Check `/etc/sddm.conf.d/10-cydev.conf` inside the image:
  ```ini
  [Autologin]
  User=liveuser
  Session=niri
  Relogin=false

  [General]
  DisplayServer=x11
  GreeterEnvironment=QML_XHR_ALLOW_FILE_READ=1
  ```
- Confirm the session file exists: `ls /usr/share/wayland-sessions/niri.desktop`.
- Check `/etc/sysconfig/livesys`; it should be `livesys_session="niri"`.
- Check the service: `systemctl status sddm` and `journalctl -u sddm`.
- Rebuild with `sudo ./build/remaster.sh --skip-install`.

## niri starts but Noctalia is missing

- Verify the package: `rpm -q noctalia quickshell`.
- Start it manually: `noctalia --daemon`.
- Check the niri config has `spawn-at-startup "noctalia" "--daemon"`.
- Check the session log: `journalctl --user -u niri` (if configured) or the
  terminal output.

## No wallpaper

- Check the file: `ls -l /usr/share/backgrounds/cydev/cydev-wallpaper.png`.
- If it is missing, link the Noctalia wallpaper:
  ```bash
  sudo ln -sf /usr/share/noctalia/assets/noctalia-wallpaper.png \
      /usr/share/backgrounds/cydev/cydev-wallpaper.png
  ```
- Restart the session or run:
  ```bash
  noctalia msg wallpaper-set /usr/share/backgrounds/cydev/cydev-wallpaper.png
  ```

## Build fails at package installation

- Make sure the host has network access and DNS.
- Disable third-party repositories in the base image if they are unreachable.
- Check the error inside `build/work/rootfs` and re-run with `--clean`.
- Ensure enough disk space (`df -h`); the work directory can exceed 10 GB.

## `mkfs.erofs` fails with a SELinux context error

The script falls back to a build without `--file-contexts`. If labels are
still wrong, rebuild with `--clean` and verify that the base image has
`/etc/selinux/targeted/contexts/files/file_contexts`.

## ISO is larger than 2 GiB for GitHub Releases

This is expected. Publish the ISO on a mirror (Google Drive, SourceForge,
Internet Archive) and attach only `SHA256SUMS` to the GitHub release. See
`RELEASE.md`.

## `cool-retro-term` looks wrong

Use the built-in default CRT profile:

```bash
cool-retro-term --default-settings
```

Right-click the terminal to choose another profile. `kitty` is available as a
fallback terminal with a matching palette.
