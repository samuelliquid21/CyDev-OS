# Customization

## Identity

| File | Installed to | Purpose |
| --- | --- | --- |
| `branding/os-release` | `/etc/os-release` | OS name and version |
| `branding/issue` | `/etc/issue` | TTY login banner |
| `branding/motd` | `/etc/motd` | Message of the day |
| `branding/banner.txt` | `/usr/share/cydev/banner.txt` | `cy-welcome` banner |
| `branding/logos/cydev-logo.*` | `/usr/share/pixmaps`, icon theme | Logo |
| `assets/wallpapers/cydev-wallpaper.*` | `/usr/share/backgrounds/cydev/` | Wallpaper |

The boot menu title and ISO volume label are patched by `build/remaster.sh`
(`CyDev OS`, `CYDEV_OS`).

## Desktop: niri + Noctalia

The session config lives in `configs/niri/config.kdl` and is installed to
`/etc/skel/.config/niri/config.kdl`.

Startup:

```kdl
spawn-at-startup "swaybg" "-i" "/usr/share/backgrounds/cydev/cydev-wallpaper.png" "-m" "fill"
spawn-at-startup "noctalia" "--daemon"
```

Key bindings:

| Keys | Action |
| --- | --- |
| `Mod+Enter` | cool-retro-term |
| `Mod+Shift+Enter` | kitty |
| `Mod+Space` | Noctalia app launcher |
| `Mod+Shift+W` | CyDev toolbox in a terminal |
| `Mod+Q` | Close window |
| `Mod+H/J/K/L` | Focus window |
| `Mod+1..5` | Switch workspace |
| `Mod+F` | Maximize column |
| `Mod+V` | Toggle floating |
| `Mod+Shift+E` | Exit niri |
| `Print` | Screenshot region (Noctalia) |

Reload niri after editing the config: save the file; niri reloads it
automatically. If it does not, log out and back in.

## Login screen: SDDM (Echo theme)

The display manager is SDDM with autologin into niri. The login theme is
**Echo** (`configs/sddm/echo-sddm/`), installed to
`/usr/share/sddm/themes/echo-sddm/`.

Settings live in `/etc/sddm.conf.d/10-cydev.conf`:

```ini
[Autologin]
User=liveuser
Session=niri
Relogin=false

[General]
DisplayServer=x11
GreeterEnvironment=QML_XHR_ALLOW_FILE_READ=1

[Theme]
Current=echo-sddm
```

The theme needs `qt6-qt5compat` and `jetbrains-mono-fonts`; both are in the
CyDev package set. `GreeterEnvironment` lets the greeter read
`/etc/os-release`, `/proc/version`, and `/proc/uptime` for its system info.
Edit `theme.conf` to switch between `type=pure` (black) and `type=frosted`
(wallpaper + blur).

## Noctalia

Noctalia is a Wayland shell (bar, launcher, notifications, OSD). The helper
`configs/noctalia/apply.sh` sets the dark theme and wallpaper through the
Noctalia IPC once the daemon is running:

```bash
noctalia msg theme-mode-set dark
noctalia msg wallpaper-set /usr/share/backgrounds/cydev/cydev-wallpaper.png
```

## Terminal: cool-retro-term

`cool-retro-term` is the default terminal and already ships a CRT look
(green phosphor, scanlines). To use the built-in default settings explicitly:

```bash
cool-retro-term --default-settings
```

`kitty` is installed as a fallback with a matching palette in
`configs/kitty/kitty.conf`.

## GRUB

The GRUB menu is `/boot/grub2/grub.cfg` inside the ISO. The remaster script
replaces the Fedora menu title with **CyDev OS** and updates the live
`CDLABEL` to `CYDEV_OS`.

## Changing branding

1. Replace the files under `branding/` and `assets/`.
2. Rebuild with:
   ```bash
   sudo ./build/remaster.sh --skip-install
   ```
3. Test the new ISO in QEMU.
