import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kolaa/app.dart';
import 'package:kolaa/core/storage/local_storage_service.dart';
import 'package:kolaa/features/editor/data/collage_export_service.dart';
import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/editor/data/models/grid_layout_type.dart';
import 'package:kolaa/features/history/data/draft_repository.dart';

class _InMemoryStorageService extends LocalStorageService {
  String? _draftsJson;

  @override
  Future<String?> readDraftsJson() async => _draftsJson;

  @override
  Future<void> writeDraftsJson(String content) async {
    _draftsJson = content;
  }

  @override
  Future<String> copyMediaForProject(String projectId, String sourcePath) async {
    return sourcePath;
  }

  @override
  Future<String> saveProjectThumbnail(
    String projectId,
    Uint8List pngBytes,
  ) async {
    return '/mem/$projectId/thumbnail.png';
  }

  @override
  Future<void> deleteProjectMedia(String projectId) async {}
}

class _FakeExportService extends CollageExportService {
  int savedCount = 0;
  int sharedCount = 0;
  String? lastSavedTitle;

  @override
  Future<Uint8List?> capturePng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    return Uint8List.fromList([137, 80, 78, 71]);
  }

  @override
  Future<ExportResult> saveToGallery(
    Uint8List pngBytes, {
    String? title,
  }) async {
    savedCount++;
    lastSavedTitle = title;
    return ExportResult(
      success: true,
      fileName: CollageExportService.buildExportFileName(title ?? 'Kolase'),
    );
  }

  @override
  Future<ExportResult> shareImage(
    Uint8List pngBytes, {
    String? title,
    Rect? sharePositionOrigin,
  }) async {
    sharedCount++;
    return ExportResult(
      success: true,
      fileName: CollageExportService.buildExportFileName(title ?? 'Kolase'),
    );
  }
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets(
      'HomeScreen opens layout picker, edits frame & emoji, and auto-saves draft on back',
      (WidgetTester tester) async {
    final storage = _InMemoryStorageService();
    final fakeExport = _FakeExportService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(storage),
          collageExportServiceProvider.overrideWithValue(fakeExport),
        ],
        child: const KolaaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Buat Kolase Baru'), findsOneWidget);
    expect(find.text('Template Siap Pakai'), findsOneWidget);

    await tester.tap(find.text('Buat Kolase Baru'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih Tata Letak Foto'), findsOneWidget);

    await tester.tap(find.text(GridLayoutType.twoVertical.label));
    await tester.pumpAndSettle();

    expect(find.text('Tata Letak Grid'), findsOneWidget);
    expect(find.text('Tambah Foto'), findsNWidgets(2));

    // Switch to Bingkai tool and select a fancy modern frame
    await tester.tap(find.text('Bingkai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sunset Glow'));
    await tester.pumpAndSettle();

    // Switch to Emoji tool, add an emoji, verify PicsArt corner handles work
    await tester.tap(find.text('Emoji'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('🎂').first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.open_in_full_rounded), findsOneWidget);

    // Drag resize/rotate handle, then verify delete handle still responds to tap!
    await tester.drag(
      find.byIcon(Icons.open_in_full_rounded),
      const Offset(24, 18),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.open_in_full_rounded), findsNothing);

    await tester.tap(find.text('Ikon Cantik'));
    await tester.pumpAndSettle();
    expect(find.text('Warna:'), findsOneWidget);

    // Navigate back without saving -> confirm exit dialog -> auto-saved to Home draft history!
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari Editor?'), findsOneWidget);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Belum Disimpan (Draft)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Belum Disimpan (Draft)'), findsOneWidget);
  });

  testWidgets('Layout picker and Ikon Cantik have no overflow on 360px screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = _InMemoryStorageService();
    final fakeExport = _FakeExportService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(storage),
          collageExportServiceProvider.overrideWithValue(fakeExport),
        ],
        child: const KolaaApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Open layout picker on narrow 360px screen
    await tester.tap(find.text('Buat Kolase Baru'));
    await tester.pumpAndSettle();
    expect(find.text(GridLayoutType.threeTopOne.label), findsOneWidget);

    // Pick layout & switch to Emoji -> Ikon Cantik
    await tester.tap(find.text(GridLayoutType.threeTopOne.label));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Emoji'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ikon Cantik'));
    await tester.pumpAndSettle();
    expect(find.text('Warna:'), findsOneWidget);
  });

  testWidgets('EditorScreen exports collage to gallery and shows success dialog',
      (WidgetTester tester) async {
    final storage = _InMemoryStorageService();
    final fakeExport = _FakeExportService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(storage),
          collageExportServiceProvider.overrideWithValue(fakeExport),
        ],
        child: const KolaaApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buat Kolase Baru'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(GridLayoutType.fourSquare.label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(GridLayoutType.fourSquare.label));
    await tester.pumpAndSettle();

    // Open 3-dot menu and tap Simpan
    await tester.tap(find.byTooltip('Menu Lainnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(fakeExport.savedCount, 1);
    expect(find.text('Foto Berhasil Disimpan!'), findsOneWidget);

    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Sudah Disimpan'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Sudah Disimpan'), findsOneWidget);
  });

  testWidgets('HomeScreen lists unsaved draft and supports delete confirmation',
      (WidgetTester tester) async {
    final storage = _InMemoryStorageService();
    final repo = DraftRepository(storage);
    await repo.saveDraft(
      CollageProject.createNew(
        id: 'draft-1',
        title: 'Foto Lebaran',
        layoutType: GridLayoutType.fourSquare,
      ).copyWith(frameId: FrameStyleId.festiveGreen),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(storage),
        ],
        child: const KolaaApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Foto Lebaran'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Foto Lebaran'), findsOneWidget);
    expect(find.text('Belum Disimpan (Draft)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Hapus'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus Editan Ini?'), findsOneWidget);

    await tester.tap(find.text('Ya, Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Foto Lebaran'), findsNothing);
    expect(find.text('Belum ada riwayat editan'), findsOneWidget);
  });
}
