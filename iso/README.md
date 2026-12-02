# Base ISO

Place the official Fedora Workstation Live ISO here before building:

```text
iso/Fedora-Workstation-Live-44-1.7.x86_64.iso
```

ISO files are not committed to Git (see `.gitignore`). Download it from the
Fedora website or use your existing copy.

The remaster script picks the first matching file:

```bash
find iso -maxdepth 1 -name 'Fedora-*-Live-*.iso' | sort | head -1
```

Override it with:

```bash
BASE_ISO=/path/to/Fedora-Workstation-Live-44.iso sudo ./build/remaster.sh
```
