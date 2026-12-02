# Panduan Screenshot & Demo — CyDev OS

Dokumen ini dipakai untuk mengumpulkan bukti screenshot/foto sesuai
ketentuan Tugas Besar Praktikum Sistem Operasi (remastering Linux).

Identitas:
- Kelompok: Hip-Hip-Hore
- Kelas: INFORMATIKANS-B
- Kampus: UPN "Veteran" Jakarta
- Nama OS: CyDev OS 1.0 (Genesis)
- Distro dasar: Fedora 44 (x86_64)
- Target platform: VirtualBox / QEMU (VM), bisa juga USB live

> Tips: ambil screenshot dari VirtualBox lewat menu
> **View → Take Screenshot**, atau tombol Print (Noctalia), atau
> screenshot host. Pastikan **command + output** terlihat, bukan
> cuma hasil akhirnya.

---

## 0. Screenshot Tahap Build (untuk BAB III)

Lakukan di Fedora host/VM build, bukan di guest CyDev.

1. Install dependency build:
   ```bash
   sudo dnf install -y $(grep -vE '^[[:space:]]*(#|$)' packages/build-deps.txt)
   ```
   Screenshot: proses dnf selesai / daftar paket terpasang.

2. Base ISO ada di folder `iso/`:
   ```bash
   ls -lh iso/
   ```
   Screenshot: nama file ISO Fedora.

3. Jalankan remaster:
   ```bash
   sudo ./build/remaster.sh
   ```
   Screenshot: log `[CyDev] Installing packages`, `Rebuilding live
   filesystem`, `Repacking ISO`, `Done`.

4. Hasil build:
   ```bash
   ls -lh output/
   cat output/SHA256SUMS
   sha256sum -c output/SHA256SUMS
   ```
   Screenshot: file `CyDev-OS-44-x86_64.iso`, ukuran, checksum OK.

5. Screenshot struktur project (opsional, bagus untuk lampiran):
   ```bash
   tree -L 2
   ```

---

## 1. Identitas & Konsep OS (BAB I–II)

6. OS release:
   ```bash
   cat /etc/os-release
   ```
7. About panjang (kenapa dibuat, pengembang, terima kasih):
   ```bash
   cy-about
   ```
8. Banner welcome:
   ```bash
   cy-welcome
   ```
9. Logo/identitas fastfetch (harus logo CyDev, bukan Fedora):
   ```bash
   fastfetch
   ```
10. Wallpaper + desktop kosong (niri + Noctalia bar).

---

## 2. Kustomisasi Tampilan (BAB II–III)

11. Desktop dengan wallpaper CyDev.
12. Bar Noctalia (jam, workspace, status).
13. Launcher aplikasi: tekan `Mod+R` atau `Mod+Space`.
14. Overview / workspace: tekan `Mod+O`, lalu screenshot.
15. Pindah workspace: `Mod+2`, `Mod+3` (tunjukkan workspace aktif).
16. Terminal retro `cool-retro-term` (Mod+T / Mod+Enter).
17. File manager Thunar (Mod+E).
18. Hotkey overlay: `Mod+Shift+Slash`.

---

## 3. Aplikasi Tambahan (BAB III–IV)

Ambil screenshot aplikasi benar-benar terbuka/berjalan.

Development:
19. VS Code: buka dari launcher atau `code`, screenshot jendela +
    versi:
    ```bash
    code --version
    ```
20. Neovim: `nvim`, screenshot editor.
21. Node.js + npm:
    ```bash
    node -v
    npm -v
    ```
22. Python, GCC, Git:
    ```bash
    python3 --version
    gcc --version
    git --version
    ```
23. Podman:
    ```bash
    podman --version
    ```

Cyber / network:
24. nmap (scan lokal, aman):
    ```bash
    nmap -sV 127.0.0.1
    ```
25. Wireshark (GUI terbuka).
26. tcpdump:
    ```bash
    sudo tcpdump -i any -c 5 -nn
    ```
27. Versi tool cyber:
    ```bash
    aircrack-ng --help | head
    hashcat --version
    john --list=build-info | head
    nuclei -version
    ffuf -V
    gobuster version
    radare2 -v
    ```
28. Server/database:
    ```bash
    nginx -v
    psql --version
    sqlitebrowser
    ```
29. VPN & privasi:
    ```bash
    protonvpn-app      # atau launcher "Proton VPN"
    tor --version
    proxychains4 -h
    wg --version
    openvpn --version
    ```
30. Analisis ringan:
    ```bash
    yara --version
    p0f -h
    tcpflow -h
    ssldump -h
    ngrep -h
    nethogs -h
    sslscan --version
    python3 -c "import impacket; print('impacket OK')"
    lynis --version
    rkhunter --version
    chkrootkit -V
    foremost -h
    fls -V
    zmap --version
    ```
31. Catatan & password:
    ```bash
    qownnotes
    keepassxc
    ```

---

## 4. Custom Script (BAB III–IV)

32. `cy-welcome` (banner + ringkasan sistem).
33. `cy-audit` (laporan interface, gateway, DNS, port).
34. `cydev-menu` (toolbox TUI) — screenshot menu.
35. `cy-about` (about + identitas kelompok).
36. Screenshot source script (opsional, untuk lampiran):
    ```bash
    sed -n '1,120p' /usr/local/bin/cy-audit
    ```

Efek terminal (poin plus untuk demo):
```bash
cy-fx          # menu efek
cmatrix        # hujan karakter Matrix
cava           # visualizer audio
cbonsai -l     # bonsai ASCII
asciiquarium   # aquarium ASCII
nyancat        # nyan cat
```
Screenshot: menu `cy-fx` + minimal cmatrix dan cava (kalau audio
VM aktif). Ini juga bisa jadi bukti custom script tambahan.

---

## 5. Pengujian (BAB IV)

Buat tabel pengujian lalu screenshot tiap baris.

37. Boot di VirtualBox sampai desktop (GRUB → SDDM → niri).
38. VM Settings → Display: **3D Acceleration ON** (screenshot bukti).
39. GRUB menu bertuliskan **Start CyDev OS**.
40. Login/SDDM theme Echo.
41. Uji keybind: terminal, launcher, file manager, workspace.
42. Uji aplikasi: VS Code, Node/npm, Python, nmap, Wireshark.
43. Uji script: `cy-welcome`, `cy-audit`, `cydev-menu`, `cy-about`.
44. Uji jaringan: `ping`, `curl`, `dig`.
45. Uji shared folder VirtualBox (lihat catatan di bawah).
46. Screenshot kendala (kalau ada), mis. black screen lalu solusi 3D.

Contoh tabel hasil pengujian:

| No | Skenario | Perintah/Aksi | Hasil | Status |
|----|----------|---------------|-------|--------|
| 1 | Boot ISO | Start VM | Desktop niri tampil | Lulus |
| 2 | Terminal | Mod+T | cool-retro-term terbuka | Lulus |
| 3 | npm | `npm -v` | versi tampil | Lulus |
| 4 | Scan lokal | `nmap -sV 127.0.0.1` | port terbaca | Lulus |
| 5 | Custom script | `cy-audit` | laporan tampil | Lulus |

---

## 6. Alur Video Presentasi (maks. 10 menit)

1. Intro: nama OS, kelompok, konsep (0:00–1:00).
2. Distro dasar + target platform (Fedora 44, VirtualBox) (1:00–2:00).
3. Boot: GRUB CyDev → SDDM → desktop (2:00–3:00).
4. Kustomisasi: wallpaper, bar, launcher, workspace, keybind (3:00–5:00).
5. Aplikasi: VS Code, Node/npm, Neovim, nmap, Wireshark (5:00–7:00).
6. Custom script: `cy-welcome`, `cy-audit`, `cydev-menu`, `cy-about` (7:00–8:30).
7. Pengujian + kendala + kesimpulan (8:30–10:00).

Upload ke YouTube, pastikan link bisa diakses dosen.

---

## 6b. Install ke Disk (opsional, seperti Fedora Live)

ISO ini tetap membawa **Anaconda** dari Fedora Workstation Live, jadi
ada opsi "Install to Hard Drive" seperti Fedora.

- Di desktop niri, buka launcher (`Mod+R`) lalu cari
  **Install CyDev OS**, atau jalankan:
  ```bash
  cy-install
  ```
- Screenshot yang bagus untuk laporan:
  - ikon/menu **Install CyDev OS**,
  - layar Anaconda (pemilihan disk, user, password),
  - proses instalasi selesai,
  - reboot ke sistem terinstal dan login dengan akun baru.

Catatan keamanan:
- Sesi **live** memakai `liveuser` sementara (dibuat ulang setiap boot)
  dan hilang saat reboot. Akun yang kamu buat di sesi live **tidak**
  tersimpan ke file ISO.
- Kalau di-**install ke disk**, Anaconda membuat akun baru dengan
  password yang kamu tentukan. `liveuser` tidak ada di sistem
  terinstal, jadi aturan sudo live tidak berlaku.
- Jangan menyimpan data sensitif di sesi live; gunakan install ke disk
  atau VM dengan disk virtual.

## 7. Catatan VirtualBox & Shared Folder

- Wajib: **Settings → Display → 3D Acceleration = ON**, RAM ≥ 4 GB,
  2 CPU, Video Memory 128 MB. Tanpa 3D, niri bisa black screen.
- ISO sudah menyertakan paket Fedora `virtualbox-guest-additions`
  (modul `vboxguest`/`vboxsf`) untuk shared folder dan clipboard.
  Setelah boot, cek:
  ```bash
  systemctl status vboxservice --no-pager
  lsmod | grep vbox
  ```
- Kalau shared folder belum muncul di VM tertentu, install Guest
  Additions dari menu **Devices → Insert Guest Additions CD** lalu
  jalankan installer di guest, atau transfer file lewat ISO/disk
  image / QEMU `virtio-9p`/`virtiofs`.
- Mount manual:
  ```bash
  sudo mkdir -p /mnt/share
  sudo mount -t vboxsf nama_shared_folder /mnt/share
  ```
  Screenshot folder `/mnt/share` berisi file dari host.

---

## 8. Checklist Cepat

- [ ] Foto/screenshot build (dnf, remaster, output ISO, checksum)
- [ ] `cat /etc/os-release`
- [ ] `cy-about`
- [ ] `cy-welcome`
- [ ] `fastfetch` (logo CyDev)
- [ ] Desktop + wallpaper + bar Noctalia
- [ ] Launcher, workspace, overview, hotkey overlay
- [ ] VS Code + versi
- [ ] Neovim
- [ ] Node + npm + Python + GCC + Git + Podman
- [ ] nmap + Wireshark + tcpdump + tool cyber lain
- [ ] nginx + PostgreSQL + SQLite
- [ ] Proton VPN + Tor/proxychains
- [ ] QOwnNotes + KeePassXC
- [ ] YARA/p0f/tcpflow/ssldump/ngrep/sslscan/Impacket/lynis
- [ ] `cy-audit`
- [ ] `cydev-menu`
- [ ] `cy-fx` + cmatrix + cava
- [ ] VM Settings 3D Acceleration
- [ ] GRUB "Start CyDev OS" + SDDM
- [ ] Tabel pengujian + kendala
- [ ] Shared folder (jika dipakai)
- [ ] Video YouTube ≤ 10 menit
