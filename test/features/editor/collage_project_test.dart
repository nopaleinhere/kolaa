import 'package:flutter_test/flutter_test.dart';

import 'package:kolaa/features/editor/data/models/canvas_overlay.dart';
import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/editor/data/models/grid_layout_type.dart';
import 'package:kolaa/features/editor/data/models/grid_photo_slot.dart';

void main() {
  group('CollageProject serialization', () {
    test('preserves full edit state across JSON round-trip', () {
      final createdAt = DateTime(2026, 12, 7, 10, 30);
      final updatedAt = DateTime(2026, 12, 7, 11, 15);

      final original = CollageProject(
        id: 'proj-1',
        title: 'Liburan Keluarga',
        createdAt: createdAt,
        updatedAt: updatedAt,
        isSavedToGallery: false,
        thumbnailPath: '/tmp/thumb.png',
        layoutType: GridLayoutType.threeTopOne,
        aspectRatio: 0.8,
        spacing: 10.0,
        cornerRadius: 14.0,
        frameId: FrameStyleId.floralGold,
        slots: const [
          GridPhotoSlot(
            slotIndex: 0,
            imagePath: '/media/photo1.jpg',
            scale: 1.5,
            offsetX: 12.0,
            offsetY: -8.0,
          ),
          GridPhotoSlot(slotIndex: 1, imagePath: '/media/photo2.jpg'),
          GridPhotoSlot(slotIndex: 2),
        ],
        overlays: const [
          TextOverlayItem(
            id: 'txt-1',
            text: 'Selamat Ulang Tahun Ibu!',
            fontFamily: 'Playfair Display',
            colorValue: 0xFFFFFFFF,
            backgroundColorValue: 0xFF0F766E,
            fontSize: 30.0,
            isBold: true,
            x: 0.45,
            y: 0.2,
            scale: 1.2,
            rotation: 0.1,
          ),
          EmojiOverlayItem(
            id: 'emo-1',
            emoji: '🎂',
            size: 54.0,
            x: 0.75,
            y: 0.8,
            scale: 1.1,
            rotation: -0.15,
          ),
          ImageOverlayItem(
            id: 'img-1',
            imagePath: '/media/sticker.png',
            width: 120.0,
            height: 90.0,
            borderRadius: 16.0,
            x: 0.25,
            y: 0.65,
            scale: 0.9,
            rotation: 0.25,
          ),
        ],
      );

      final restored = CollageProject.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.createdAt, original.createdAt);
      expect(restored.updatedAt, original.updatedAt);
      expect(restored.isSavedToGallery, false);
      expect(restored.thumbnailPath, original.thumbnailPath);
      expect(restored.layoutType, GridLayoutType.threeTopOne);
      expect(restored.aspectRatio, 0.8);
      expect(restored.spacing, 10.0);
      expect(restored.cornerRadius, 14.0);
      expect(restored.frameId, FrameStyleId.floralGold);
      expect(restored.slots, original.slots);
      expect(restored.overlays, original.overlays);
      expect(restored.filledPhotoCount, 2);
      expect(restored.hasContent, true);
    });

    test('withLayout preserves existing photos when changing grid', () {
      final project = CollageProject.createNew(
        id: 'proj-2',
        layoutType: GridLayoutType.twoVertical,
      ).copyWith(
        slots: const [
          GridPhotoSlot(slotIndex: 0, imagePath: '/a.jpg'),
          GridPhotoSlot(slotIndex: 1, imagePath: '/b.jpg'),
        ],
      );

      final expanded = project.withLayout(GridLayoutType.fourSquare);
      expect(expanded.slots.length, 4);
      expect(expanded.slots[0].imagePath, '/a.jpg');
      expect(expanded.slots[1].imagePath, '/b.jpg');
      expect(expanded.slots[2].imagePath, isNull);
      expect(expanded.slots[3].imagePath, isNull);
    });
  });
}
