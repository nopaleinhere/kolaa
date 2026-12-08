<div align="center">

<img src="assets/icon/kolaa_icon_preview.png" alt="Kolaa Logo" width="112" height="112" />

# Kolaa — Studio Kolase Foto

**Editor kolase foto modern yang estetik, ringan, dan ramah pengguna (termasuk untuk orang tua).**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14+-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/Riverpod-3.5-0284C7?style=flat-square)](https://riverpod.dev)
[![GoRouter](https://img.shields.io/badge/GoRouter-18.1-38BDF8?style=flat-square)](https://pub.dev/packages/go_router)
[![License](https://img.shields.io/github/license/nopaleinhere/kolaa?style=flat-square&color=0F172A)](LICENSE)

*Bagian dari keluarga identitas aplikasi **KotoLog** · Dibangun dengan arsitektur **Feature-First + MVVM**.*

</div>

---

## Fitur Utama

### Tata Letak & Bentuk Grid
- **Grid Biasa Fleksibel**: Pilihan `2`, `3`, `4`, hingga `6` foto dengan rasio `1:1`, `4:5`, dan `4:3`, garis pembagi biru transparan interaktif (muncul saat grid dipilih), pengaturan jarak foto, sudut melengkung otomatis (sudut luar menyatu saat jarak foto rapat `0px` dengan latar transparan), serta mode **Pindah Grid** bebas di dalam bingkai.
- **10 Bentuk Grid Artistik**: Komposisi geometris kurasi siap pakai dengan proporsi & jarak presisi di semua rasio — **Kipas**, **Diagonal**, **Silang X**, **Berlian**, **Panah V**, **Lingkaran**, **3 Lengkung**, **Sarang Lebah** (heksagon equilateral saling mengunci), **Hati**, dan **Miring**.
- **Interaksi Cerdas**: Ketuk untuk pilih/ganti foto, geser & cubit untuk zoom foto pada slot aktif, tahan-seret untuk menukar posisi antar-foto, dan cubit kanvas bebas untuk zoom seluruh kolase.

### Bingkai & Gradasi Kustom
- **Bingkai Tekstur & Preset**: Sunset Glow, Pastel Silk, Kayu Walnut, Luxury Gold, Neon Pop, Film 35mm, Polaroid Estetik, Marble Chic, Confetti Party, Sakura Cat Air, Botani Cat Air, dan Cinta Keluarga.
- **Bingkai Warna & Gradasi 3 Titik**: Atur warna polos atau gradasi **2–3 warna** secara presisi menggunakan **slider gradasi 3 dot** yang dapat digeser langsung.
- **Garis Tepi (Stroke) Kustom**: 4 gaya garis tepi (**Lurus**, **Putus-putus**, **Titik-titik**, **Ganda**) dengan pengaturan warna dan ketebalan.

### Teks, Emoji, Ikon, & Stiker Gambar
- **Teks dengan Live Preview**: 8 pilihan Google Fonts (*Modern Rapi*, *Elegan Klasik*, *Tulisan Tangan*, *Bulat Ceria*, *Majalah Cantik*, *Kaligrafi*, *Tegas Tebal*, *Klasik Hangat*), palet warna, serta latar teks adaptif.
- **Emoji & Ikon Cantik**: Katalog emoji + ikon Material yang bisa diganti warnanya secara langsung.
- **Kontrol Layer Lengkap**: Atur **Opasitas**, posisi layer (**Depan** / **Belakang Grid**), serta handle sudut untuk ubah ukuran, putar, dan hapus langsung di kanvas.

### Pratinjau, Ekspor, Share, & Riwayat Draft
- **Pratinjau Penuh Layar**: Latar gelap kontras dengan dukungan cubit zoom & geser.
- **Ganti Nama Inline**: Ketuk judul langsung di AppBar untuk mengubah nama kolase.
- **Simpan ke Galeri & Share Langsung**: Ekspor PNG resolusi tinggi (`3x`) ke album `Kolaa` dan bagikan langsung ke media sosial/WhatsApp melalui Share Sheet native dengan format nama rapi `<nama_kolase>-kolaa-<YYYYMMDD>-<HHmm>.png`.
- **Auto-Save Draft & Thumbnail Real-Time**: Editan otomatis tersimpan beserta thumbnail terbaru dan dialog konfirmasi saat keluar dari editor.

---

## Arsitektur & Struktur Proyek

Kolaa menerapkan **Feature-First + MVVM** dengan pemisahan tanggung jawab yang jelas serta sentralisasi penuh seluruh teks UI di `AppStrings`.

```text
kolaa/
├── AGENTS.md                         # Panduan pengembangan & aturan kode untuk AI/tim
├── .agents/skills/                   # Workspace agent skills siap pakai
│   ├── kolaa-architecture-and-ui/    # Desain sistem, tombol semantik, dialog, AppStrings
│   ├── kolaa-editor-canvas/          # Kanvas grid, frame, overlay, ekspor, persistensi
│   ├── kolaa-flutter-mvvm-stack/     # Flutter, Dart 3.14, MVVM, Riverpod v3, & library
│   └── kolaa-add-resources/          # Runbook tambah grid, bingkai, font, warna, ikon
├── assets/
│   ├── frames/                       # Tekstur bingkai beresolusi tinggi
│   └── icon/                         # Aset logo master & preview
├── lib/
│   ├── core/
│   │   ├── constants/                # app_constants.dart, app_strings.dart
│   │   ├── router/                   # Konfigurasi GoRouter
│   │   ├── storage/                  # Penyimpanan draft lokal, media & thumbnail
│   │   ├── theme/                    # Palet warna & tema terang ala KotoLog
│   │   └── widgets/                  # KolaaActionButton, KolaaPrimaryButton, KolaaDialog,
│   │                                 # KolaaConfirmDialog, KolaaWatermarkFooter
│   └── features/
│       ├── home/                     # Beranda, HeroCard, TemplateCatalogCard, DraftHistoryCard
│       ├── editor/                   # EditorScreen, EditorViewModel, Canvas, Panels, Export
│       └── history/                  # DraftRepository
└── test/                             # Unit & widget tests (termasuk uji geometri & 360px)
```

---

## Tech Stack

| Kategori | Paket / Teknologi |
| :--- | :--- |
| Framework & Bahasa | Flutter · Dart `^3.14.2` |
| State Management | `flutter_riverpod ^3.5.0` (`Notifier` / `AsyncNotifier`) |
| Routing | `go_router ^18.1.5` |
| UI Kit & Tipografi | `material_ui ^1.1.0` · `google_fonts ^9.0.0` |
| Media, Ekspor & Share | `image_picker ^1.2.4` · `gal ^3.0.1` · `share_plus ^13.3.1` |
| Penyimpanan Lokal | `path_provider ^2.1.6` · `uuid ^4.6.0` |

---

## Menjalankan Proyek

### Prasyarat
- Flutter SDK terbaru (Dart `^3.14.2`)
- Perangkat Android/iOS atau emulator

### Langkah Instalasi

```bash
# 1. Clone repositori
git clone https://github.com/nopaleinhere/kolaa.git
cd kolaa

# 2. Pasang dependensi
flutter pub get

# 3. Jalankan aplikasi
flutter run
```

### Analisis & Pengujian

```bash
# Cek static analysis (target: 0 issues)
flutter analyze

# Jalankan seluruh unit & widget tests
flutter test
```

---

## Panduan Kontribusi & AI Agent Skills

Repositori ini dilengkapi [AGENTS.md](AGENTS.md) dan **4 workspace skills** di `.agents/skills/` agar developer lain maupun coding agent dapat langsung memahami konvensi proyek (struktur MVVM, `AppStrings`, `KolaaActionButton`, `KolaaDialog`, aturan anti-ANR, hingga langkah menambah bentuk grid, bingkai, font, warna, emoji, dan ikon baru).

---

<div align="center">

**Kolaa** · Studio Kolase Foto · Versi 1.0.0  
Dibuat oleh [Naufal Ulwan](https://github.com/nopaleinhere)

</div>
