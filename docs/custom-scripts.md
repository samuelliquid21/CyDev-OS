# Custom Scripts

CyDev OS ships three commands in `/usr/local/bin`. Sources live in `scripts/`.

## cy-audit

Purpose: produce a timestamped network audit report.

```bash
cy-audit                 # write to ~/Reports/
cy-audit --scan          # also scan the default gateway with nmap
cy-audit -o /tmp/report  # custom output directory
```

Report contents:

- network interfaces and link status
- default gateway and routes
- DNS configuration (`resolvectl` or `/etc/resolv.conf`)
- listening ports (`ss`)
- internet connectivity (`ping 1.1.1.1`)
- optional quick TCP scan of the gateway

Test:

```bash
cy-audit
ls -l ~/Reports/
```

## cy-welcome

Purpose: show the CyDev banner, system summary, and quick command reference.
It runs once per boot from `/etc/profile.d/cydev-welcome.sh` when a terminal
opens.

```bash
cy-welcome
```

## cydev-menu

Purpose: an interactive TUI toolbox. It uses `whiptail` when available and
falls back to a plain menu.

Actions:

1. Network audit (`cy-audit`)
2. TCP port scan (`nmap`)
3. Packet capture (`tcpdump`, uses sudo)
4. DNS lookup (`dig`)
5. Quick HTTP server (`python3 -m http.server`)
6. System/bandwidth monitor (`btop`, `nload`, or `top`)
7. Wireshark
8. System information (`fastfetch`)

Launch from the desktop with `Mod+Shift+W`, or:

```bash
cydev-menu
```

## Integration points

| Item | Location |
| --- | --- |
| Scripts | `/usr/local/bin/` |
| Welcome hook | `/etc/profile.d/cydev-welcome.sh` |
| Desktop entry | `/usr/share/applications/cydev-menu.desktop` |
| Default terminal | `/etc/environment` (`TERMINAL=cool-retro-term`) |
| Key binding | `configs/niri/config.kdl` (`Mod+Shift+W`) |

## Design notes

- Scripts avoid hard dependencies where possible and check with `command -v`.
- Destructive actions (packet capture) use `sudo` only when needed.
- Reports are written under the user's home, not system directories.
- All scripts pass `bash -n`; the repository CI runs shellcheck.
