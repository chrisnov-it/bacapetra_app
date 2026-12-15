# UI_UX_ROADMAP_v2.md — Modernisasi BacaPetra Android v2.0 (Edisi 2027)

Dokumen perencanaan teknis & UI/UX untuk menyelaraskan aplikasi Android/Flutter **`bacapetra_app`** (saat ini `v1.2.0+2`) dengan wajah baru dan arsitektur Headless WordPress **`www.bacapetra.co` (2027)**.

---

## Ringkasan Gap v1.2.0 → v2.0

| Aspek | Kondisi Saat Ini (`v1.2.0`) | Target Modernisasi (`v2.0`) |
| --- | --- | --- |
| **Tema & Warna** | Material 2 default `Colors.blue` + `Colors.amber` | Material 3 dengan palet **60–30–10**: Kertas Hangat (`#FBFAF7`/`#111514`), **Hijau Petra (`#3C746B`)**, **Terakota (`#C4542D`/`#EA885D`)**, + **Palet Tenun** per rubrik |
| **Tipografi** | Font sistem default Roboto | Serif sastra (`Newsreader`) untuk judul & bacaan, `Plus Jakarta Sans` untuk UI, `JetBrains Mono` untuk metadata |
| **API Endpoint** | Hardcode ganda di `constants.dart` & `api_service.dart` ke `www.bacapetra.co` | Terpusat di `AppConstants` mengarah ke `https://redaksi.bacapetra.co/wp-json/wp/v2` (dengan rewrite link publik → `https://www.bacapetra.co`) |
| **Kredit Penulis & Penerjemah** | Hanya menampilkan tag/author tunggal, sering tertukar pada karya terjemahan | Pemisahan cerdas **`Penulis, terj. Penerjemah`** + filter 4 tag non-penulis (`flores-writers-festival`, `klub-buku-petra`, `bacapetra`, `pustaka-bergerak`) |
| **Profil Penulis (`AuthorScreen`)** | Hanya nama & jumlah artikel di kotak biru polos | Kartu profil lengkap: **foto potret + biografi** (diekstrak dari `tag.description`) + daftar karya `Karya <Nama>` |
| **Kartu & Halaman Puisi** | Excerpt datar, kadang membawa teks `"Oleh: ... | bio"` | Cuplikan dibersihkan dari `Oleh: ... |`; kartu Puisi tampilkan 3–4 larik pertama berbaris utuh; halaman baca Puisi menjaga `<br>` & jarak bait |
| **Komentar Pembaca** | Form dinonaktifkan (`enableCommentPosting = false`), lempar ke browser | **Form komentar native in-app** + **balasan berjenjang (`parent`)** → masuk moderasi WP (lewat `/api/comments` atau WP REST dengan `bacapetra-rest-comments.php`) |
| **Galeri Foto** | Gambar bertumpuk vertikal di halaman galeri klasik | Grid foto responsif (2–3 kolom, rasio persegi, tap untuk zoom/preview) |

---

## Rencana Pengerjaan Bertahap

### Fase 1 — Fondasi Design System & Material 3 (Estimasi: 1–2 sesi)
- [ ] Tambahkan font editorial (`google_fonts` atau asset lokal `Newsreader`, `Plus Jakarta Sans`, `JetBrains Mono`).
- [ ] Buat modul tema baru `lib/theme/`:
  - `app_colors.dart`: token warna Light & Dark Mode (Kertas Hangat, Hijau Petra, Terakota, Charcoal, Border).
  - `rubrik_colors.dart`: helper pemetaan slug kategori → warna **Palet Tenun** (Puisi/Saffron, Cerpen/Terakota, Terjemahan/Indigo, Bincang Buku/Hijau Petra, Ulasan/Plum, Sekitar Kita & Jangka/Zaitun).
  - `app_theme.dart`: `ThemeData` Material 3 (`useMaterial3: true`) untuk Light & Dark Mode, termasuk AppBar Hijau Petra, BottomNavigationBar / NavigationBar ber-highlight Terakota, dan Drawer ber-highlight Terakota lembut.
- [ ] Perbarui `lib/main.dart` menggunakan `AppTheme.light` & `AppTheme.dark`, ganti AppBar judul teks biasa dengan identitas logo + wordmark **Bacapetra** yang rapi, serta garis aksen tipis **Pita Tenun** di bawah AppBar.

### Fase 2 — Migrasi Endpoint Headless & Upgrade Data Layer (Estimasi: 1–2 sesi)
- [ ] Rapikan `lib/utils/constants.dart` & `lib/services/api_service.dart`:
  - Hapus duplikasi `_baseUrl` di `ApiService` → gunakan `AppConstants.wpApiBase` & `AppConstants.webBaseUrl`.
  - Siapkan switch mudah dari `www.bacapetra.co/wp-json/wp/v2` ke `redaksi.bacapetra.co/wp-json/wp/v2`.
  - Pastikan semua URL untuk Share & WebView selalu dinormalisasi ke `https://www.bacapetra.co/<slug>`.
- [ ] Upgrade `lib/models/post.dart` & `lib/utils/html_utils.dart`:
  - Tambahkan field `slug`, `date`, `sticky`, `commentStatus`, `isPoetry`, `isTranslation`, `contributor`, `translator`, `cleanExcerpt`, `poetryLines`, dan `primaryCategorySlug`.
  - Porting logika pemisahan **Penulis vs Penerjemah** dan pembersih `Oleh: ... |` dari web Next.js (`src/lib/wp-rest.ts` & `src/lib/html.ts`).
  - Porting parser `tag.description` → `{ avatarUrl, bioHtml }` untuk `lib/models/author.dart`.
- [ ] Perbarui `DetailArtikelScreen._handleLinkTap` agar mengenali tautan internal `/penulis/<slug>` selain `/tag/<slug>`.

### Fase 3 — Makeover UI/UX Layar Utama (Estimasi: 2–3 sesi)
- [ ] **Beranda (`beranda_screen.dart`)**:
  - Tambahkan **Hero Tajuk Utama** bernuansa Hijau Petra + badge Terakota (`Tajuk Utama` / `Pilihan Redaksi`) di bagian atas feed.
  - Perbarui `PostCard` dengan pill kategori berwarna **Palet Tenun**, kredit `Penulis, terj. Penerjemah`, cuplikan bersih, dan varian khusus **Kartu Puisi** (menampilkan 3–4 larik pertama berbaris utuh dengan garis samping).
- [ ] **Detail Artikel (`detail_artikel_screen.dart`)**:
  - Pertahankan warna identitas Bacapetra (Kertas Hangat + aksen Hijau Petra + tautan Terakota), Reading Progress Bar berwarna Terakota/Hijau Petra, dan kontrol **Font Scaling** yang elegan.
  - Pastikan rendering **Puisi** menjaga baris & bait secara presisi (tanpa kolaps spasi/`<br>`).
  - Rapiikan rendering **Galeri Foto** klasik agar tampil dalam grid 2–3 kolom elegan.
- [ ] **Profil Penulis (`author_screen.dart`)**:
  - Tampilkan kartu profil penulis dengan **foto potret bulat**, nama, jumlah karya, dan **biografi HTML** yang rapi, diikuti daftar `Karya <Nama>`.
- [ ] **Rubrik (`rubrik_screen.dart`) & Populer (`popular_screen.dart`)**:
  - Terapkan aksen warna **Palet Tenun** per rubrik dan kartu **Komentar Terbanyak** bernomor monospaced (`01`, `02`, ...).

### Fase 4 — Komentar Native In-App (Estimasi: 1 sesi)
- [ ] Aktifkan `AppConstants.enableCommentPosting = true`.
- [ ] Ubah `lib/widgets/comments_section.dart` dari kartu *"Buka di Browser"* menjadi **Form Komentar Native** (Nama, Surel, Isi Komentar, plus tombol **Balas** pada komentar yang sudah ada untuk *nested replies* `parent`).
- [ ] Hubungkan ke endpoint produksi (`POST https://www.bacapetra.co/api/comments` atau `POST https://redaksi.bacapetra.co/wp-json/wp/v2/comments` setelah `mu-plugins/bacapetra-rest-comments.php` terpasang di Fase 4 web).
- [ ] Tampilkan feedback jelas bahwa komentar telah diterima dan menunggu moderasi redaksi.

### Fase 5 — QA, Aksesibilitas, & Rilis `v2.0.0` (Estimasi: 1 sesi)
- [ ] Jalankan `flutter analyze` (0 error/warning) & audit aksesibilitas (kontras WCAG AA di Light & Dark Mode, touch target ≥ 48dp, semantic labels).
- [ ] Uji menyeluruh di perangkat Android nyata (online, offline SQLite, bookmark, share URL `www.bacapetra.co`, kirim komentar).
- [ ] Bump versi di `pubspec.yaml` ke `2.0.0+3`, perbarui `README.md` + screenshot baru + `RELEASE_NOTES_v2.0.0.md`.
- [ ] Build APK release (`flutter build apk --release`) dan publikasikan ke GitHub Releases (`rebarakaz/bacapetra_app`).

---

## Prasyarat Sinkronisasi dengan Proyek Web (`e:\dev\bacapetra`)
- **Sebelum web cutover (16–20 Des 2026)**: Fase 1, 2, dan 3 aplikasi Android sudah bisa langsung dikerjakan dan diuji menggunakan API `https://www.bacapetra.co/wp-json/wp/v2`.
- **Setelah web cutover ke `redaksi.bacapetra.co` (~21 Des 2026+)**: Switch `AppConstants.wpApiBase` ke `https://redaksi.bacapetra.co/wp-json/wp/v2`, uji Fase 4 (komentar native), lalu rilis **BacaPetra Android v2.0** bersamaan atau segera setelah peluncuran resmi **1 Januari 2027**.
