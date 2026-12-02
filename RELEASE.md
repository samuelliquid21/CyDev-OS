# Release Guide

This document describes how to publish a CyDev OS release.

## 1. Prepare

1. Update `CHANGELOG.md` with the new version.
2. Make sure the build is clean:
   ```bash
   sudo ./build/remaster.sh --clean
   ```
3. Verify the ISO boots in QEMU (see `docs/testing.md`).

## 2. Configure the repository

The default URLs in `README.md` and `install.sh` use:

```text
https://github.com/CyDev-OS/CyDev-OS
```

Replace `CyDev-OS/CyDev-OS` with your own GitHub owner/repository before
publishing, or set these environment variables at install time:

- `CYDEV_ISO_URL` — direct download URL of the ISO.
- `CYDEV_SUMS_URL` — direct download URL of `SHA256SUMS`.

## 3. Upload the ISO to a mirror

GitHub release assets are limited to **2 GiB per file**. The Fedora-based ISO
is larger, so it must be hosted on a mirror:

- Google Drive (make the link public: "Anyone with the link").
- SourceForge.
- Internet Archive.

Upload `output/CyDev-OS-44-x86_64.iso` and keep `output/SHA256SUMS` next to it.

## 4. Create the GitHub release

```bash
./scripts/release.sh --tag v1.0.0 --iso output/CyDev-OS-44-x86_64.iso
```

The script attaches release notes and `SHA256SUMS`. For ISOs under 2 GiB it
also attaches the ISO itself.

If `gh` is not installed, the script prints the manual `git tag` and upload
commands.

## 5. Update the links

- Put the mirror URL in `docs/installation.md`.
- Update `CYDEV_ISO_URL` in the installation instructions.
- Confirm all links are publicly accessible (no login request).
