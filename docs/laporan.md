# Laporan Akhir Tugas Besar Praktikum Sistem Operasi

## CyDev OS — Cyber & Network Development Operating System

**Nama Kelompok:** `<isi nama kelompok>`
**Nama Sistem Operasi:** CyDev OS
**Kelas:** `<isi kelas>`
**Distribusi Linux:** Fedora 44 (x86_64)
**Target Platform:** Virtual machine (x86_64) dan USB bootable (BIOS/UEFI)

---

## BAB I — Pendahuluan

### 1.1 Latar Belakang

Pembelajaran keamanan siber dan rekayasa jaringan membutuhkan lingkungan yang
siap pakai, konsisten, dan mudah dipulihkan. Instalasi manual satu per satu
untuk setiap praktikum memakan waktu dan sering menghasilkan konfigurasi yang
berbeda antar perangkat. Sebuah distribusi Linux live yang sudah memuat
perkakas keamanan, jaringan, dan pengembangan dapat mempercepat proses belajar
sekaligus menjaga konsistensi lingkungan.

CyDev OS dikembangkan sebagai remaster Fedora 44 yang berfokus pada dua bidang
tersebut. Sistem ini menyediakan desktop Wayland ringan (niri + Noctalia),
terminal bergaya CRT, seperangkat aplikasi keamanan dan jaringan, serta
perintah kustom yang menyatukan alur kerja praktikum.

### 1.2 Tujuan Pengembangan

1. Menghasilkan distribusi Linux live berbasis Fedora 44 dengan identitas
   CyDev OS.
2. Menyediakan lingkungan siap pakai untuk praktikum keamanan siber dan
   jaringan.
3. Menambahkan aplikasi dan layanan yang relevan dengan tema OS.
4. Membuat perintah kustom yang mengotomatiskan audit jaringan dan akses
   perkakas.
5. Menyediakan proses remastering yang dapat direproduksi dan terdokumentasi.

### 1.3 Target Pengguna dan Kebutuhan

| Target pengguna | Kebutuhan |
| --- | --- |
| Mahasiswa praktikum keamanan/jaringan | Lingkungan siap pakai, alat lengkap, cepat dipulihkan |
| Pemula yang belajar Linux | Desktop sederhana, terminal jelas, dokumentasi |
| Pengajar/asisten | Lingkungan seragam untuk seluruh peserta |
| Pengembang | Compiler, Python, Node.js, container, git |

### 1.4 Ruang Lingkup dan Batasan

**Ruang lingkup:**

- Remaster ISO Fedora 44 menjadi CyDev OS.
- Kustomisasi identitas: nama, logo, wallpaper, os-release, GRUB, terminal.
- Penambahan paket keamanan, jaringan, pengembangan, dan monitoring.
- Custom script: `cy-audit`, `cy-welcome`, `cydev-menu`.
- Pengujian pada mesin virtual dan USB.

**Batasan:**

- Sistem bersifat live (perubahan hilang setelah reboot).
- Fokus pada x86_64; arsitektur lain tidak menjadi target utama.
- Tidak menyediakan installer grafis khusus; instalasi ke disk dilakukan
  dengan installer Fedora bila diperlukan.
- Pengujian di lingkungan pengembangan dilakukan tanpa KVM sehingga emulasi
  berjalan lambat.

---

## BAB II — Perancangan Sistem

### 2.1 Konsep dan Identitas OS

**Nama:** CyDev OS
**Tagline:** Cyber & Network Development Operating System
**Konsep:** Distribusi live untuk belajar keamanan siber dan pengembangan
jaringan, dengan desktop ringan dan terminal bergaya retro.

Identitas visual:

| Elemen | Nilai |
| --- | --- |
| Warna dasar | `#0a0e14` (gelap) |
| Warna aksen | `#39ff14` (hijau neon), `#00e5ff` (cyan) |
| Logo | Perisai dengan sirkuit dan teks CY |
| Wallpaper | 1920×1080, grid sirkuit, judul CyDev OS |
| Terminal | cool-retro-term (fosfor hijau, scanline) |
| Hostname | `cydev` |

### 2.2 Distribusi Linux, Versi, dan Arsitektur

| Item | Nilai |
| --- | --- |
| Distribusi dasar | Fedora Linux 44 |
| Arsitektur | x86_64 |
| Live filesystem | EROFS (`LiveOS/squashfs.img`) |
| Bootloader | GRUB (BIOS + UEFI) |
| Desktop | niri + Noctalia |
| Manajer layar | SDDM (tema Echo) |
| Keamanan | SELinux enforcing, firewall aktif |

### 2.3 Target Platform

- Mesin virtual x86_64 (QEMU, VirtualBox, VMware).
- USB bootable pada perangkat BIOS maupun UEFI.
- RAM minimum 2 GB, disarankan 4 GB.
- Media USB minimum 4 GB.

### 2.4 Fitur Utama

1. **Desktop Wayland ringan** — niri sebagai compositor dan Noctalia sebagai
   shell (bar, launcher, notifikasi).
2. **Terminal retro** — cool-retro-term sebagai terminal default, kitty sebagai
   alternatif.
3. **Perkakas keamanan** — nmap, Wireshark, tcpdump, hydra, john, whois,
   OpenSSL.
4. **Perkakas jaringan** — iproute, traceroute, mtr, iperf3, socat, dnsmasq,
   dig.
5. **Layanan jaringan dan basis data** — nginx, PostgreSQL, SQLite Browser.
6. **Perkakas pengembangan** — gcc/g++, Python 3, Node.js/npm, Java, git, gdb,
   cmake, podman.
7. **Monitoring** — btop, htop, nload, iftop.
8. **Perintah kustom** — `cy-audit`, `cy-welcome`, `cydev-menu`.

### 2.5 Aplikasi Tambahan dan Fungsinya

| Aplikasi | Kategori | Fungsi |
| --- | --- | --- |
| nmap | Keamanan | Pemindaian port dan host |
| Wireshark | Keamanan | Analisis paket |
| tcpdump | Keamanan | Capture paket via CLI |
| hydra | Keamanan | Uji kekuatan kredensial (otorisasi) |
| john | Keamanan | Uji kekuatan hash password |
| nginx | Layanan | Web server untuk latihan |
| PostgreSQL | Basis data | Latihan basis data jaringan |
| dnsmasq | Jaringan | DNS/DHCP ringan |
| sqlitebrowser | Basis data | GUI SQLite |
| btop / nload / iftop | Monitoring | Monitoring sistem dan bandwidth |
| podman | Pengembangan | Container tanpa daemon |

### 2.6 Rancangan Custom Script

| Script | Tujuan | Integrasi |
| --- | --- | --- |
| `cy-audit` | Membuat laporan audit jaringan | `/usr/local/bin`, dipanggil manual |
| `cy-welcome` | Banner dan ringkasan sistem | `/etc/profile.d/cydev-welcome.sh` |
| `cydev-menu` | Menu TUI perkakas | `/usr/local/bin`, keybind `Mod+Shift+W` |

Rancangan `cy-audit`:

- Mengumpulkan interface, route, gateway, DNS, port listening, dan
  konektivitas.
- Menyimpan hasil ke `~/Reports/cy-audit-YYYYMMDD-HHMMSS.txt`.
- Opsi `--scan` menjalankan pemindaian cepat gateway dengan nmap.

Rancangan `cydev-menu`:

- Menu interaktif (whiptail/dialog/fallback bash).
- Aksi: audit, port scan, packet capture, DNS lookup, HTTP server, monitoring,
  Wireshark, dan informasi sistem.

---

## BAB III — Implementasi

### 3.1 Lingkungan dan Tools

| Komponen | Versi/Alat |
| --- | --- |
| Host build | Fedora 44 x86_64 |
| Remaster resmi | Lorax (`livemedia-creator`) 44.7 |
| Ekstraksi live FS | `fsck.erofs` (erofs-utils 1.9.4) |
| Pembuatan live FS | `mkfs.erofs -zlzma -C65536` |
| Repack ISO | `xorriso` 1.5.8 |
| Kickstart | `pykickstart` |
| Desktop | niri 26.04, Noctalia 5.4.1 |
| Terminal | cool-retro-term 1.2.0, kitty 0.47 |

Alur kerja menggunakan dua jalur:

1. **Jalur utama:** remaster ISO Fedora resmi (`build/remaster.sh`).
2. **Jalur alternatif:** build dari kickstart dengan Lorax
   (`build/build-iso.sh`).

Jalur utama dipilih karena tidak memerlukan KVM dan lebih cepat diuji.

### 3.2 Proses Remastering

1. Menyiapkan ISO dasar `Fedora-Workstation-Live-44-1.7.x86_64.iso`.
2. Mengekstrak `LiveOS/squashfs.img` dan `/boot/grub2/grub.cfg` dari ISO.
3. Mengenali jenis filesystem live. Pada Fedora 44, image tersebut adalah
   **EROFS** (bukan SquashFS).
4. Mengekstrak root filesystem:
   `fsck.erofs --extract=rootfs --xattrs --preserve`.
5. Bind mount `/proc`, `/sys`, `/dev`, lalu menyalin konfigurasi DNS.
6. Memasang paket CyDev OS dengan dnf di dalam chroot.
7. Menyalin branding, konfigurasi, dan script.
8. Menjalankan `build/post-config.sh` untuk identitas, sesi live, autologin,
   layanan, dan pembersihan.
9. Membangun ulang image EROFS dengan `mkfs.erofs`.
10. Menambal menu GRUB (`CyDev OS`, `CDLABEL=CYDEV_OS`).
11. Repack ISO dengan `xorriso` dan `-boot_image any replay` agar konfigurasi
    boot BIOS/UEFI tetap utuh.
12. Menghasilkan `output/CyDev-OS-44-x86_64.iso` dan `SHA256SUMS`.

### 3.3 Kustomisasi Tampilan

- **Identitas sistem:** `/etc/os-release` diubah menjadi `NAME="CyDev OS"`,
  `ID=cydev`, `ID_LIKE=fedora`, `PRETTY_NAME="CyDev OS 1.0 (Genesis)"`.
- **Banner:** `/etc/issue`, `/etc/motd`, dan
  `/usr/share/cydev/banner.txt` berisi ASCII art CyDev OS.
- **Wallpaper:** `assets/wallpapers/cydev-wallpaper.png` dipasang ke
  `/usr/share/backgrounds/cydev/`.
- **Logo:** `branding/logos/cydev-logo.png` dipasang ke `/usr/share/pixmaps/`.
- **GRUB:** judul menu diganti menjadi "Start CyDev OS".
- **Desktop:** niri menjalankan `swaybg` dan `noctalia --daemon`; tema gelap dan
  wallpaper diterapkan lewat IPC Noctalia.
- **Terminal:** cool-retro-term menjadi terminal default; kitty disediakan
  sebagai fallback dengan palet retro.

### 3.4 Instalasi dan Konfigurasi Aplikasi

Paket didefinisikan di `packages/cydev-packages.txt` dan dipasang dengan dnf di
dalam chroot. Layanan yang disiapkan:

- NetworkManager (aktif),
- SDDM (aktif, autologin `liveuser`),
- nginx dan PostgreSQL (terpasang; dijalankan manual saat praktikum),
- sshd (nonaktif secara default).

Konfigurasi sesi live:

- `/etc/sysconfig/livesys` diset `livesys_session="niri"`.
- `/var/lib/livesys/livesys-session-extra` mengembalikan hostname `cydev`,
  menulis ulang konfigurasi SDDM autologin, dan menyalin `/etc/skel` ke
  `/home/liveuser`.
- `/etc/sddm.conf.d/10-cydev.conf` diset autologin `liveuser` ke sesi `niri`.
- Tema login **Echo** (MIT) dipasang di `/usr/share/sddm/themes/echo-sddm`
  dengan font JetBrains Mono dan akses info sistem via `GreeterEnvironment`.

### 3.5 Implementasi Custom Script

**cy-audit**

```bash
cy-audit
cy-audit --scan
cy-audit -o /tmp/report
```

Mengumpulkan data interface, route, gateway, DNS, port listening, dan
konektivitas, lalu menyimpannya ke `~/Reports/`.

**cy-welcome**

Menampilkan banner, ringkasan sistem (fastfetch bila tersedia), dan daftar
perintah cepat. Dipanggil sekali per boot melalui
`/etc/profile.d/cydev-welcome.sh`.

**cydev-menu**

Menu TUI untuk audit, port scan, packet capture, DNS lookup, HTTP server,
monitoring, Wireshark, dan informasi sistem. Dapat dibuka dari terminal atau
dengan `Mod+Shift+W`.

### 3.6 Proses Pembuatan ISO

Perintah utama:

```bash
sudo dnf install -y $(grep -vE '^[[:space:]]*(#|$)' packages/build-deps.txt)
sudo ./build/remaster.sh
```

Hasil:

```text
output/CyDev-OS-44-x86_64.iso
output/SHA256SUMS
```

Distribusi ISO dilakukan melalui mirror (Google Drive/SourceForge/Internet
Archive) karena batas aset GitHub Release adalah 2 GiB per file. Repositori
GitHub memuat source code, script build, dokumentasi, dan `install.sh`.

---

## BAB IV — Pengujian dan Evaluasi

### 4.1 Skenario Pengujian

| No | Skenario | Hasil yang diharapkan |
| --- | --- | --- |
| 1 | Boot ISO di QEMU | GRUB menampilkan "Start CyDev OS" |
| 2 | Autologin SDDM | `liveuser` masuk sesi niri |
| 2b | Tema login | Logout dari niri, tema Echo tampil |
| 3 | Desktop | Bar Noctalia dan wallpaper tampil |
| 4 | Terminal retro | `Mod+Enter` membuka cool-retro-term |
| 5 | Launcher | `Mod+Space` membuka launcher Noctalia |
| 6 | Identitas | `os-release` menunjukkan CyDev OS |
| 7 | `cy-audit` | Laporan dibuat di `~/Reports/` |
| 8 | `cydev-menu` | Menu dan aksi berjalan |
| 9 | Aplikasi keamanan | nmap dan Wireshark berjalan |
| 10 | Layanan jaringan | nginx dan PostgreSQL dapat dijalankan |
| 11 | Konektivitas | `ping 1.1.1.1` berhasil |
| 12 | USB/UEFI/BIOS | Sistem boot pada perangkat fisik |

### 4.2 Hasil Pengujian Sistem

Uji repack ISO dengan `xorriso -boot_image any replay` berhasil
mempertahankan katalog boot El Torito untuk **BIOS** dan **UEFI**
(`/boot/x86_64/loader/eltorito.img`). Volume ID ISO diubah menjadi
`CYDEV_OS` dan `CDLABEL` pada GRUB disesuaikan.

Hasil boot penuh di QEMU dan perangkat fisik diisi setelah pengujian:

| Pengujian | Hasil | Catatan |
| --- | --- | --- |
| Repack boot catalog | Lulus | BIOS + UEFI terdeteksi |
| Boot QEMU | `<isi>` | `<isi>` |
| Autologin niri | `<isi>` | `<isi>` |
| USB boot | `<isi>` | `<isi>` |
| UEFI boot | `<isi>` | `<isi>` |

### 4.3 Hasil Pengujian Aplikasi dan Custom Script

| Item | Hasil | Bukti |
| --- | --- | --- |
| nmap | `<isi>` | `<screenshot>` |
| Wireshark | `<isi>` | `<screenshot>` |
| nginx | `<isi>` | `<screenshot>` |
| PostgreSQL | `<isi>` | `<screenshot>` |
| cy-audit | `<isi>` | `<screenshot>` |
| cydev-menu | `<isi>` | `<screenshot>` |
| cy-welcome | `<isi>` | `<screenshot>` |

### 4.4 Dokumentasi Hasil

Tambahkan screenshot pada folder `docs/images/` dan rujuk di sini:

- `docs/images/boot-grub.png`
- `docs/images/desktop-niri.png`
- `docs/images/terminal-retro.png`
- `docs/images/cy-audit.png`
- `docs/images/cydev-menu.png`

### 4.5 Kendala dan Evaluasi

| Kendala | Dampak | Solusi |
| --- | --- | --- |
| Host build tanpa KVM | Emulasi QEMU lambat | Uji di perangkat fisik atau host ber-KVM |
| Fedora 44 memakai EROFS | `unsquashfs` gagal | Gunakan `fsck.erofs`/`mkfs.erofs` |
| Batas aset GitHub 2 GiB | ISO tidak bisa diunggah langsung | Mirror eksternal + `SHA256SUMS` |
| livesys menulis ulang hostname/SDDM | Identitas hilang saat boot | Hook `livesys-session-extra` |
| Autologin memilih sesi GNOME | Sesi niri tidak aktif | AccountsService `XSession=niri` |

Evaluasi: pipeline remaster sudah dapat mempertahankan konfigurasi boot dan
menghasilkan ISO utuh. Pengujian boot penuh perlu dilakukan pada perangkat
target untuk memastikan seluruh aplikasi berjalan sesuai harapan.

---

## BAB V — Penutup

### 5.1 Kesimpulan

CyDev OS berhasil dirancang sebagai remaster Fedora 44 yang berfokus pada
keamanan siber dan pengembangan jaringan. Sistem memiliki identitas visual
yang konsisten, desktop Wayland ringan, terminal retro, paket aplikasi yang
relevan, serta perintah kustom untuk audit jaringan dan akses perkakas.
Proses remastering menggunakan tool resmi Fedora (Lorax) dan penanganan EROFS,
sehingga dapat direproduksi dan didokumentasikan.

### 5.2 Saran Pengembangan

1. Menambahkan skenario praktikum terpandu di dalam sistem.
2. Menyediakan penyimpanan persisten opsional untuk menyimpan hasil latihan.
3. Menambahkan lebih banyak otomasi pengujian pada sesi live.
4. Menyediakan mirror ISO tambahan untuk keandalan distribusi.
5. Mempertimbangkan profil peran (security analyst, network engineer,
   developer).

---

## Lampiran

### Identitas Kelompok dan Pembagian Peran

| No | Nama Anggota | NIM | Peran dan Tanggung Jawab |
| --- | --- | --- | --- |
| 1 | `<nama>` | `<nim>` | Konsep, koordinasi, dokumentasi |
| 2 | `<nama>` | `<nim>` | Remastering dan build ISO |
| 3 | `<nama>` | `<nim>` | Branding dan kustomisasi desktop |
| 4 | `<nama>` | `<nim>` | Aplikasi, script, dan pengujian |

### Informasi Hasil

| Informasi | Keterangan |
| --- | --- |
| Nama kelompok | `<isi>` |
| Nama sistem operasi | CyDev OS |
| Distribusi Linux | Fedora 44 |
| Target platform | x86_64 (VM dan USB) |
| Link video presentasi | `<link YouTube>` |
| Link file ISO/image | `<link mirror>` |
| Link dokumentasi | `<link repositori GitHub>` |
