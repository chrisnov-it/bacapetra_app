# BacaPetra

[![GitHub Repo](https://img.shields.io/badge/GitHub-chrisnov--it/bacapetra__app-3C746B?style=flat&logo=github)](https://github.com/chrisnov-it/bacapetra_app)
[![License: MIT](https://img.shields.io/badge/License-MIT-C4542D.svg)](https://opensource.org/licenses/MIT)
[![Flutter](https://img.shields.io/badge/Flutter-3.32+-02569B?style=flat&logo=flutter)](https://flutter.dev)

Aplikasi mobile resmi **BacaPetra — Menjadi Baik dengan Membaca**, ruang sastra dan literasi digital yang dikelola oleh **Yayasan Klub Buku Petra** (Ruteng, Flores, NTT) sejak 2018.

---

## Fitur Utama (v2.0)

- **Desain Editorial Material 3 (Palet 60–30–10)**: Kanvas Kertas Hangat (`#FBFAF7` / `#111514`), **Hijau Petra (`#3C746B`)**, dan aksen **Terakota (`#C4542D`)**, lengkap dengan **Pita Tenun** dan **Palet Tenun** per rubrik.
- **Tipografi Sastra Nyaman Dibaca**: Menggunakan **Newsreader** (judul & isi bacaan), **Plus Jakarta Sans** (UI/navigasi), dan **JetBrains Mono** (metadata), dilengkapi kontrol **Ukuran Huruf (70%–150%)**.
- **Beranda Editorial & Kartu Puisi**: Menampilkan **Hero Tajuk Utama**, rail **Ramai Dibincangkan**, cuplikan bersih tanpa bocoran bio penulis, dan **Kartu Puisi** yang menjaga 3–4 larik pertama tetap berbaris utuh.
- **Pemisahan Penulis & Penerjemah + Profil Penulis**: Menampilkan kredit akurat (`Penulis, terj. Penerjemah`) serta halaman **Profil Penulis** dengan foto potret, biografi, dan daftar karya.
- **Bacaan Puisi & Galeri Foto**: Tata bait dan jeda baris puisi terjaga presisi, serta galeri foto klasik tampil dalam grid 2–3 kolom dengan fitur zoom layar penuh.
- **Komentar Native In-App**: Kirim komentar dan **Balas** (*nested replies*) langsung dari aplikasi ke antrean moderasi redaksi.
- **Bookmark, Bacaan Offline (SQLite), & Reading Progress**: Simpan tulisan favorit dan baca tanpa koneksi internet, lengkap dengan Light Mode & Dark Mode.

---

## Unduh & Cara Instalasi

Buka halaman **[GitHub Releases](https://github.com/chrisnov-it/bacapetra_app/releases)** untuk mengunduh rilis terbaru (termasuk rilis beta untuk redaksi & beta testers).

### 1. Android (`.apk`)
1. Unduh file **`BacaPetra-v*.apk`** dari halaman [Releases](https://github.com/chrisnov-it/bacapetra_app/releases).
2. Buka file `.apk` di perangkat Android Anda.
3. Jika diminta, aktifkan izin **Instal aplikasi dari sumber tidak dikenal (*Install unknown apps*)** untuk browser/file manager Anda, lalu tekan **Instal**.

### 2. iPhone / iOS (`.ipa` *Unsigned* — untuk Redaksi & Beta Testers)
Karena aplikasi belum dipublikasikan di Apple App Store, rilis iOS disediakan dalam bentuk file **`BacaPetra-v*-ios-unsigned.ipa`** (*unsigned*) yang dapat dipasang secara *sideload* menggunakan Apple ID pribadi Anda:

#### Opsi A — Menggunakan Sideloadly (Windows / macOS — Paling Mudah)
1. Unduh dan pasang **[Sideloadly](https://sideloadly.io/)** di komputer Windows atau Mac Anda *(pengguna Windows juga perlu iTunes & iCloud versi non-Microsoft Store sesuai petunjuk di situs Sideloadly)*.
2. Unduh file **`BacaPetra-v*-ios-unsigned.ipa`** dari halaman [Releases](https://github.com/chrisnov-it/bacapetra_app/releases).
3. Hubungkan iPhone ke komputer menggunakan kabel USB, lalu pilih **Trust This Computer** di layar iPhone.
4. Buka **Sideloadly**, seret file `.ipa` ke kotak IPA, masukkan **Apple ID** Anda, lalu klik **Start**.
5. Setelah selesai, buka di iPhone: **Settings → General → VPN & Device Management** → pilih Apple ID Anda → ketuk **Trust**.
6. Jika diminta di iOS 16+, aktifkan **Developer Mode** di **Settings → Privacy & Security → Developer Mode** lalu restart iPhone.
7. Buka aplikasi **BacaPetra** di layar utama iPhone Anda.

#### Opsi B — Menggunakan AltStore / SideStore
1. Jika iPhone Anda sudah terpasang **[AltStore](https://altstore.io/)** atau **[SideStore](https://sidestore.io/)**, unduh file **`BacaPetra-v*-ios-unsigned.ipa`** langsung lewat Safari di iPhone.
2. Buka aplikasi AltStore / SideStore → tab **My Apps** → ketuk tombol **`+`** di kiri atas → pilih file `.ipa` BacaPetra.
3. Tunggu proses *signing* & instalasi selesai, lalu buka aplikasi **BacaPetra**.

> **Catatan iOS *Unsigned*:** Aplikasi yang di-sideload memakai Apple ID gratis perlu di-*refresh* setiap 7 hari sekali (AltStore/SideStore dapat melakukan ini secara otomatis lewat Wi-Fi).

---

## Arsitektur Proyek

```text
lib/
├── main.dart                # Entry point, MultiProvider, Material 3 Shell & Drawer
├── theme/                   # Sistem desain v2.0 (app_colors, rubrik_colors, app_theme)
├── models/                  # Post, Category, Author, Comment
├── providers/               # ThemeProvider, BookmarkProvider, FontSizeProvider
├── services/                # ApiService (WP REST API), DatabaseHelper (SQLite)
├── screens/                 # Beranda, Rubrik, Populer, KirimTulisan, DetailArtikel, Author, Cari, Bookmark, Offline, Webview
├── widgets/                 # PostCard, HeroCard, CommentsSection, LoadingWidget, ErrorWidget
└── utils/                   # AppConstants, html_utils, helpers
```

---

## Pengembangan Lokal

### Prasyarat
- Flutter SDK (`stable`, Dart SDK `^3.8.1`)
- Android Studio / Xcode (untuk build iOS di macOS)

### Menjalankan Aplikasi
```bash
git clone https://github.com/chrisnov-it/bacapetra_app.git
cd bacapetra_app
flutter pub get
flutter run
```

### Pengujian & Build
```bash
flutter analyze
flutter test
flutter build apk --release
```

---

## Riwayat Perubahan & Lisensi

- Lihat [CHANGELOG.md](CHANGELOG.md) untuk daftar lengkap perubahan tiap versi.
- Dirilis di bawah lisensi **MIT** — lihat [LICENSE](LICENSE).

---

**Menjadi Baik dengan Membaca — Yayasan Klub Buku Petra**
