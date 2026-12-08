import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/features/editor/data/models/canvas_overlay.dart';
import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/editor/data/models/grid_layout_type.dart';
import 'package:kolaa/features/editor/data/models/grid_shape_style.dart';
import 'package:kolaa/features/history/data/draft_repository.dart';

enum EditorTool {
  grid(AppStrings.toolGrid),
  frame(AppStrings.toolFrame),
  text(AppStrings.toolText),
  emoji(AppStrings.toolEmoji),
  image(AppStrings.toolImage);

  const EditorTool(this.label);
  final String label;
}

class EditorState {
  const EditorState({
    required this.project,
    this.isLoading = true,
    this.isExportMode = false,
    this.isSaving = false,
    this.isMovingGrid = false,
    this.isExpanded = false,
    this.activeTool = EditorTool.grid,
    this.selectedSlotIndex,
    this.selectedOverlayId,
    this.undoStack = const [],
    this.redoStack = const [],
  });

  final CollageProject project;
  final bool isLoading;
  final bool isExportMode;
  final bool isSaving;
  final bool isMovingGrid;
  final bool isExpanded;
  final EditorTool activeTool;
  final int? selectedSlotIndex;
  final String? selectedOverlayId;
  final List<CollageProject> undoStack;
  final List<CollageProject> redoStack;

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  EditorState copyWith({
    CollageProject? project,
    bool? isLoading,
    bool? isExportMode,
    bool? isSaving,
    bool? isMovingGrid,
    bool? isExpanded,
    EditorTool? activeTool,
    int? selectedSlotIndex,
    bool clearSelectedSlot = false,
    String? selectedOverlayId,
    bool clearSelectedOverlay = false,
    List<CollageProject>? undoStack,
    List<CollageProject>? redoStack,
  }) {
    return EditorState(
      project: project ?? this.project,
      isLoading: isLoading ?? this.isLoading,
      isExportMode: isExportMode ?? this.isExportMode,
      isSaving: isSaving ?? this.isSaving,
      isMovingGrid: isMovingGrid ?? this.isMovingGrid,
      isExpanded: isExpanded ?? this.isExpanded,
      activeTool: activeTool ?? this.activeTool,
      selectedSlotIndex: clearSelectedSlot
          ? null
          : (selectedSlotIndex ?? this.selectedSlotIndex),
      selectedOverlayId: clearSelectedOverlay
          ? null
          : (selectedOverlayId ?? this.selectedOverlayId),
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
    );
  }
}

class EditorViewModel extends Notifier<EditorState> {
  static const int _maxHistory = 25;

  @override
  EditorState build() {
    return EditorState(
      project: CollageProject.createNew(),
      isLoading: true,
    );
  }

  Future<void> initialize({
    String? draftId,
    GridLayoutType initialLayout = GridLayoutType.fourSquare,
    FrameStyleId initialFrame = FrameStyleId.none,
    String? initialTitle,
  }) async {
    state = state.copyWith(isLoading: true);
    CollageProject? loaded;
    if (draftId != null && draftId.isNotEmpty) {
      loaded = await ref.read(draftRepositoryProvider).getDraftById(draftId);
    }

    final project = loaded ??
        CollageProject.createNew(
          layoutType: initialLayout,
          title: initialTitle ??
              AppStrings.defaultLayoutTitle(initialLayout.slotCount),
        ).copyWith(frameId: initialFrame);

    state = EditorState(
      project: project,
      isLoading: false,
      activeTool: EditorTool.grid,
    );
  }

  void setTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty || trimmed == state.project.title) return;
    _commitProjectChange(state.project.copyWith(title: trimmed));
  }

  void setActiveTool(EditorTool tool) {
    if (tool == state.activeTool) {
      final nextExpanded = !state.isExpanded;
      state = state.copyWith(
        isExpanded: nextExpanded,
        clearSelectedSlot: nextExpanded,
      );
      return;
    }
    state = state.copyWith(
      activeTool: tool,
      isExpanded: false,
      isMovingGrid: tool == EditorTool.grid ? state.isMovingGrid : false,
    );
  }

  void toggleExpandMode() {
    state = state.copyWith(
      isExpanded: !state.isExpanded,
      clearSelectedSlot: true,
    );
  }

  void setGridShape(GridShapeStyle shape) {
    if (shape == state.project.gridShape) return;
    final targetSlots = shape.isArtistic
        ? shape.fixedSlotCount
        : state.project.layoutType.slotCount;
    _commitProjectChange(
      state.project.withSlotCount(targetSlots).copyWith(gridShape: shape),
    );
  }

  void updateCustomFrame({
    int? color1,
    int? color2,
    int? color3,
    int? gradientCount,
    double? stop1,
    double? stop2,
    double? stop3,
    bool? strokeEnabled,
    int? strokeColor,
    double? strokeWidth,
    FrameStrokeStyle? strokeStyle,
  }) {
    final nextCount =
        (gradientCount ?? state.project.customFrameGradientCount).clamp(2, 3);
    final s1 = (stop1 ?? state.project.customFrameStop1).clamp(0.0, 1.0);
    final s2 = (stop2 ?? state.project.customFrameStop2).clamp(0.0, 1.0);
    final s3 = (stop3 ?? state.project.customFrameStop3).clamp(0.0, 1.0);

    _commitProjectChange(
      state.project.copyWith(
        customFrameColor1: color1,
        customFrameColor2: color2,
        customFrameColor3: color3,
        customFrameGradientCount: nextCount,
        customFrameStop1: s1,
        customFrameStop2: s2,
        customFrameStop3: s3,
        customFrameStrokeEnabled: strokeEnabled,
        customFrameStrokeColor: strokeColor,
        customFrameStrokeWidth: strokeWidth?.clamp(1.0, 14.0),
        customFrameStrokeStyle: strokeStyle,
      ),
      recordUndo: false,
    );
  }

  void updateSelectedOverlayStyle({
    double? opacity,
    bool? behindFrame,
  }) {
    final selected = selectedOverlay;
    if (selected == null) return;
    final clampedOpacity = opacity?.clamp(0.15, 1.0);
    final updated = selected.copyWithStyle(
      opacity: clampedOpacity,
      behindFrame: behindFrame,
    );
    final nextOverlays = [
      for (final item in state.project.overlays)
        if (item.id == selected.id) updated else item,
    ];
    _commitProjectChange(
      state.project.copyWith(overlays: nextOverlays),
      recordUndo: behindFrame != null,
    );
  }

  void toggleMoveGridMode() {
    state = state.copyWith(
      isMovingGrid: !state.isMovingGrid,
      clearSelectedSlot: true,
      clearSelectedOverlay: true,
    );
  }

  void updateGridTransform({
    double? gridScale,
    double? gridOffsetX,
    double? gridOffsetY,
  }) {
    final nextScale = (gridScale ?? state.project.gridScale).clamp(0.45, 1.0);
    // Keep the scaled grid strictly inside the frame bounds at all positions
    final maxOffset = ((1.0 - nextScale) / 2.0).clamp(0.0, 0.45);
    final nextX =
        (gridOffsetX ?? state.project.gridOffsetX).clamp(-maxOffset, maxOffset);
    final nextY =
        (gridOffsetY ?? state.project.gridOffsetY).clamp(-maxOffset, maxOffset);

    _commitProjectChange(
      state.project.copyWith(
        gridScale: nextScale,
        gridOffsetX: nextX,
        gridOffsetY: nextY,
      ),
      recordUndo: false,
    );
  }

  void selectSlot(int? index) {
    if (index == null) {
      state = state.copyWith(clearSelectedSlot: true);
    } else {
      state = state.copyWith(
        selectedSlotIndex: index,
        clearSelectedOverlay: true,
      );
    }
  }

  void _commitProjectChange(
    CollageProject updated, {
    bool recordUndo = true,
  }) {
    final stamped = updated.copyWith(
      updatedAt: DateTime.now(),
      isSavedToGallery: false,
    );

    List<CollageProject> nextUndo = state.undoStack;
    if (recordUndo) {
      nextUndo = [...state.undoStack, state.project];
      if (nextUndo.length > _maxHistory) {
        nextUndo = nextUndo.sublist(nextUndo.length - _maxHistory);
      }
    }

    state = state.copyWith(
      project: stamped,
      undoStack: nextUndo,
      redoStack: recordUndo ? const [] : state.redoStack,
    );
  }

  Future<void> setSlotPhoto(int slotIndex, String sourcePath) async {
    final repo = ref.read(draftRepositoryProvider);
    final durablePath =
        await repo.copyImageToProject(state.project.id, sourcePath);

    final updatedSlots = [
      for (final slot in state.project.slots)
        if (slot.slotIndex == slotIndex)
          slot.copyWith(
            imagePath: durablePath,
            scale: 1.0,
            offsetX: 0.0,
            offsetY: 0.0,
          )
        else
          slot,
    ];

    _commitProjectChange(state.project.copyWith(slots: updatedSlots));
    await persistDraftIfNeeded();
  }

  Future<void> removeSlotPhoto(int slotIndex) async {
    final updatedSlots = [
      for (final slot in state.project.slots)
        if (slot.slotIndex == slotIndex)
          slot.copyWith(
            clearImage: true,
            scale: 1.0,
            offsetX: 0.0,
            offsetY: 0.0,
          )
        else
          slot,
    ];

    _commitProjectChange(state.project.copyWith(slots: updatedSlots));
    await persistDraftIfNeeded();
  }

  void updateSlotTransform(
    int slotIndex, {
    required double scale,
    required double offsetX,
    required double offsetY,
    bool recordUndo = false,
  }) {
    final clampedScale = scale.clamp(0.6, 4.5);
    final updatedSlots = [
      for (final slot in state.project.slots)
        if (slot.slotIndex == slotIndex)
          slot.copyWith(
            scale: clampedScale,
            offsetX: offsetX,
            offsetY: offsetY,
          )
        else
          slot,
    ];

    _commitProjectChange(
      state.project.copyWith(slots: updatedSlots),
      recordUndo: recordUndo,
    );
  }

  void adjustSlotScale(int slotIndex, double delta) {
    if (slotIndex < 0 || slotIndex >= state.project.slots.length) return;
    final slot = state.project.slots[slotIndex];
    updateSlotTransform(
      slotIndex,
      scale: slot.scale + delta,
      offsetX: slot.offsetX,
      offsetY: slot.offsetY,
      recordUndo: true,
    );
  }

  void resetSlotTransform(int slotIndex) {
    updateSlotTransform(
      slotIndex,
      scale: 1.0,
      offsetX: 0.0,
      offsetY: 0.0,
      recordUndo: true,
    );
  }

  /// Swaps two grid photo slots (triggered by long-press drag & drop).
  Future<void> swapSlots(int fromIndex, int toIndex) async {
    if (fromIndex == toIndex) return;
    final slots = state.project.slots;
    if (fromIndex < 0 ||
        fromIndex >= slots.length ||
        toIndex < 0 ||
        toIndex >= slots.length) {
      return;
    }

    final fromSlot = slots[fromIndex];
    final toSlot = slots[toIndex];

    final updatedSlots = [
      for (int i = 0; i < slots.length; i++)
        if (i == fromIndex)
          toSlot.copyWith(slotIndex: fromIndex)
        else if (i == toIndex)
          fromSlot.copyWith(slotIndex: toIndex)
        else
          slots[i],
    ];

    _commitProjectChange(state.project.copyWith(slots: updatedSlots));
    selectSlot(toIndex);
    await persistDraftIfNeeded();
  }

  void changeLayout(GridLayoutType layout) {
    if (layout == state.project.layoutType) return;
    _commitProjectChange(state.project.withLayout(layout));
  }

  void setSpacing(double spacing) {
    _commitProjectChange(
      state.project.copyWith(spacing: spacing),
      recordUndo: false,
    );
  }

  void setCornerRadius(double radius) {
    _commitProjectChange(
      state.project.copyWith(cornerRadius: radius),
      recordUndo: false,
    );
  }

  void setAspectRatio(double aspectRatio) {
    if (aspectRatio == state.project.aspectRatio) return;
    _commitProjectChange(state.project.copyWith(aspectRatio: aspectRatio));
  }

  /// Updates resizable grid divider proportions interactively.
  void updateGridSplits({
    double? splitX,
    double? splitY,
    double? splitX2,
  }) {
    final isSix = state.project.layoutType == GridLayoutType.sixGrid;
    var nextX = splitX ?? state.project.splitX;
    var nextY = (splitY ?? state.project.splitY).clamp(0.2, 0.8);
    var nextX2 = splitX2 ?? state.project.splitX2;

    if (isSix) {
      nextX = nextX.clamp(0.15, nextX2 - 0.15);
      nextX2 = nextX2.clamp(nextX + 0.15, 0.85);
    } else {
      nextX = nextX.clamp(0.2, 0.8);
    }

    _commitProjectChange(
      state.project.copyWith(
        splitX: nextX,
        splitY: nextY,
        splitX2: nextX2,
      ),
      recordUndo: false,
    );
  }

  void resetGridSplits() {
    final isSix = state.project.layoutType == GridLayoutType.sixGrid;
    _commitProjectChange(
      state.project.copyWith(
        splitX: isSix ? 0.33 : 0.5,
        splitY: 0.5,
        splitX2: 0.67,
        gridScale: 1.0,
        gridOffsetX: 0.0,
        gridOffsetY: 0.0,
      ),
    );
  }

  void setFrame(FrameStyleId frameId) {
    if (frameId == state.project.frameId) return;
    _commitProjectChange(state.project.copyWith(frameId: frameId));
  }

  // --- Overlay operations (Text, Emoji/Icon, Image) ---

  void selectOverlay(String? id) {
    if (id == null) {
      state = state.copyWith(clearSelectedOverlay: true);
    } else {
      state = state.copyWith(
        selectedOverlayId: id,
        clearSelectedSlot: true,
      );
    }
  }

  CanvasOverlay? get selectedOverlay {
    final id = state.selectedOverlayId;
    if (id == null) return null;
    for (final item in state.project.overlays) {
      if (item.id == id) return item;
    }
    return null;
  }

  void addTextOverlay({
    required String text,
    String fontFamily = 'Poppins',
    int colorValue = 0xFF1C1917,
    int? backgroundColorValue = 0xE6FFFFFF,
    double fontSize = 26.0,
    bool isBold = true,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final item = TextOverlayItem(
      id: const Uuid().v4(),
      text: trimmed,
      fontFamily: fontFamily,
      colorValue: colorValue,
      backgroundColorValue: backgroundColorValue,
      fontSize: fontSize,
      isBold: isBold,
    );

    _commitProjectChange(
      state.project.copyWith(
        overlays: [...state.project.overlays, item],
      ),
    );
    selectOverlay(item.id);
  }

  void updateTextOverlay(TextOverlayItem updated) {
    final nextOverlays = [
      for (final item in state.project.overlays)
        if (item.id == updated.id) updated else item,
    ];
    _commitProjectChange(state.project.copyWith(overlays: nextOverlays));
  }

  void addEmojiOverlay(String emoji) {
    final item = EmojiOverlayItem(
      id: const Uuid().v4(),
      emoji: emoji,
      size: 52.0,
    );
    _commitProjectChange(
      state.project.copyWith(
        overlays: [...state.project.overlays, item],
      ),
    );
    selectOverlay(item.id);
  }

  void addIconOverlay(
    int iconCodePoint, {
    int colorValue = 0xFF0F766E,
  }) {
    final item = EmojiOverlayItem(
      id: const Uuid().v4(),
      iconCodePoint: iconCodePoint,
      colorValue: colorValue,
      size: 52.0,
    );
    _commitProjectChange(
      state.project.copyWith(
        overlays: [...state.project.overlays, item],
      ),
    );
    selectOverlay(item.id);
  }

  /// Updates the color of the currently selected icon overlay live on canvas.
  void updateSelectedIconColor(int colorValue) {
    final selected = selectedOverlay;
    if (selected is! EmojiOverlayItem || !selected.isIcon) return;
    if (selected.colorValue == colorValue) return;

    final nextOverlays = [
      for (final item in state.project.overlays)
        if (item.id == selected.id)
          selected.copyWith(colorValue: colorValue)
        else
          item,
    ];
    _commitProjectChange(state.project.copyWith(overlays: nextOverlays));
  }

  Future<void> addImageOverlay(String sourcePath) async {
    final repo = ref.read(draftRepositoryProvider);
    final durablePath =
        await repo.copyImageToProject(state.project.id, sourcePath);

    final item = ImageOverlayItem(
      id: const Uuid().v4(),
      imagePath: durablePath,
    );
    _commitProjectChange(
      state.project.copyWith(
        overlays: [...state.project.overlays, item],
      ),
    );
    selectOverlay(item.id);
    await persistDraftIfNeeded();
  }

  void updateOverlayTransform(
    String id, {
    required double x,
    required double y,
    required double scale,
    required double rotation,
    bool recordUndo = false,
  }) {
    // Allow dragging partially outside the collage canvas (clipped when deselected)
    final clampedX = x.clamp(-0.35, 1.35);
    final clampedY = y.clamp(-0.35, 1.35);
    final clampedScale = scale.clamp(0.4, 3.5);

    final nextOverlays = [
      for (final item in state.project.overlays)
        if (item.id == id)
          item.copyWithTransform(
            x: clampedX,
            y: clampedY,
            scale: clampedScale,
            rotation: rotation,
          )
        else
          item,
    ];

    _commitProjectChange(
      state.project.copyWith(overlays: nextOverlays),
      recordUndo: recordUndo,
    );
  }

  void adjustSelectedOverlayScale(double delta) {
    final item = selectedOverlay;
    if (item == null) return;
    updateOverlayTransform(
      item.id,
      x: item.x,
      y: item.y,
      scale: item.scale + delta,
      rotation: item.rotation,
      recordUndo: true,
    );
  }

  void adjustSelectedOverlayRotation(double deltaRadians) {
    final item = selectedOverlay;
    if (item == null) return;
    updateOverlayTransform(
      item.id,
      x: item.x,
      y: item.y,
      scale: item.scale,
      rotation: item.rotation + deltaRadians,
      recordUndo: true,
    );
  }

  void removeOverlay(String id) {
    final nextOverlays =
        state.project.overlays.where((o) => o.id != id).toList();
    _commitProjectChange(state.project.copyWith(overlays: nextOverlays));
    if (state.selectedOverlayId == id) {
      state = state.copyWith(clearSelectedOverlay: true);
    }
  }

  void undo() {
    if (!state.canUndo) return;
    final previous = state.undoStack.last;
    final remainingUndo =
        state.undoStack.sublist(0, state.undoStack.length - 1);
    final nextRedo = [...state.redoStack, state.project];

    state = state.copyWith(
      project: previous,
      undoStack: remainingUndo,
      redoStack: nextRedo,
    );
  }

  void redo() {
    if (!state.canRedo) return;
    final next = state.redoStack.last;
    final remainingRedo =
        state.redoStack.sublist(0, state.redoStack.length - 1);
    final nextUndo = [...state.undoStack, state.project];

    state = state.copyWith(
      project: next,
      undoStack: nextUndo,
      redoStack: remainingRedo,
    );
  }

  void setExportMode(bool value) {
    state = state.copyWith(
      isExportMode: value,
      clearSelectedSlot: value,
      clearSelectedOverlay: value,
    );
  }

  void setSaving(bool value) {
    state = state.copyWith(isSaving: value);
  }

  /// Marks the project as saved to the device gallery and updates its
  /// thumbnail & history record.
  Future<void> markSavedToGallery({Uint8List? thumbnailBytes}) async {
    final repo = ref.read(draftRepositoryProvider);
    String? thumbPath = state.project.thumbnailPath;
    if (thumbnailBytes != null) {
      thumbPath = await repo.saveProjectThumbnail(
        state.project.id,
        thumbnailBytes,
      );
    }

    final savedProject = state.project.copyWith(
      isSavedToGallery: true,
      thumbnailPath: thumbPath,
      updatedAt: DateTime.now(),
    );
    state = state.copyWith(project: savedProject);
    await repo.saveDraft(savedProject);
  }

  /// Saves current state to DraftRepository if the user has made edits.
  /// Preserves unsaved state so user can resume from the exact last edit.
  Future<void> persistDraftIfNeeded({Uint8List? thumbnailBytes}) async {
    if (!state.project.hasContent) return;
    final repo = ref.read(draftRepositoryProvider);

    String? thumbPath = state.project.thumbnailPath;
    if (thumbnailBytes != null) {
      thumbPath = await repo.saveProjectThumbnail(
        state.project.id,
        thumbnailBytes,
      );
    }

    final draftToSave = state.project.copyWith(
      thumbnailPath: thumbPath,
      updatedAt: DateTime.now(),
    );
    state = state.copyWith(project: draftToSave);
    await repo.saveDraft(draftToSave);
  }
}

final editorViewModelProvider =
    NotifierProvider.autoDispose<EditorViewModel, EditorState>(
  EditorViewModel.new,
);
