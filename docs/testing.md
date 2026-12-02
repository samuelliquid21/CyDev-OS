# Testing

## Test environment

| Item | Value |
| --- | --- |
| Host | Fedora 44, x86_64, 4 vCPU, 8 GB RAM |
| Virtualization | QEMU without KVM (TCG) during development |
| Base ISO | Fedora-Workstation-Live-44-1.7.x86_64.iso |
| Output | `output/CyDev-OS-44-x86_64.iso` |

## Scenario and expected results

| No | Scenario | Steps | Expected result | Status |
| --- | --- | --- | --- | --- |
| 1 | ISO boots | Boot the ISO in QEMU | GRUB shows "Start CyDev OS" | `<fill>` |
| 2 | Autologin | Wait for SDDM | `liveuser` logged into the niri session | `<fill>` |
| 2b | Login theme | Log out of niri | Echo SDDM terminal theme appears with JetBrains Mono | `<fill>` |
| 3 | Desktop | Observe screen | Noctalia bar and CyDev wallpaper visible | `<fill>` |
| 4 | Terminal | Press `Mod+Enter` | cool-retro-term opens with CRT style | `<fill>` |
| 5 | Launcher | Press `Mod+Space` | Noctalia launcher opens | `<fill>` |
| 6 | Identity | `cat /etc/os-release` | `NAME="CyDev OS"`, `ID=cydev` | `<fill>` |
| 7 | Audit script | `cy-audit` | Report written to `~/Reports/` | `<fill>` |
| 8 | Toolbox | `cydev-menu` | Menu opens and actions run | `<fill>` |
| 9 | Security tools | Launch `nmap`, `wireshark` | Applications start | `<fill>` |
| 10 | Network services | `sudo systemctl start nginx` | Service starts, page served locally | `<fill>` |
| 11 | Database | `sudo systemctl start postgresql` | Service starts | `<fill>` |
| 12 | Connectivity | `ping -c 4 1.1.1.1` | Replies received | `<fill>` |
| 13 | USB boot | Write ISO to USB and boot | System boots on hardware | `<fill>` |
| 14 | UEFI boot | Boot in UEFI mode | System boots | `<fill>` |
| 15 | BIOS boot | Boot in legacy mode | System boots | `<fill>` |

Replace `<fill>` with **Pass** or **Fail** after running the tests, and attach
screenshots under `docs/images/` (create the directory when adding real
captures).

## How to run the main tests

```bash
# Boot
qemu-system-x86_64 -m 4096 -smp 2 -cdrom output/CyDev-OS-44-x86_64.iso -boot d -nic user

# Inside the live session
cat /etc/os-release
hostnamectl
cy-audit --scan
cydev-menu
nmap -V
wireshark --version
sudo systemctl start nginx
curl -I http://localhost
sudo systemctl start postgresql
sudo systemctl status postgresql
```

## Build validation

```bash
# Script syntax
for f in scripts/* build/*.sh install.sh configs/noctalia/apply.sh; do bash -n "$f"; done

# Shellcheck (CI runs this)
shellcheck -S error scripts/* build/*.sh install.sh configs/noctalia/apply.sh

# Kickstart syntax
ksvalidator -v F44 kickstart/cydev.ks
```

## Limitations

- The development host has no KVM, so QEMU tests run slowly with software
  emulation. This does not affect the produced ISO.
- Real USB/UEFI/BIOS testing must be done on physical hardware.
- The live session is read-only; changes are lost after reboot.
- SELinux may deny tools that need raw sockets unless run with the expected
  permissions; use `sudo` where required.

## Results summary

| Area | Result |
| --- | --- |
| Boot | `<fill>` |
| Desktop | `<fill>` |
| Applications | `<fill>` |
| Custom scripts | `<fill>` |
| Network | `<fill>` |
| Identity | `<fill>` |
