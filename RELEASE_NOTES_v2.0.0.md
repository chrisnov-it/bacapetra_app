# BacaPetra v2.0.0 (Edisi 2027)

Pembaruan besar untuk menyelaraskan aplikasi mobile **BacaPetra — Menjadi Baik dengan Membaca** (Yayasan Klub Buku Petra) dengan wajah baru dan arsitektur Headless WordPress `www.bacapetra.co`.

## Yang Baru di v2.0.0

- **Wajah Baru Material 3 (Palet 60–30–10)**:
  - Kanvas Kertas Hangat (`#FBFAF7` / `#111514`), **Hijau Petra (`#3C746B`)**, dan aksen interaktif **Terakota (`#C4542D` / `#EA885D`)** lengkap untuk Light Mode & Dark Mode.
  - **Pita Tenun** di bawah AppBar dan **Palet Tenun** per rubrik (Puisi/Saffron, Cerpen/Terakota, Terjemahan/Indigo, Bincang Buku/Hijau Petra, Ulasan/Plum, Sekitar Kita & Jangka/Zaitun).
- **Tipografi Sastra**:
  - **Newsreader** (serif editorial dengan ukuran lega & jarak baris 1.85), **Plus Jakarta Sans** untuk antarmuka, dan **JetBrains Mono** untuk metadata & nomor urut.
  - Kontrol **Ukuran Huruf Bacaan (70%–150%)** lewat panel bawah yang lebih nyaman.
- **Beranda & Kartu Editorial Baru**:
  - **Hero Tajuk Utama** bernuansa Hijau Petra + badge Terakota.
  - **Kartu Puisi** khusus yang menampilkan 3–4 larik pertama berbaris utuh dengan garis samping Saffron.
  - Cuplikan bersih tanpa bocoran teks `"Oleh: ... | bio"`.
- **Penulis, Penerjemah, & Profil Penulis**:
  - Pemisahan cerdas **Penulis Asli & Penerjemah** (`Penulis, terj. Penerjemah`) serta penyaringan tag non-penulis.
  - Halaman **Profil Penulis** menampilkan foto potret bulat, jumlah karya, dan biografi HTML.
- **Galeri Foto & Bacaan Puisi**:
  - Tata bait dan jeda baris puisi dijaga utuh; galeri foto klasik tampil dalam grid 2–3 kolom dengan fitur *tap-to-zoom*.
- **Komentar Native In-App**:
  - Kirim komentar dan **Balas** (*nested replies*) langsung dari aplikasi dengan penyimpanan otomatis nama & surel serta notifikasi moderasi redaksi.

---

## Panduan Instalasi

### Android (`.apk`)
1. Unduh file **`BacaPetra-v2.0.0.apk`** (atau versi beta terkait) di bagian *Assets* di bawah.
2. Buka file `.apk` di perangkat Android dan izinkan instalasi dari sumber tidak dikenal jika diminta.

### iOS *Unsigned* (`.ipa` — untuk Redaksi & Beta Testers)
File **`BacaPetra-v2.0.0-ios-unsigned.ipa`** dikompilasi tanpa tanda tangan Apple Developer (*unsigned*) agar bisa diuji coba oleh redaksi dan beta testers iOS:
1. Unduh file **`BacaPetra-v2.0.0-ios-unsigned.ipa`** dari bagian *Assets*.
2. Pasang ke iPhone/iPad menggunakan salah satu alat sideload:
   - **AltStore** / **SideStore** (buka `.ipa` langsung dari aplikasi AltStore/SideStore), atau
   - **Sideloadly** (hubungkan iPhone ke PC/Mac, seret file `.ipa`, masukkan Apple ID Anda, lalu klik *Start*), atau
   - **TrollStore** (untuk perangkat yang mendukung).
3. Di iPhone, buka **Settings → General → VPN & Device Management** lalu pilih **Trust** pada profil Apple ID Anda sebelum membuka BacaPetra.
