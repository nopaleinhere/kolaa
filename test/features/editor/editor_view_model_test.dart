import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kolaa/core/storage/local_storage_service.dart';
import 'package:kolaa/features/editor/data/collage_export_service.dart';
import 'package:kolaa/features/editor/data/models/canvas_overlay.dart';
import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/editor/data/models/grid_layout_type.dart';
import 'package:kolaa/features/editor/data/models/grid_shape_style.dart';
import 'package:kolaa/features/editor/view_model/editor_view_model.dart';

class _InMemoryStorage extends LocalStorageService {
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

void main() {
  group('EditorViewModel', () {
    test('supports layout/frame changes, undo/redo, and draft persistence',
        () async {
      final storage = _InMemoryStorage();
      final container = ProviderContainer(
        overrides: [
          localStorageServiceProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);

      // Keep autoDispose provider alive during test
      final sub = container.listen(editorViewModelProvider, (_, _) {});
      addTearDown(sub.close);

      final vm = container.read(editorViewModelProvider.notifier);
      await vm.initialize(initialLayout: GridLayoutType.twoVertical);

      expect(
        container.read(editorViewModelProvider).project.layoutType,
        GridLayoutType.twoVertical,
      );

      vm.changeLayout(GridLayoutType.fourSquare);
      vm.setFrame(FrameStyleId.warmWood);
      vm.setSpacing(12);
      vm.setCornerRadius(16);

      var state = container.read(editorViewModelProvider);
      expect(state.project.layoutType, GridLayoutType.fourSquare);
      expect(state.project.frameId, FrameStyleId.warmWood);
      expect(state.project.spacing, 12);
      expect(state.project.cornerRadius, 16);
      expect(state.canUndo, true);

      // Undo frame change
      vm.undo();
      state = container.read(editorViewModelProvider);
      expect(state.project.frameId, FrameStyleId.none);
      expect(state.canRedo, true);

      // Redo frame change
      vm.redo();
      state = container.read(editorViewModelProvider);
      expect(state.project.frameId, FrameStyleId.warmWood);

      // Persist draft and reload into fresh session
      final projectId = state.project.id;
      await vm.persistDraftIfNeeded();

      await vm.initialize(draftId: projectId);
      final restored = container.read(editorViewModelProvider).project;
      expect(restored.id, projectId);
      expect(restored.layoutType, GridLayoutType.fourSquare);
      expect(restored.frameId, FrameStyleId.warmWood);
    });

    test('supports adding, scaling, rotating, and removing overlays', () async {
      final storage = _InMemoryStorage();
      final container = ProviderContainer(
        overrides: [
          localStorageServiceProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(editorViewModelProvider, (_, _) {});
      addTearDown(sub.close);

      final vm = container.read(editorViewModelProvider.notifier);
      await vm.initialize(initialLayout: GridLayoutType.fourSquare);

      vm.addTextOverlay(
        text: 'Keluarga Bahagia',
        fontFamily: 'Playfair Display',
      );
      vm.addEmojiOverlay('🎂');
      await vm.addImageOverlay('/tmp/sticker.png');

      var state = container.read(editorViewModelProvider);
      expect(state.project.overlays.length, 3);
      expect(state.project.overlays[0], isA<TextOverlayItem>());
      expect(state.project.overlays[1], isA<EmojiOverlayItem>());
      expect(state.project.overlays[2], isA<ImageOverlayItem>());

      // Adjust scale & rotation on currently selected overlay (the image)
      vm.adjustSelectedOverlayScale(0.25);
      vm.adjustSelectedOverlayRotation(0.5);
      state = container.read(editorViewModelProvider);
      expect(state.project.overlays[2].scale, closeTo(1.25, 0.001));
      expect(state.project.overlays[2].rotation, closeTo(0.5, 0.001));

      // Remove selected overlay
      vm.removeOverlay(state.project.overlays[2].id);
      state = container.read(editorViewModelProvider);
      expect(state.project.overlays.length, 2);
      expect(state.selectedOverlayId, isNull);

      // Add icon overlay, update color live, opacity, and behindFrame
      vm.addIconOverlay(0xe25b, colorValue: 0xFF0F766E);
      vm.updateSelectedIconColor(0xFFB91C1C);
      vm.updateSelectedOverlayStyle(opacity: 0.55, behindFrame: true);
      state = container.read(editorViewModelProvider);
      final iconOverlay = state.project.overlays.last as EmojiOverlayItem;
      expect(iconOverlay.colorValue, 0xFFB91C1C);
      expect(iconOverlay.opacity, closeTo(0.55, 0.001));
      expect(iconOverlay.behindFrame, true);

      // Stylish grid shape (fixed 3-slot Fan/Kipas), custom 3-color gradient with 3 stops + dashed stroke, and expand mode
      vm.setGridShape(GridShapeStyle.fanRays);
      vm.setFrame(FrameStyleId.customGradient);
      vm.updateCustomFrame(
        color1: 0xFF38BDF8,
        color2: 0xFFEC4899,
        color3: 0xFFF59E0B,
        gradientCount: 3,
        stop1: 0.1,
        stop2: 0.65,
        stop3: 0.95,
        strokeEnabled: true,
        strokeColor: 0xFF0F172A,
        strokeWidth: 6.0,
        strokeStyle: FrameStrokeStyle.dashed,
      );
      vm.toggleExpandMode();
      state = container.read(editorViewModelProvider);
      expect(state.project.gridShape, GridShapeStyle.fanRays);
      expect(state.project.gridShape.isArtistic, true);
      expect(state.project.slots.length, 3);
      expect(state.project.customFrameGradientCount, 3);
      expect(state.project.customFrameStop1, closeTo(0.1, 0.001));
      expect(state.project.customFrameStop2, closeTo(0.65, 0.001));
      expect(state.project.customFrameStop3, closeTo(0.95, 0.001));
      expect(state.project.customFrameStrokeEnabled, true);
      expect(state.project.customFrameStrokeWidth, closeTo(6.0, 0.001));
      expect(state.project.customFrameStrokeStyle, FrameStrokeStyle.dashed);
      expect(state.isExpanded, true);

      // Resize grid proportions, scale/move whole grid block, and reset back
      vm.updateGridSplits(splitX: 0.35, splitY: 0.65);
      vm.updateGridTransform(
        gridScale: 0.72,
        gridOffsetX: 0.05,
        gridOffsetY: -0.12,
      );
      state = container.read(editorViewModelProvider);
      expect(state.project.splitX, closeTo(0.35, 0.001));
      expect(state.project.splitY, closeTo(0.65, 0.001));
      expect(state.project.gridScale, closeTo(0.72, 0.001));
      expect(state.project.gridOffsetY, closeTo(-0.12, 0.001));

      vm.resetGridSplits();
      state = container.read(editorViewModelProvider);
      expect(state.project.splitX, closeTo(0.5, 0.001));
      expect(state.project.splitY, closeTo(0.5, 0.001));
      expect(state.project.gridScale, closeTo(1.0, 0.001));
      expect(state.project.gridOffsetY, closeTo(0.0, 0.001));

      // Swap two grid photo slots
      await vm.setSlotPhoto(0, '/tmp/photo_a.jpg');
      await vm.setSlotPhoto(1, '/tmp/photo_b.jpg');
      await vm.swapSlots(0, 1);
      state = container.read(editorViewModelProvider);
      expect(state.project.slots[0].imagePath, '/tmp/photo_b.jpg');
      expect(state.project.slots[1].imagePath, '/tmp/photo_a.jpg');

      // Rename title and verify export filename includes title + KOLAA + date
      vm.setTitle('Liburan Bali!');
      state = container.read(editorViewModelProvider);
      expect(state.project.title, 'Liburan Bali!');
      final exportName = CollageExportService.buildExportFileName(
        state.project.title,
        now: DateTime(2026, 12, 8, 1, 35),
      );
      expect(exportName, 'liburan_bali-kolaa-20261208-0135');

      // Mark saved to gallery with thumbnail
      await vm.markSavedToGallery(thumbnailBytes: Uint8List.fromList([1, 2, 3]));
      state = container.read(editorViewModelProvider);
      expect(state.project.isSavedToGallery, true);
      expect(state.project.thumbnailPath, contains('thumbnail.png'));
    });
  });
}
