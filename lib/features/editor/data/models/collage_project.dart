import 'package:uuid/uuid.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/features/editor/data/models/canvas_overlay.dart';
import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/editor/data/models/grid_layout_type.dart';
import 'package:kolaa/features/editor/data/models/grid_photo_slot.dart';
import 'package:kolaa/features/editor/data/models/grid_shape_style.dart';

/// Complete serializable state of a Kolaa collage edit session.
/// Used both during live editing and for restoring unsaved draft history
/// with the exact same state as the last edit.
class CollageProject {
  const CollageProject({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.isSavedToGallery = false,
    this.thumbnailPath,
    this.layoutType = GridLayoutType.fourSquare,
    this.aspectRatio = 1.0,
    this.spacing = 6.0,
    this.cornerRadius = 8.0,
    this.splitX = 0.5,
    this.splitY = 0.5,
    this.splitX2 = 0.67,
    this.gridScale = 1.0,
    this.gridOffsetX = 0.0,
    this.gridOffsetY = 0.0,
    this.gridShape = GridShapeStyle.rectangle,
    this.frameId = FrameStyleId.none,
    this.customFrameColor1 = 0xFFFFFFFF,
    this.customFrameColor2 = 0xFFBAE6FD,
    this.customFrameColor3 = 0xFFFBCFE8,
    this.customFrameGradientCount = 2,
    this.customFrameStop1 = 0.0,
    this.customFrameStop2 = 0.5,
    this.customFrameStop3 = 1.0,
    this.customFrameStrokeEnabled = false,
    this.customFrameStrokeColor = 0xFF0284C7,
    this.customFrameStrokeWidth = 4.0,
    this.customFrameStrokeStyle = FrameStrokeStyle.solid,
    required this.slots,
    this.overlays = const [],
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSavedToGallery;
  final String? thumbnailPath;
  final GridLayoutType layoutType;
  final double aspectRatio;
  final double spacing;
  final double cornerRadius;
  final double splitX;
  final double splitY;
  final double splitX2;
  final double gridScale;
  final double gridOffsetX;
  final double gridOffsetY;
  final GridShapeStyle gridShape;
  final FrameStyleId frameId;
  final int customFrameColor1;
  final int customFrameColor2;
  final int customFrameColor3;
  final int customFrameGradientCount;
  final double customFrameStop1;
  final double customFrameStop2;
  final double customFrameStop3;
  final bool customFrameStrokeEnabled;
  final int customFrameStrokeColor;
  final double customFrameStrokeWidth;
  final FrameStrokeStyle customFrameStrokeStyle;
  final List<GridPhotoSlot> slots;
  final List<CanvasOverlay> overlays;

  factory CollageProject.createNew({
    String? id,
    String title = AppStrings.defaultProjectTitle,
    GridLayoutType layoutType = GridLayoutType.fourSquare,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    return CollageProject(
      id: id ?? const Uuid().v4(),
      title: title,
      createdAt: timestamp,
      updatedAt: timestamp,
      layoutType: layoutType,
      slots: List.generate(
        layoutType.slotCount,
        (index) => GridPhotoSlot(slotIndex: index),
      ),
    );
  }

  int get filledPhotoCount => slots.where((s) => s.hasPhoto).length;

  /// Whether the user has made meaningful edits worth keeping in draft history.
  bool get hasContent =>
      filledPhotoCount > 0 ||
      overlays.isNotEmpty ||
      frameId != FrameStyleId.none ||
      gridShape.isArtistic;

  CollageProject copyWith({
    String? title,
    DateTime? updatedAt,
    bool? isSavedToGallery,
    String? thumbnailPath,
    bool clearThumbnail = false,
    GridLayoutType? layoutType,
    double? aspectRatio,
    double? spacing,
    double? cornerRadius,
    double? splitX,
    double? splitY,
    double? splitX2,
    double? gridScale,
    double? gridOffsetX,
    double? gridOffsetY,
    GridShapeStyle? gridShape,
    FrameStyleId? frameId,
    int? customFrameColor1,
    int? customFrameColor2,
    int? customFrameColor3,
    int? customFrameGradientCount,
    double? customFrameStop1,
    double? customFrameStop2,
    double? customFrameStop3,
    bool? customFrameStrokeEnabled,
    int? customFrameStrokeColor,
    double? customFrameStrokeWidth,
    FrameStrokeStyle? customFrameStrokeStyle,
    List<GridPhotoSlot>? slots,
    List<CanvasOverlay>? overlays,
  }) {
    return CollageProject(
      id: id,
      title: title ?? this.title,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSavedToGallery: isSavedToGallery ?? this.isSavedToGallery,
      thumbnailPath:
          clearThumbnail ? null : (thumbnailPath ?? this.thumbnailPath),
      layoutType: layoutType ?? this.layoutType,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      spacing: spacing ?? this.spacing,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      splitX: splitX ?? this.splitX,
      splitY: splitY ?? this.splitY,
      splitX2: splitX2 ?? this.splitX2,
      gridScale: gridScale ?? this.gridScale,
      gridOffsetX: gridOffsetX ?? this.gridOffsetX,
      gridOffsetY: gridOffsetY ?? this.gridOffsetY,
      gridShape: gridShape ?? this.gridShape,
      frameId: frameId ?? this.frameId,
      customFrameColor1: customFrameColor1 ?? this.customFrameColor1,
      customFrameColor2: customFrameColor2 ?? this.customFrameColor2,
      customFrameColor3: customFrameColor3 ?? this.customFrameColor3,
      customFrameGradientCount:
          customFrameGradientCount ?? this.customFrameGradientCount,
      customFrameStop1: customFrameStop1 ?? this.customFrameStop1,
      customFrameStop2: customFrameStop2 ?? this.customFrameStop2,
      customFrameStop3: customFrameStop3 ?? this.customFrameStop3,
      customFrameStrokeEnabled:
          customFrameStrokeEnabled ?? this.customFrameStrokeEnabled,
      customFrameStrokeColor:
          customFrameStrokeColor ?? this.customFrameStrokeColor,
      customFrameStrokeWidth:
          customFrameStrokeWidth ?? this.customFrameStrokeWidth,
      customFrameStrokeStyle:
          customFrameStrokeStyle ?? this.customFrameStrokeStyle,
      slots: slots ?? this.slots,
      overlays: overlays ?? this.overlays,
    );
  }

  /// Ensures [slots] has exactly [count] slots while preserving existing photos.
  CollageProject withSlotCount(int count) {
    final newSlots = List.generate(count, (index) {
      if (index < slots.length) {
        return slots[index].copyWith(slotIndex: index);
      }
      return GridPhotoSlot(slotIndex: index);
    });
    return copyWith(slots: newSlots, updatedAt: DateTime.now());
  }

  /// Switches layout while preserving existing photos up to the new slot count.
  CollageProject withLayout(GridLayoutType newLayout) {
    final newSlots = List.generate(newLayout.slotCount, (index) {
      if (index < slots.length) {
        return slots[index].copyWith(slotIndex: index);
      }
      return GridPhotoSlot(slotIndex: index);
    });
    return copyWith(
      layoutType: newLayout,
      splitX: newLayout == GridLayoutType.sixGrid ? 0.33 : 0.5,
      splitY: 0.5,
      splitX2: 0.67,
      slots: newSlots,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isSavedToGallery': isSavedToGallery,
      'thumbnailPath': thumbnailPath,
      'layoutType': layoutType.id,
      'aspectRatio': aspectRatio,
      'spacing': spacing,
      'cornerRadius': cornerRadius,
      'splitX': splitX,
      'splitY': splitY,
      'splitX2': splitX2,
      'gridScale': gridScale,
      'gridOffsetX': gridOffsetX,
      'gridOffsetY': gridOffsetY,
      'gridShape': gridShape.name,
      'frameId': frameId.name,
      'customFrameColor1': customFrameColor1,
      'customFrameColor2': customFrameColor2,
      'customFrameColor3': customFrameColor3,
      'customFrameGradientCount': customFrameGradientCount,
      'customFrameStop1': customFrameStop1,
      'customFrameStop2': customFrameStop2,
      'customFrameStop3': customFrameStop3,
      'customFrameStrokeEnabled': customFrameStrokeEnabled,
      'customFrameStrokeColor': customFrameStrokeColor,
      'customFrameStrokeWidth': customFrameStrokeWidth,
      'customFrameStrokeStyle': customFrameStrokeStyle.name,
      'slots': slots.map((s) => s.toJson()).toList(),
      'overlays': overlays.map((o) => o.toJson()).toList(),
    };
  }

  factory CollageProject.fromJson(Map<String, dynamic> json) {
    final layoutType = GridLayoutType.fromId(json['layoutType'] as String?);
    final rawSlots = (json['slots'] as List<dynamic>? ?? [])
        .map((e) => GridPhotoSlot.fromJson(e as Map<String, dynamic>))
        .toList();
    final rawOverlays = (json['overlays'] as List<dynamic>? ?? [])
        .map((e) => CanvasOverlay.fromJson(e as Map<String, dynamic>))
        .toList();

    return CollageProject(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Kolase',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isSavedToGallery: json['isSavedToGallery'] as bool? ?? false,
      thumbnailPath: json['thumbnailPath'] as String?,
      layoutType: layoutType,
      aspectRatio: (json['aspectRatio'] as num?)?.toDouble() ?? 1.0,
      spacing: (json['spacing'] as num?)?.toDouble() ?? 6.0,
      cornerRadius: (json['cornerRadius'] as num?)?.toDouble() ?? 8.0,
      splitX: (json['splitX'] as num?)?.toDouble() ??
          (layoutType == GridLayoutType.sixGrid ? 0.33 : 0.5),
      splitY: (json['splitY'] as num?)?.toDouble() ?? 0.5,
      splitX2: (json['splitX2'] as num?)?.toDouble() ?? 0.67,
      gridScale: (json['gridScale'] as num?)?.toDouble() ?? 1.0,
      gridOffsetX: (json['gridOffsetX'] as num?)?.toDouble() ?? 0.0,
      gridOffsetY: (json['gridOffsetY'] as num?)?.toDouble() ?? 0.0,
      gridShape: GridShapeStyle.fromName(json['gridShape'] as String?),
      frameId: FrameStyleId.fromName(json['frameId'] as String?),
      customFrameColor1:
          (json['customFrameColor1'] as num?)?.toInt() ?? 0xFFFFFFFF,
      customFrameColor2:
          (json['customFrameColor2'] as num?)?.toInt() ?? 0xFFBAE6FD,
      customFrameColor3:
          (json['customFrameColor3'] as num?)?.toInt() ?? 0xFFFBCFE8,
      customFrameGradientCount:
          (json['customFrameGradientCount'] as num?)?.toInt().clamp(2, 3) ?? 2,
      customFrameStop1:
          (json['customFrameStop1'] as num?)?.toDouble() ?? 0.0,
      customFrameStop2:
          (json['customFrameStop2'] as num?)?.toDouble() ?? 0.5,
      customFrameStop3:
          (json['customFrameStop3'] as num?)?.toDouble() ?? 1.0,
      customFrameStrokeEnabled:
          json['customFrameStrokeEnabled'] as bool? ?? false,
      customFrameStrokeColor:
          (json['customFrameStrokeColor'] as num?)?.toInt() ?? 0xFF0284C7,
      customFrameStrokeWidth:
          (json['customFrameStrokeWidth'] as num?)?.toDouble() ?? 4.0,
      customFrameStrokeStyle: FrameStrokeStyle.fromName(
        json['customFrameStrokeStyle'] as String?,
      ),
      slots: rawSlots.isNotEmpty
          ? rawSlots
          : List.generate(
              layoutType.slotCount,
              (index) => GridPhotoSlot(slotIndex: index),
            ),
      overlays: rawOverlays,
    );
  }
}
