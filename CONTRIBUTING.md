# Contributing to CyDev OS

Thanks for taking the time to improve CyDev OS.

## Ways to contribute

- Report bugs with the bug report template.
- Propose features that fit the cyber/network learning focus.
- Improve documentation, scripts, or the remaster pipeline.
- Test the ISO on real hardware or virtual machines and share results.

## Development workflow

1. Fork the repository and create a branch:
   ```bash
   git checkout -b feat/short-description
   ```
2. Make changes. Keep scripts POSIX-friendly and shellcheck-clean where possible.
3. Validate before committing:
   ```bash
   bash -n scripts/*.sh build/*.sh install.sh
   shellcheck scripts/* build/*.sh install.sh
   ```
4. Open a pull request using the template. Describe what changed and how you tested it.

## Coding guidelines

- Shell: Bash with `set -euo pipefail`; quote variables; prefer `command -v`.
- Keep the custom scripts dependency-light and readable on a live system.
- Do not commit build artifacts (`output/`, `build/work/`, ISO files).
- Do not commit local notes under `docs/_local/`.
- Update `CHANGELOG.md` for user-visible changes.

## Commit messages

Use a short imperative subject, for example:

```text
add iftop to monitoring packages
fix sddm autologin on live boot
docs: clarify ISO mirror setup
```

## Reporting security issues

Please do not open public issues for security problems. See [SECURITY.md](SECURITY.md).

## License

By contributing, you agree that your contributions are licensed under the
GNU General Public License v3.0.
