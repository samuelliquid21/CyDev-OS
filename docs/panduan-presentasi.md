# Panduan Presentasi, Demo Video & Rilis — CyDev OS

Panduan ringkas ini merangkum **apa saja yang wajib dijelaskan**, **urutan demo langsung di Oracle VirtualBox**, **screenshot penting yang jangan sampai terlewat**, serta **alur rilis ke SourceForge + GitHub Release** untuk Tugas Besar Praktikum Sistem Operasi.

- **Nama OS**: CyDev OS 1.0 (Genesis) — *Cyber & Network Development OS*
- **Basis**: Fedora 44 (x86_64), live filesystem **EROFS**
- **Desktop**: `niri` (Wayland scrollable-tiling) + `Noctalia` + `SDDM` (tema `echo-sddm`) + `cool-retro-term`
- **Repository**: `https://github.com/samuelliquid21/CyDev-OS`

---

## 1. Alur Kerja Utuh (Build → Live Test → Install Partisi → Rilis)

Agar tidak bingung saat menjelaskan ke dosen/penguji, bedakan 3 tahap ini:

1. **Tahap Build (di VM Fedora 44 / 80 GB)**:
   - Menjalankan `sudo ./build/remaster.sh` **tidak** menyalin isi disk VM 80 GB yang sedang dipakai.
   - Skrip mengambil base ISO resmi `Fedora-Workstation-Live-44-*.iso` dari folder `iso/`, mengekstrak `LiveOS/squashfs.img` (EROFS), memasang 124 paket dari `packages/cydev-packages.txt`, menyalin branding + config + script, lalu membungkus ulang menjadi:
     - `output/CyDev-OS-44-x86_64.iso`
     - `output/SHA256SUMS`
2. **Tahap Uji Coba Live & Install ke Disk (di VirtualBox Target)**:
   - ISO hasil build bekerja **persis seperti Fedora Workstation Live**:
     - Saat boot langsung masuk sesi **Live** (`liveuser`, autologin ke `niri`), aman buat cek tampilan, jaringan, cyber tools, dan custom script tanpa mengubah disk.
     - Kalau mau dipasang permanen dan **partisi disk**, buka launcher (`Mod+R` / `Mod+Space`) → **Install CyDev OS** (atau ketik `cy-install` di terminal) untuk membuka **Anaconda** (`liveinst`), lalu atur partisi, buat user + password, dan reboot ke sistem terinstal.
3. **Tahap Distribusi (SourceForge + GitHub Release)**:
   - Karena ISO live lengkap berukuran > 2 GiB (melewati batas aset tunggal GitHub Release), file `CyDev-OS-44-x86_64.iso` di-upload ke **SourceForge**, sedangkan **GitHub Release** menyimpan tag versi, `RELEASE_NOTES.md`, `SHA256SUMS`, dan link download SourceForge.
   - Pengguna bisa mengunduh lewat browser atau `./install.sh --mirror "<URL_SOURCEFORGE>" --iso`, lalu memverifikasi integritasnya dengan `sha256sum -c SHA256SUMS`.

---

## 2. Bagian Penting yang Wajib Dijelaskan di Video (Maks. 10 Menit)

| Waktu | Segmen | Poin Kunci yang Dijelaskan | Demo / Bukti di Layar |
|-------|--------|----------------------------|------------------------|
| **0:00–0:45** | **Pembuka** | Nama kelompok (Hip-Hip-Hore, INFORMATIKANS-B, UPN "Veteran" Jakarta), nama OS & tagline | Wallpaper CyDev OS / `cy-welcome` |
| **0:45–1:45** | **Konsep & Masalah** | Distro security biasa sering berat & kurang nyaman untuk ngoding; CyDev OS menggabungkan tools cyber/network, analisis ringan, VPN/privasi, dan dev tools modern dalam 1 live ISO | `cy-about` |
| **1:45–2:45** | **Arsitektur Remaster** | Basis Fedora 44 x86_64; Fedora 44 memakai **EROFS** (bukan SquashFS), sehingga dibongkar dengan `fsck.erofs`, dimodifikasi di `chroot`, dibangun ulang dengan `mkfs.erofs -zlzma`, dan di-repack dengan `xorriso` agar BIOS & UEFI tetap bootable | Tunjukkan repo (`build/remaster.sh`, `packages/cydev-packages.txt`) + screenshot hasil build |
| **2:45–4:15** | **Identitas & Kustomisasi UI** | Rebranding `os-release`, GRUB **"Start CyDev OS"**, login **SDDM Echo**, compositor **niri** + **Noctalia** bar, terminal **cool-retro-term** | `cat /etc/os-release`, `fastfetch`, `Mod+R` (launcher), `Mod+O` (overview), `Mod+E` (Thunar) |
| **4:15–6:15** | **Aplikasi Inti & Keamanan** | Tunjukkan kategori tool yang siap pakai tanpa install manual lagi: Dev, Cyber/Analisis ringan, VPN/Privasi, Catatan/Password, Network Services | Lihat urutan perintah demo di Bagian 3 |
| **6:15–7:45** | **Custom Script** | Jelaskan otomasi buatan kelompok: audit jaringan, toolbox TUI, info OS, efek terminal, dan launcher installer | `cy-audit`, `cydev-menu`, `cy-fx`, `cy-install` |
| **7:45–9:15** | **Pengujian VirtualBox & Kendala** | Jelaskan setting VM (**3D Acceleration = ON**, RAM ≥ 4 GB, 2 CPU), hasil uji fungsi, opsi Live vs Install partisi Anaconda, serta kendala nyata (mis. black screen jika 3D mati) & solusinya | Settings VirtualBox + tabel pengujian + layar partisi Anaconda (opsional) |
| **9:15–10:00** | **Distribusi & Penutup** | Repo GitHub, GitHub Release + `SHA256SUMS`, link mirror SourceForge, kesimpulan & terima kasih | Halaman GitHub Release & SourceForge |

---

## 3. Urutan Perintah Demo di VirtualBox (Siap Copas Saat Rekam)

Jalankan secara berurutan di terminal `cool-retro-term` (`Mod+T` atau `Mod+Enter`):

```bash
# 1. Identitas OS & custom banner
cat /etc/os-release
cy-welcome
cy-about | head -n 35
fastfetch

# 2. Custom script utama
cy-audit
cydev-menu          # tunjukkan menu TUI, lalu keluar (quit)

# 3. Development tools
code --version
node -v && npm -v && python3 --version && git --version

# 4. Cyber & analisis ringan (aman dijalankan lokal)
nmap -sV 127.0.0.1
yara --version
sslscan --version
lynis --version
python3 -c "import impacket; print('Impacket OK')"

# 5. VPN, privasi & catatan (tunjukkan GUI singkat dari terminal/launcher)
protonvpn-app &     # atau buka dari Mod+R -> Proton VPN
qownnotes &
keepassxc &

# 6. Poin visual penutup / efek terminal
cy-fx               # pilih cmatrix atau cava sebentar
```

Jika ingin sekalian mendemokan **install & partisi ke disk** (seperti Fedora Live ISO):

```bash
cy-install          # membuka Anaconda -> tunjukkan pemilihan bahasa & menu partisi disk
```

---

## 4. Checklist Screenshot Penting (Jangan Terlewat!)

Banyak peserta lupa mengambil screenshot **tahap build** dan **konfigurasi VM** sebelum masuk ke desktop. Pastikan minimal item berikut terekam/tersimpan:

### A. Di VM Build (Fedora 80 GB, sebelum boot ISO hasil)
- [ ] Isi folder `iso/` (`ls -lh iso/`) yang berisi base ISO Fedora 44.
- [ ] Proses `sudo ./build/remaster.sh` (terlihat log `Installing packages`, `Rebuilding live filesystem image`, `Repacking ISO with xorriso`, `Done`).
- [ ] Hasil output & verifikasi checksum (`ls -lh output/` dan `sha256sum -c output/SHA256SUMS`).

### B. Di Oracle VirtualBox (Sebelum & Saat Boot ISO `CyDev-OS-44-x86_64.iso`)
- [ ] **Settings → System** (RAM ≥ 4096 MB, 2 CPU) & **Settings → Display** (**Video Memory 128 MB**, **Enable 3D Acceleration = ON**).
- [ ] Layar **GRUB** bertuliskan **"Start CyDev OS"**.
- [ ] Layar login **SDDM Echo** (bisa muncul dengan menekan `Mod+M` untuk keluar dari sesi `niri`).
- [ ] Desktop **niri + Noctalia** dengan wallpaper CyDev + `cool-retro-term` + `fastfetch` logo CyDev.
- [ ] Launcher `Mod+R` / `Mod+Space` + file manager `Thunar` (`Mod+E`).
- [ ] Bukti aplikasi berjalan: **VS Code**, **nmap / Wireshark**, **Proton VPN**, **QOwnNotes / KeePassXC**, serta salah satu tool analisis (`yara` / `lynis` / `sslscan` / `impacket`).
- [ ] Bukti custom script: `cy-welcome`, `cy-audit`, `cydev-menu`, `cy-about`, `cy-fx`.
- [ ] *(Opsional jika demo install ke disk)* Layar **Anaconda (`cy-install`)** saat memilih disk / partisi dan sistem setelah reboot.

> Daftar teknis perintah uji lengkap ada di [panduan-screenshot.md](panduan-screenshot.md).

---

## 5. Cheat Sheet Pertanyaan Dosen / Penguji

- **Kenapa tidak pakai Cubic atau Linux Live Kit?**
  Karena keduanya untuk Ubuntu/Debian. Untuk Fedora 44 yang memakai live filesystem **EROFS**, tool resminya adalah **Lorax** serta `fsck.erofs` / `mkfs.erofs` + `xorriso`.
- **Kenapa ISO tidak di-upload langsung ke GitHub Release?**
  GitHub Release membatasi ukuran aset maksimal **2 GiB** per file. Solusi standarnya: ISO penuh ditaruh di **SourceForge** (direct HTTP download, gratis, mendukung file > 2 GiB), sedangkan **GitHub Release** menyimpan `RELEASE_NOTES.md`, `SHA256SUMS`, dan link mirror sehingga keaslian file tetap terverifikasi dengan `sha256sum`.
- **Apakah ISO ini hanya live atau bisa di-install ke hard disk?**
  Bisa keduanya. Boot awal langsung masuk mode **Live** (`liveuser`), dan paket `anaconda-live` tetap disertakan melalui perintah `cy-install` / menu **Install CyDev OS** untuk instalasi dan partisi permanen ke disk.
- **Kenapa VirtualBox wajib menyalakan 3D Acceleration?**
  `niri` adalah compositor Wayland berbasis OpenGL/DRM. Tanpa 3D Acceleration di VirtualBox, sesi grafis bisa gagal render (black screen).

---

## 6. Checklist Cepat Publish Rilis (Setelah Build ISO Selesai)

1. Upload `output/CyDev-OS-44-x86_64.iso` ke proyek **SourceForge** Anda, lalu salin **direct download URL**-nya.
2. Masukkan URL SourceForge & nilai SHA256 ke [installation.md](installation.md) (dan `CYDEV_ISO_URL` default di `install.sh` bila perlu).
3. Jalankan skrip rilis untuk membuat GitHub Release dengan `RELEASE_NOTES.md` dan `SHA256SUMS`:
   ```bash
   ./scripts/release.sh --tag v1.0.0 --iso output/CyDev-OS-44-x86_64.iso
   ```
4. Edit catatan rilis di GitHub Release untuk menambahkan tautan SourceForge dari langkah 1, lalu cantumkan link GitHub + SourceForge + YouTube di [laporan.md](laporan.md).
