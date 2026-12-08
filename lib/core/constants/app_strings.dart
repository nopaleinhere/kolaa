/// Centralized user-facing UI strings for Kolaa.
/// Keep all visible text here instead of hardcoding strings inside widgets.
class AppStrings {
  const AppStrings._();

  // Brand & Footer
  static const String appName = 'Kolaa';
  static const String appTagline = 'Studio Kolase Foto';
  static const String appVersionLabel = 'Versi 1.0.0';
  static const String galleryAlbumName = 'Kolaa';

  // Common Actions
  static const String back = 'Kembali';
  static const String close = 'Tutup';
  static const String cancel = 'Batal';
  static const String save = 'Simpan';
  static const String share = 'Share';
  static const String delete = 'Hapus';
  static const String reset = 'Reset';
  static const String retry = 'Coba Lagi';
  static const String done = 'Selesai';
  static const String moreMenu = 'Menu Lainnya';
  static const String undo = 'Batalkan';
  static const String redo = 'Ulangi';

  // Home Screen
  static const String homeHeroEyebrow = 'Kolase Foto';
  static const String homeHeroTag = 'Mudah & Cepat';
  static const String homeHeroTitle = 'Abadikan Momen Keluarga';
  static const String homeHeroSubtitle =
      'Susun foto dalam grid, tambah bingkai cantik, teks, dan stiker tanpa ribet.';
  static const String createNewCollage = 'Buat Kolase Baru';
  static const String templateSectionTitle = 'Template Siap Pakai';
  static const String templateSectionSubtitle =
      'Sentuh salah satu untuk langsung mulai mengedit.';
  static const String chooseGrid = 'Pilih Grid';
  static const String historySectionTitle = 'Riwayat Editan';
  static const String historySectionSubtitle =
      'Editan yang belum disimpan otomatis tersimpan di sini.';
  static const String emptyDraftsTitle = 'Belum ada riwayat editan';
  static const String emptyDraftsSubtitle =
      'Pilih template di atas atau tekan "Buat Kolase Baru" untuk mulai.';
  static const String loadDraftsError = 'Gagal memuat riwayat editan.';
  static const String statusSaved = 'Sudah Disimpan';
  static const String statusDraft = 'Belum Disimpan (Draft)';
  static const String continueEdit = 'Lanjutkan';
  static const String lastEditedPrefix = 'Terakhir diedit:';

  // Layout Picker Sheet
  static const String pickLayoutTitle = 'Pilih Tata Letak Foto';
  static const String pickLayoutSubtitle =
      'Sentuh salah satu kotak di bawah untuk mulai membuat kolase.';
  static String photoCount(int count) => '$count Foto';
  static String photoSummary(int filled, int total, String frameName) =>
      '$filled/$total foto • $frameName';
  static String todayTime(String hh, String mm) => 'Hari ini, $hh:$mm';
  static const List<String> shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  // Delete Draft Dialog
  static const String deleteDraftTitle = 'Hapus Editan Ini?';
  static String deleteDraftMessage(String title) =>
      'Editan "$title" akan dihapus dari riwayat dan tidak bisa dikembalikan.';
  static const String deleteDraftConfirm = 'Ya, Hapus';

  // Editor Screen, Tools & AppBar
  static const String toolGrid = 'Grid';
  static const String toolFrame = 'Bingkai';
  static const String toolText = 'Teks';
  static const String toolEmoji = 'Emoji';
  static const String toolImage = 'Gambar';
  static const String defaultProjectTitle = 'Kolase Baru';
  static const String defaultExportBaseTitle = 'Kolase';
  static const String defaultShareSubject = 'Kolase Kolaa';
  static String defaultLayoutTitle(int slotCount) => 'Kolase $slotCount Foto';
  static const String renameHint = 'Nama kolase...';
  static const String saveTitleTooltip = 'Simpan Nama';
  static const String previewButton = 'Pratinjau';
  static const String previewTitle = 'Pratinjau Hasil Kolase';
  static const String exitEditorTitle = 'Keluar dari Editor?';
  static const String exitEditorMessageWithContent =
      'Perubahan Anda akan otomatis tersimpan sebagai draft agar bisa dilanjutkan nanti.';
  static const String exitEditorMessageEmpty =
      'Apakah Anda yakin ingin kembali ke beranda?';
  static const String exitEditorConfirm = 'Keluar';

  // Photo Slot Action Sheet
  static const String slotSheetTitleEdit = 'Atur Foto di Kotak Ini';
  static const String slotSheetTitlePick = 'Pilih Sumber Foto';
  static const String slotReplaceFromGallery = 'Ganti Foto dari Galeri';
  static const String slotPickFromGallery = 'Pilih Foto dari Galeri';
  static const String slotTakeWithCamera = 'Ambil Foto dengan Kamera';
  static const String slotZoomIn = 'Perbesar';
  static const String slotZoomOut = 'Perkecil';
  static const String slotResetPosition = 'Tampilkan Utuh (Reset Posisi)';
  static const String slotRemovePhoto = 'Hapus Foto dari Kotak';

  // Export & Share
  static const String exportSuccessTitle = 'Foto Berhasil Disimpan!';
  static const String exportSuccessMessage =
      'Hasil kolase Anda sudah masuk ke Galeri HP di album "Kolaa".';
  static const String backToHome = 'Kembali ke Beranda';
  static const String keepEditing = 'Lanjut Edit Foto Ini';
  static const String exportCaptureError =
      'Gagal memproses gambar kolase. Silakan coba lagi.';
  static const String exportPermissionError =
      'Izin akses galeri belum diberikan. Mohon izinkan penyimpanan agar foto bisa disimpan.';
  static String exportGalleryErrorWithCode(String code) =>
      'Gagal menyimpan ke galeri ($code).';
  static const String exportGalleryGenericError =
      'Terjadi kesalahan saat menyimpan foto ke galeri.';
  static const String sharePrepareError =
      'Gagal menyiapkan gambar untuk dibagikan.';
  static const String shareGenericError =
      'Gagal membuka menu bagikan. Silakan coba lagi.';

  // Grid Tool Panel
  static const String gridPanelTitle = 'Tata Letak Grid';
  static const String gridScaleLabel = 'Ukuran Grid';
  static const String gridSpacingLabel = 'Jarak Foto';
  static const String gridCornerLabel = 'Sudut';
  static const String moveGridButton = 'Pindah Grid';
  static const String doneMoveGridButton = 'Selesai Pindah';
  static const String moveGridHint = 'Geser atau Cubit Posisi Kolase';
  static const String addPhotoPlaceholder = 'Tambah Foto';
  static const String dropPhotoHere = 'Lepas di Sini';

  // Text Tool & Editor Sheet
  static const String addTextButton = 'Tambah Teks';
  static const String editTextButton = 'Ubah Teks';
  static const String addTextSheetTitle = 'Tambah Teks Baru';
  static const String textPreviewFallback = 'Contoh Teks Kolaa';
  static const String textInputHint = 'Tulis kata-kata di sini...';
  static const String fontSectionTitle = 'Jenis Huruf';
  static const String textColorSectionTitle = 'Warna Tulisan';
  static const String textBgSectionTitle = 'Latar Belakang';
  static const String applyTextButton = 'Pasang Teks';
  static const String saveChangesButton = 'Simpan Perubahan';
  static const String bgNone = 'Tanpa Latar';
  static const String bgWhite = 'Putih';
  static const String bgDark = 'Gelap';
  static const String bgWarmCream = 'Krem Hangat';
  static const String textOverlayHint =
      'Seret sudut kanan-bawah pada teks untuk memperbesar & memutar langsung.';
  static String withBehindSuffix(String label) => '$label (Belakang)';

  // Image Overlay Tool Panel
  static const String fromGalleryButton = 'Dari Galeri';
  static const String fromCameraButton = 'Kamera';
  static String imageOverlayLabel(int index, {required bool isBehind}) =>
      isBehind ? 'Gambar ${index + 1} (Belakang)' : 'Gambar ${index + 1}';
  static const String imageOverlayHint =
      'Geser gambar untuk pindah posisi, seret sudut kanan-bawah untuk ubah ukuran & putar.';

  // Emoji & Icon Tool Panel
  static const String emojiTabLabel = 'Emoji';
  static const String iconTabLabel = 'Ikon Cantik';
  static const String iconColorLabel = 'Warna:';
  static const String behindShortLabel = 'Belakang';

  // Frame Tool Panel
  static const String framePanelTitle = 'Pilih Bingkai';
  static const String gradientCountLabel = 'Jumlah Warna:';
  static const String twoColorsLabel = '2 Warna';
  static const String threeColorsLabel = '3 Warna';
  static const String colorSingleLabel = 'Warna';
  static const String color1Label = 'Warna 1';
  static const String color2Label = 'Warna 2';
  static const String color3Label = 'Warna 3';
  static const String gradientStopsHint =
      'Atur Posisi Titik Gradasi (Geser Dot)';
  static const String strokeSectionTitle = 'Garis Tepi (Stroke)';
  static const String strokeColorLabel = 'Garis';
  static const String strokeWidthLabel = 'Tebal';

  // Overlay Style Bar
  static const String opacityLabel = 'Opasitas';
  static const String layerPositionLabel = 'Posisi:';
  static const String layerFrontLabel = 'Depan';
  static const String layerBehindGridLabel = 'Belakang Grid';
}
