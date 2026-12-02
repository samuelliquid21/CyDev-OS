# Architecture

## Goals

CyDev OS is a learning-oriented live system. It should boot quickly on a USB
drive or virtual machine, provide a complete security and networking toolkit,
and be reproducible from a small set of source files in this repository.

## Layers

```text
+-------------------------------------------------------------+
| User session                                                |
|   niri (Wayland compositor) + Noctalia (shell/launcher)     |
|   cool-retro-term / kitty / GUI tools                       |
+-------------------------------------------------------------+
| Custom layer (this repository)                              |
|   branding, /etc/skel configs, /usr/local/bin scripts       |
+-------------------------------------------------------------+
| Fedora 44 packages                                          |
|   security, networking, development, monitoring             |
+-------------------------------------------------------------+
| Fedora Live base                                            |
|   kernel, dracut-live, livesys, SDDM, SELinux enforcing     |
+-------------------------------------------------------------+
| Live filesystem image (EROFS) inside the ISO                |
+-------------------------------------------------------------+
```

## Boot flow

1. Firmware boots the ISO through El Torito (BIOS) or UEFI.
2. GRUB loads `/boot/x86_64/loader/linux` and `initrd` from the ISO.
3. The kernel command line uses `root=live:CDLABEL=CYDEV_OS rd.live.image`.
4. dracut discovers `LiveOS/squashfs.img`, which is an **EROFS** image on
   Fedora 44, and mounts it as the read-only root.
5. `livesys` creates the `liveuser` account and copies `/etc/skel`.
6. `livesys-session-extra` re-applies the CyDev hostname, SDDM autologin, and
   user configuration after livesys has run.
7. SDDM autologins `liveuser` into the `niri` Wayland session.
8. niri starts `swaybg` and `noctalia --daemon`, then applies the dark theme
   and wallpaper.

## Filesystem image

Fedora 44 live media uses EROFS for `LiveOS/squashfs.img`. The remaster
pipeline therefore:

1. Extracts the EROFS image with `fsck.erofs --extract --xattrs --preserve`.
2. Modifies the extracted root filesystem inside a chroot.
3. Rebuilds the image with `mkfs.erofs -zlzma -C65536`, applying SELinux file
   contexts from the rootfs policy.
4. Replaces `/LiveOS/squashfs.img` in the ISO with `xorriso`.

The original boot catalog, MBR/GPT layout, and boot images are preserved with
`-boot_image any replay`.

## Repository layout

```text
assets/                  wallpapers and icons
branding/                identity files copied into the image
build/remaster.sh        primary build pipeline
build/build-iso.sh       Lorax/livemedia-creator alternative
build/post-config.sh     chroot post-configuration
configs/niri/            desktop key bindings and startup
configs/noctalia/        shell profile helper
configs/kitty/           fallback terminal theme
configs/cool-retro-term/ terminal documentation
kickstart/cydev.ks       from-scratch live definition
packages/                package and build dependency lists
scripts/                 runtime helper scripts
docs/                    documentation and report
```

## Security model

- SELinux is enforcing.
- The firewall is enabled.
- `liveuser` has passwordless sudo for lab convenience.
- sshd is disabled by default.
- The system is a live image: changes are lost on reboot unless the user adds
  persistent storage.
