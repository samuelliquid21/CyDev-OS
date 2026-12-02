# Naskah Video Presentasi (maks. 10 menit)

Video diunggah ke YouTube dan disertai narasi. Demonstrasi dilakukan lewat
rekaman layar, bukan presentasi offline.

> Lihat panduan lengkap poin penting, urutan perintah demo, dan checklist
> screenshot di [panduan-presentasi.md](panduan-presentasi.md).

## Persiapan rekaman

- Boot CyDev OS di VM (VirtualBox dengan **3D Acceleration = ON** atau QEMU).
- Siapkan terminal retro (`Mod+Enter` / `Mod+T`).
- Siapkan aplikasi yang akan didemokan: VS Code, nmap, Wireshark, Proton VPN, QOwnNotes, btop, Noctalia.
- Siapkan file ISO, halaman GitHub Release, dan halaman mirror SourceForge untuk ditampilkan.

## Struktur dan alokasi waktu

| Waktu | Bagian | Isi |
| --- | --- | --- |
| 0:00–0:45 | Pembuka | Nama kelompok, judul, nama OS |
| 0:45–2:00 | Konsep & tujuan | Latar belakang, target pengguna, target platform |
| 2:00–3:00 | Dasar OS | Fedora 44, x86_64, niri + Noctalia |
| 3:00–4:30 | Identitas | Wallpaper, logo, os-release, GRUB, terminal retro |
| 4:30–6:00 | Aplikasi | VS Code, nmap, Wireshark, YARA/sslscan/lynis, Proton VPN, QOwnNotes, KeePassXC, btop |
| 6:00–7:30 | Custom script | `cy-welcome`, `cy-about`, `cy-audit`, `cydev-menu`, `cy-fx`, `cy-install` |
| 7:30–8:30 | Remastering | Lorax/EROFS, xorriso, alur build |
| 8:30–9:30 | Pengujian | Boot, autologin, Live + opsi install partisi Anaconda, hasil uji, kendala |
| 9:30–10:00 | Penutup | Link GitHub, mirror SourceForge ISO, terima kasih |

## Poin narasi

### Pembuka

"Kami memperkenalkan CyDev OS, sistem operasi berbasis Fedora 44 yang fokus
pada cyber security dan network development."

### Konsep

"CyDev OS ditujukan untuk mahasiswa dan pemula yang belajar keamanan jaringan.
Target platformnya x86_64, dapat dijalankan di VM maupun USB."

### Identitas

"Identitas CyDev OS menggunakan tema gelap dengan aksen hijau neon dan cyan.
Terminal default menggunakan cool-retro-term bergaya CRT."

### Aplikasi

"Kami menambahkan nmap, Wireshark, tcpdump, hydra, john, serta tools analisis
ringan seperti YARA, p0f, sslscan, Impacket, lynis, dan sleuthkit untuk
keamanan; Proton VPN, Tor, proxychains, OpenVPN, dan WireGuard untuk privasi;
QOwnNotes dan KeePassXC untuk catatan dan manajemen kredensial; nginx,
PostgreSQL, dnsmasq untuk layanan jaringan; VS Code, Neovim, Node.js, Python,
dan Podman untuk development; serta btop dan iftop untuk monitoring."

### Custom script

"`cy-audit` membuat laporan audit jaringan. `cydev-menu` menyediakan menu TUI
untuk scanning, capture, DNS, dan monitoring. `cy-welcome` dan `cy-about`
menampilkan banner serta profil sistem, `cy-fx` menjalankan efek terminal, dan
`cy-install` meluncurkan installer Anaconda bila ingin meng-install langsung ke
partisi disk."

### Remastering

"Remastering menggunakan Lorax, tool resmi Fedora. Karena Fedora 44 memakai
EROFS untuk live filesystem, kami mengekstrak dengan fsck.erofs, membangun
ulang dengan mkfs.erofs, lalu repack ISO dengan xorriso tanpa merusak boot
BIOS/UEFI."

### Pengujian

"Sistem berhasil boot, autologin ke sesi niri, aplikasi berjalan, dan script
menghasilkan output sesuai tujuan. Kendala utama adalah pengujian di lingkungan
tanpa KVM sehingga emulasi berjalan lambat."

### Penutup

"Source code tersedia di GitHub, ISO tersedia melalui mirror, dan dokumentasi
lengkap ada di folder docs. Terima kasih."

## Checklist rekaman

- [ ] Resolusi minimal 1080p.
- [ ] Suara narasi jelas.
- [ ] Tidak menampilkan data sensitif (password, token, IP publik pribadi).
- [ ] Durasi maksimal 10 menit.
- [ ] Link YouTube dicantumkan di laporan.
