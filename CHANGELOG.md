# Changelog

Semua perubahan penting pada aplikasi **BacaPetra** dicatat dalam dokumen ini.

Format mengikuti [Keep a Changelog](https://keepachangelog.com/id/1.0.0/) dan [Semantic Versioning](https://semver.org/).

## [2.0.0-beta.1] - 2026-12-15

### Ditambahkan
- **Sistem Desain Material 3 (Palet 60–30–10)** untuk Light Mode & Dark Mode:
  - Kanvas Kertas Hangat (`#FBFAF7` / `#111514`), **Hijau Petra (`#3C746B` / `#1E3D38`)**, dan aksen interaktif **Terakota (`#C4542D` / `#EA885D`)**.
  - **Pita Tenun** di bawah AppBar dan **Palet Tenun** per rubrik (Puisi/Saffron, Cerpen/Terakota, Terjemahan/Indigo, Bincang Buku/Hijau Petra, Ulasan/Plum, Sekitar Kita & Jangka/Zaitun).
- **Tipografi Sastra Editorial** via `google_fonts`: **Newsreader** untuk judul & isi bacaan (`21px`, `lineHeight 1.85`), **Plus Jakarta Sans** untuk antarmuka, dan **JetBrains Mono** untuk metadata & nomor urut.
- **Hero Tajuk Utama** bernuansa Hijau Petra + badge Terakota di bagian atas Beranda.
- **Kartu Puisi Khusus**: menampilkan 3–4 larik pertama puisi berbaris utuh dengan garis samping Saffron.
- **Profil Penulis Lengkap**: ekstraksi foto potret bulat + biografi HTML dari `tag.description`, diikuti daftar `Karya <Nama>`.
- **Pemisahan Penulis Asli & Penerjemah**: karya terjemahan tampil akurat sebagai `Penulis, terj. Penerjemah`, serta penyaringan 4 tag non-penulis (`flores-writers-festival`, `klub-buku-petra`, `bacapetra`, `pustaka-bergerak`).
- **Galeri Foto Grid 2–3 Kolom** dengan *tap-to-zoom* layar penuh di halaman baca artikel.
- **Komentar Native In-App**: formulir komentar lengkap dengan tombol **Balas** (*nested replies*), penyimpanan otomatis nama & surel, serta notifikasi moderasi redaksi.
- **Panel Ukuran Huruf Bacaan** (bottom sheet 70%–150%) dan dukungan tautan internal `/penulis/<slug>` selain `/tag/<slug>`.
- **GitHub Actions CI/CD Multi-Platform**: otomatis mem-build **Android Release APK** dan **iOS Unsigned `.ipa`** ke GitHub Releases.

### Diubah
- Konfigurasi endpoint WP REST API dipusatkan di `AppConstants` (siap switch ke `redaksi.bacapetra.co`) dengan normalisasi otomatis seluruh URL publik ke `https://www.bacapetra.co`.
- Cuplikan artikel (`cleanExcerpt`) dibersihkan dari pola lama `"Oleh: ... | bio"`.
- Halaman **Populer** kini menampilkan nomor urut monospaced (`01`, `02`, ...) dan badge jumlah komentar Terakota.
- Toolchain Android diperbarui ke Gradle `8.14`, AGP `8.11.1`, Kotlin `2.2.20`, dan NDK `28.2.13676358`.

### Diperbaiki
- Memperbaiki AppBar ganda pada tab **Kirim Tulisan**.
- Memperbaiki penyusunan balasan berjenjang (*nested replies*) di `ApiService.fetchComments`.
- Memperbaiki hilangnya metadata penulis/kategori pada daftar **Populer** saat memperbarui jumlah komentar.
- Memperbaiki warna teks inline HTML keras (`#000`, `#999`, dll.) agar tetap kontras di Dark Mode.

---

## [1.2.0] - 2025

### Ditambahkan
- Dukungan bacaan offline berbasis SQLite (`OfflineScreen`).
- Indikator progres membaca (*Reading Progress Bar*) dan pengaturan ukuran font (`70%–150%`).
- Halaman tulisan populer berdasarkan jumlah komentar dan caching gambar (`cached_network_image`).

---

## [1.1.0] - 2025

### Ditambahkan
- Fitur Bookmark, pencarian artikel dari AppBar, dan halaman profil penulis dasar.
- Dukungan Dark Mode / Light Mode.

---

## [1.0.0] - 2025

### Ditambahkan
- Rilis perdana aplikasi Android BacaPetra: Beranda, Rubrik, Detail Artikel, dan Kirim Tulisan.
