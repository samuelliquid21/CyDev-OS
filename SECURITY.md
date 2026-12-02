# Security Policy

## Supported versions

| Version | Supported |
| --- | --- |
| 1.0.x | Yes |

## Reporting a vulnerability

Do not open a public issue for security problems. Report privately via:

- GitHub Security Advisories (preferred), or
- The maintainer email listed on the repository profile.

Include:

- Affected component (build script, script, package set, ISO).
- Steps to reproduce.
- Impact and any suggested fix.

You can expect an acknowledgement within 7 days.

## Hardening notes

CyDev OS is a **live learning environment**, not a hardened production system:

- The live user has passwordless sudo for convenience.
- SELinux is enforcing; do not disable it for normal use.
- Many security tools (nmap, hydra, Wireshark) must only be used on networks
  and systems you own or are authorized to test.
- Do not expose the live system's services (nginx, PostgreSQL) to untrusted
  networks without additional configuration.

## Verifying downloads

Always verify the ISO before writing it to a USB device:

```bash
sha256sum -c SHA256SUMS
```
