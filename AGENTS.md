# AGENTS.md — BacaPetra Android/Flutter App (`bacapetra_app`)

Panduan kerja untuk agen AI saat mengembangkan dan memodernisasi aplikasi Flutter **`bacapetra_app`** (**BacaPetra — Menjadi Baik dengan Membaca**, dikelola Yayasan Klub Buku Petra) agar selaras penuh dengan ekosistem **Headless WordPress + Next.js `www.bacapetra.co` (Edisi 2027)**.

---

## 1. Konteks Ekosistem & Arsitektur Backend

Aplikasi ini terhubung ke backend **WordPress Bacapetra** (703+ karya sejak 2018, 22 kategori/rubrik, 454 tag penulis, 2.352+ komentar) yang juga melayani website Next.js `https://www.bacapetra.co`.

### Endpoint & Transisi Headless WP
- **Saat ini (v1.2.0)**: `https://www.bacapetra.co/wp-json/wp/v2` (sudah diamankan lewat reverse proxy `/wp-json/` di Nginx saat cutover agar app lama v1.2.0 tetap jalan).
- **Target v2.0 (setelah cutover Headless WP)**:
  - **WP REST API (read & media)**: `https://redaksi.bacapetra.co/wp-json/wp/v2` (pusatkan di `AppConstants.baseUrl`, jangan duplikasi `_baseUrl` di `ApiService`!).
  - **URL Publik (Share, WebView, Deep Link)**: **WAJIB** selalu mengarah ke `https://www.bacapetra.co/<slug>` — **JANGAN PERNAH** membagikan atau membuka URL `redaksi.bacapetra.co` ke pengguna (bila `json['link']` dari WP berisi `redaksi.bacapetra.co`, ganti host-nya ke `www.bacapetra.co`).
  - **Kirim Komentar Native**: `POST https://www.bacapetra.co/api/comments` (atau `POST https://redaksi.bacapetra.co/wp-json/wp/v2/comments` setelah `mu-plugins/bacapetra-rest-comments.php` aktif — semua komentar publik otomatis masuk antrean moderasi `status = 0 / hold`).

### Model Data Penulis, Penerjemah, & Konten Sastra
1. **Penulis disimpan di WordPress `post_tag` (Alternatif 1 — aktif 2026)**:
   - Jangan ubah alur redaksi atau mengandalkan SCF/ACF.
   - 4 tag berikut adalah **tag program/topik, BUKAN penulis**: `flores-writers-festival`, `klub-buku-petra`, `bacapetra`, `pustaka-bergerak`.
   - 447+ tag penulis memiliki **foto potret (`150x150`) + biografi HTML** di dalam field `tag.description` — ekstrak `<img>` pertama sebagai avatar profil penulis dan bersihkan sisa HTML sebagai biografi di `AuthorScreen`.
   - Internal link penulis di HTML artikel dapat berbentuk `/tag/<slug>` maupun `/penulis/<slug>` — `DetailArtikelScreen._handleLinkTap` harus menangani **keduanya**.
2. **Pemisahan Penulis Asli & Penerjemah**:
   - Pada rubrik **Terjemahan** (`cerpen-terjemahan`, `puisi-terjemahan`, `esai-terjemahan`, `fragmen-terjemahan`), pisahkan **Penulis Asli** dan **Penerjemah** agar tampil akurat sebagai **`Penulis, terj. Penerjemah`** (jangan tertukar).
3. **Pembersihan Cuplikan (`excerpt`) & Larik Puisi**:
   - Banyak artikel diawali baris `"Oleh: Nama Penulis | Biografi..."` di awal konten sehingga ikut terbawa ke `excerpt`. Bersihkan pola `Oleh: ... |` sebelum menampilkan ringkasan di kartu artikel.
   - Khusus rubrik **Puisi** (`puisi`, `puisi-terjemahan`): pertahankan *line breaks* (`<br>`), spasi bait, dan indentasi baris secara presisi (jangan biarkan CSS/HTML renderer menggabungkan larik puisi menjadi paragraf datar).

---

## 2. Identitas Visual & Sistem Desain (Selaras Web Bacapetra 2027)

Ganti tema lama Material 2 (`Colors.blue` + `Colors.amber`) dengan sistem warna editorial **60–30–10** yang identik dengan website baru:

### Palet Inti (60–30–10)
| Peran | Light Mode | Dark Mode | Penggunaan |
| --- | --- | --- | --- |
| **60% Kanvas Kertas** (`bg`) | `#FBFAF7` | `#111514` | Scaffold background |
| **Kartu** (`bgCard`) | `#FFFFFF` | `#151A19` | Article card, drawer, sheet |
| **Elevated** (`bgElevated`) | `#F3F5F4` | `#191F1E` | Search bar, comment box, placeholder |
| **Teks Utama** (`ink`) | `#181C1B` | `#F1F4F3` | Judul, isi bacaan |
| **Teks Sekunder** (`inkSecondary`) | `#323635` | `#D1D8D6` | Cuplikan, kutipan |
| **Teks Redup** (`inkMuted`) | `#58605E` | `#98A4A1` | Tanggal, waktu baca, metadata |
| **Border** (`border`) | `#E2E6E4` | `#27312F` | Garis pemisah & bingkai kartu |
| **30% Hijau Petra** (`accent`) | `#3C746B` | `#1E3D38` (AppBar/Hero) / `#62B0A3` (teks/ikon) | AppBar, Hero Beranda, identitas utama, tombol primer |
| **10% Terakota** (`terra`) | `#C4542D` | `#EA885D` | **Highlight interaktif**: CTA `Kirim Tulisan`, tab/menu aktif, highlight tautan artikel, hover/fokus |
| **Terakota Lembut** (`terraSoft`) | `#FDF4EE` | `#2A1D17` | Latar item menu aktif & badge lembut |

### Palet Tenun per Rubrik (Badge Kategori)
- **Puisi**: Saffron `#925808` (latar `#FEF8EB` / dark `#F4B860`)
- **Cerpen**: Terakota `#B5452A` (latar `#FDF4EE` / dark `#EA885D`)
- **Terjemahan**: Indigo `#2C4E86` (latar `#EEF3FB` / dark `#8BB3F4`)
- **Bincang Buku**: Hijau Petra `#3C746B` (latar `#EAF2F0` / dark `#62B0A3`)
- **Ulasan**: Plum `#78355F` (latar `#F8EEF4` / dark `#D993BE`)
- **Sekitar Kita & Jangka**: Zaitun `#486327` (latar `#F1F5EA` / dark `#A3C776`)

### Tipografi Sastra
- **Judul & Isi Bacaan (Serif Editorial)**: `Newsreader` (atau `Lora` / `Merriweather` via `google_fonts` atau bundled asset) — nyaman untuk membaca cerpen/esai panjang & bait puisi.
- **UI & Navigasi (Sans Bersih)**: `Plus Jakarta Sans`.
- **Metadata Kecil (Tanggal, Durasi Baca, Counter)**: `JetBrains Mono` (batasi hanya untuk label kecil).
- Tetap pertahankan fitur **Font Scaling (`FontSizeProvider`, 70%–150%)** yang sudah ada.

---

## 3. Struktur & Konvensi Kode Flutter

```text
lib/
├── main.dart                # Entry point, MultiProvider, Material 3 Theme (Hijau Petra + Terakota)
├── theme/                   # (Target v2.0) app_theme.dart, app_colors.dart, rubrik_colors.dart
├── models/                  # Post, Category, Author, Comment
├── providers/               # ThemeProvider, BookmarkProvider, FontSizeProvider
├── services/                # ApiService, DatabaseHelper (SQLite offline reading)
├── screens/                 # Beranda, Rubrik, Populer, KirimTulisan, DetailArtikel, Author, Cari, Bookmark, Offline, Webview
├── widgets/                 # PostCard, HeroCard, PoetryCard, CommentsSection, LoadingWidget, ErrorWidget
└── utils/                   # AppConstants, html_utils.dart, helpers.dart
```

### Aturan Pengembangan
1. **Jangan merusak fitur eksisting yang sudah dicintai pembaca**: Bookmark, Offline Reading (SQLite), Reading Progress Bar, Font Scaling (70%–150%), Pull-to-Refresh, Share, dan Dark/Light/System Mode.
2. **Aksesibilitas (WCAG AA)**: Pastikan kontras warna teks ≥ 4.5:1 di Light & Dark Mode (jangan taruh teks `#C4542D` di atas latar `#3C746B`; gunakan teks putih + indikator `#F39E78` atau pill solid `#C4542D` berteks putih). Minimum touch target `48x48dp`.
3. **Performa & Hemat Kuota**: Gunakan `CachedNetworkImage` dengan `memCacheWidth` yang sesuai, hindari fetch N+1 yang boros pada daftar artikel (manfaatkan data `_embed` dari WP REST API).
4. **Satu Sumber Konfigurasi**: Semua URL API & feature flags harus lewat `lib/utils/constants.dart` (`AppConstants`).

---

## 4. Target Verifikasi Sebelum Rilis

- [ ] `flutter analyze` lulus dengan **0 error** dan **0 warning** baru.
- [ ] `flutter test` lulus 100%.
- [ ] Uji manual di emulator/perangkat Android pada **Light Mode & Dark Mode**:
  - Beranda (Hero Tajuk Utama + kartu terbaru + strip rubrik),
  - Detail Artikel Cerpen/Esai & Detail **Puisi** (bait tidak pecah/menyatu),
  - Halaman **Profil Penulis** (foto potret + bio HTML + daftar karya),
  - Kirim **Komentar Native** (masuk antrean moderasi WP dengan pesan konfirmasi jelas),
  - Mode **Offline** & **Bookmark**.
- [ ] `flutter build apk --release` berhasil tanpa error.
