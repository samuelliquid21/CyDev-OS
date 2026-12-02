# FAQ

### Is CyDev OS a new Linux distribution?

No. It is a remaster of Fedora 44 with a custom package set, desktop, branding,
and scripts. Fedora provides the base system and package repositories.

### Why Fedora and not Ubuntu?

The project targets Fedora tooling: Lorax for remastering, EROFS live images,
SELinux, and current Wayland packages (niri, Noctalia). Cubic, the tool often
used for Ubuntu remasters, does not support Fedora.

### Why niri and Noctalia?

niri is a lightweight scrollable-tiling Wayland compositor with a small
resource footprint. Noctalia provides a complete shell (bar, launcher,
notifications) without pulling in a full desktop environment.

### Why cool-retro-term?

It matches the cyber/CRT identity and is installed from the official Fedora
repository. kitty remains available for users who prefer a conventional
terminal.

### Can I install it to disk?

The image is a live system. You can install Fedora normally and apply the same
packages and configs, but CyDev OS itself does not include an installer flow.
The focus is a reproducible live lab environment.

### Does it work without internet?

Booting works offline. Tools that need the network (package installs, external
scans, DNS lookups) require connectivity.

### Is it safe to use the security tools?

Only use nmap, hydra, Wireshark, and similar tools on systems and networks you
own or are explicitly authorized to test. Unauthorized scanning is illegal in
many jurisdictions.

### Why is the ISO hosted outside GitHub?

GitHub release assets are limited to 2 GiB per file. The ISO is larger, so it
is hosted on a mirror and verified with `SHA256SUMS`.

### Can I contribute?

Yes. See [CONTRIBUTING.md](../CONTRIBUTING.md).
