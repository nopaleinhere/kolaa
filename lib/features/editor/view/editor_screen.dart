import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/core/widgets/kolaa_confirm_dialog.dart';
import 'package:kolaa/features/editor/data/collage_export_service.dart';
import 'package:kolaa/features/editor/data/models/canvas_overlay.dart';
import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/editor/data/models/grid_layout_type.dart';
import 'package:kolaa/features/editor/view/widgets/collage_frame_container.dart';
import 'package:kolaa/features/editor/view/widgets/collage_grid_canvas.dart';
import 'package:kolaa/features/editor/view/widgets/collage_overlay_layer.dart';
import 'package:kolaa/features/editor/view/widgets/collage_preview_dialog.dart';
import 'package:kolaa/features/editor/view/widgets/editor_app_bar.dart';
import 'package:kolaa/features/editor/view/widgets/editor_bottom_deck.dart';
import 'package:kolaa/features/editor/view/widgets/emoji_tool_panel.dart';
import 'package:kolaa/features/editor/view/widgets/export_success_dialog.dart';
import 'package:kolaa/features/editor/view/widgets/frame_tool_panel.dart';
import 'package:kolaa/features/editor/view/widgets/grid_tool_panel.dart';
import 'package:kolaa/features/editor/view/widgets/image_overlay_tool_panel.dart';
import 'package:kolaa/features/editor/view/widgets/movable_grid_wrapper.dart';
import 'package:kolaa/features/editor/view/widgets/photo_slot_action_sheet.dart';
import 'package:kolaa/features/editor/view/widgets/text_editor_dialog.dart';
import 'package:kolaa/features/editor/view/widgets/text_tool_panel.dart';
import 'package:kolaa/features/editor/view_model/editor_view_model.dart';

class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({
    super.key,
    this.draftId,
    this.initialLayout = GridLayoutType.fourSquare,
    this.initialFrame = FrameStyleId.none,
    this.initialTitle,
  });

  final String? draftId;
  final GridLayoutType initialLayout;
  final FrameStyleId initialFrame;
  final String? initialTitle;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final ImagePicker _picker = ImagePicker();
  final GlobalKey _canvasBoundaryKey = GlobalKey();
  final TextEditingController _titleController = TextEditingController();
  final FocusNode _titleFocusNode = FocusNode();
  bool _isExiting = false;
  bool _isEditingTitle = false;
  bool _isPreviewing = false;

  @override
  void initState() {
    super.initState();
    _titleFocusNode.addListener(_onTitleFocusChanged);
    Future.microtask(() {
      ref.read(editorViewModelProvider.notifier).initialize(
            draftId: widget.draftId,
            initialLayout: widget.initialLayout,
            initialFrame: widget.initialFrame,
            initialTitle: widget.initialTitle,
          );
    });
  }

  @override
  void dispose() {
    _titleFocusNode.removeListener(_onTitleFocusChanged);
    _titleFocusNode.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _onTitleFocusChanged() {
    if (!_titleFocusNode.hasFocus && _isEditingTitle) {
      _commitTitleEdit();
    }
  }

  void _startEditingTitle(String currentTitle) {
    _titleController.text = currentTitle;
    _titleController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: currentTitle.length,
    );
    setState(() => _isEditingTitle = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _titleFocusNode.requestFocus();
    });
  }

  void _commitTitleEdit() {
    final nextTitle = _titleController.text.trim();
    if (nextTitle.isNotEmpty) {
      ref.read(editorViewModelProvider.notifier).setTitle(nextTitle);
    }
    if (mounted) {
      setState(() => _isEditingTitle = false);
    }
  }

  Future<Uint8List?> _captureCanvas({required double pixelRatio}) async {
    final vm = ref.read(editorViewModelProvider.notifier);
    vm.setExportMode(true);
    WidgetsBinding.instance.scheduleFrame();
    await WidgetsBinding.instance.endOfFrame;
    try {
      return await ref.read(collageExportServiceProvider).capturePng(
            _canvasBoundaryKey,
            pixelRatio: pixelRatio,
          );
    } catch (_) {
      return null;
    } finally {
      if (mounted) {
        vm.setExportMode(false);
      }
    }
  }

  Future<void> _handleExit() async {
    if (_isExiting) return;
    if (_isEditingTitle) {
      _commitTitleEdit();
    }

    final current = ref.read(editorViewModelProvider).project;
    final confirmed = await KolaaConfirmDialog.show(
      context,
      icon: Icons.exit_to_app_rounded,
      title: AppStrings.exitEditorTitle,
      message: current.hasContent
          ? AppStrings.exitEditorMessageWithContent
          : AppStrings.exitEditorMessageEmpty,
      cancelLabel: AppStrings.cancel,
      confirmLabel: AppStrings.exitEditorConfirm,
    );

    if (!confirmed || !mounted) return;
    _isExiting = true;

    Uint8List? thumbBytes;
    if (current.hasContent) {
      thumbBytes = await _captureCanvas(pixelRatio: 1.5);
    }

    await ref
        .read(editorViewModelProvider.notifier)
        .persistDraftIfNeeded(thumbnailBytes: thumbBytes);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleSlotTap(int slotIndex) async {
    final currentState = ref.read(editorViewModelProvider);
    final wasAlreadySelected = currentState.selectedSlotIndex == slotIndex;
    final vm = ref.read(editorViewModelProvider.notifier);
    vm.selectSlot(slotIndex);

    final project = currentState.project;
    final hasPhoto = slotIndex < project.slots.length &&
        project.slots[slotIndex].hasPhoto;

    // First tap on a filled slot selects it (revealing blue grid dividers)
    // without blocking the canvas; tapping the selected slot again opens actions.
    if (hasPhoto && !wasAlreadySelected) {
      return;
    }

    final action = await PhotoSlotActionSheet.show(
      context,
      hasExistingPhoto: hasPhoto,
    );
    if (action == null || !mounted) return;

    switch (action) {
      case PhotoSlotAction.pickGallery:
        final picked = await _picker.pickImage(source: ImageSource.gallery);
        if (picked != null && mounted) {
          await vm.setSlotPhoto(slotIndex, picked.path);
        }
      case PhotoSlotAction.pickCamera:
        final picked = await _picker.pickImage(source: ImageSource.camera);
        if (picked != null && mounted) {
          await vm.setSlotPhoto(slotIndex, picked.path);
        }
      case PhotoSlotAction.zoomIn:
        vm.adjustSlotScale(slotIndex, 0.25);
      case PhotoSlotAction.zoomOut:
        vm.adjustSlotScale(slotIndex, -0.25);
      case PhotoSlotAction.resetPosition:
        vm.resetSlotTransform(slotIndex);
      case PhotoSlotAction.removePhoto:
        await vm.removeSlotPhoto(slotIndex);
    }
  }

  Future<void> _handleAddText() async {
    final result = await TextEditorSheet.show(context);
    if (result == null || !mounted) return;

    ref.read(editorViewModelProvider.notifier).addTextOverlay(
          text: result.text,
          fontFamily: result.fontFamily,
          colorValue: result.colorValue,
          backgroundColorValue: result.backgroundColorValue,
        );
  }

  Future<void> _handleEditText(TextOverlayItem existing) async {
    final result = await TextEditorSheet.show(context, existing: existing);
    if (result == null || !mounted) return;

    ref.read(editorViewModelProvider.notifier).updateTextOverlay(
          existing.copyWith(
            text: result.text,
            fontFamily: result.fontFamily,
            colorValue: result.colorValue,
            backgroundColorValue: result.backgroundColorValue,
            clearBackgroundColor: result.backgroundColorValue == null,
          ),
        );
  }

  Future<void> _handleAddImageOverlay(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked == null || !mounted) return;
    await ref.read(editorViewModelProvider.notifier).addImageOverlay(
          picked.path,
        );
  }

  void _handleSelectOverlay(String? id) {
    final vm = ref.read(editorViewModelProvider.notifier);
    vm.selectOverlay(id);
    if (id == null) return;

    final selected = vm.selectedOverlay;
    if (selected is TextOverlayItem) {
      vm.setActiveTool(EditorTool.text);
    } else if (selected is EmojiOverlayItem) {
      vm.setActiveTool(EditorTool.emoji);
    } else if (selected is ImageOverlayItem) {
      vm.setActiveTool(EditorTool.image);
    }
  }

  Future<void> _handlePreviewTap() async {
    final vm = ref.read(editorViewModelProvider.notifier);
    vm.selectOverlay(null);
    vm.selectSlot(null);

    final project = ref.read(editorViewModelProvider).project;
    final frameStyle = FrameStyle.byId(project.frameId);

    setState(() => _isPreviewing = true);
    try {
      await CollagePreviewDialog.show(
        context,
        project: project,
        frameStyle: frameStyle,
      );
    } finally {
      if (mounted) {
        setState(() => _isPreviewing = false);
      }
    }
  }

  Future<void> _handleSaveTap() async {
    final vm = ref.read(editorViewModelProvider.notifier);
    if (ref.read(editorViewModelProvider).isSaving) return;

    vm.setSaving(true);
    try {
      final exportBytes = await _captureCanvas(pixelRatio: 3.0);
      if (exportBytes == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                AppStrings.exportCaptureError,
                style: TextStyle(fontSize: 15),
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      final projectTitle = ref.read(editorViewModelProvider).project.title;
      final exportResult = await ref
          .read(collageExportServiceProvider)
          .saveToGallery(exportBytes, title: projectTitle);

      if (!mounted) return;
      if (!exportResult.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              exportResult.errorMessage ?? AppStrings.exportGalleryGenericError,
              style: const TextStyle(fontSize: 15),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      await vm.markSavedToGallery(thumbnailBytes: exportBytes);
      if (mounted) {
        vm.setSaving(false);
      }

      if (!mounted) return;
      final action = await ExportSuccessDialog.show(context);
      if (action == ExportSuccessAction.goHome && mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted && ref.read(editorViewModelProvider).isSaving) {
        vm.setSaving(false);
      }
    }
  }

  Future<void> _handleShareTap() async {
    final vm = ref.read(editorViewModelProvider.notifier);
    if (ref.read(editorViewModelProvider).isSaving) return;

    vm.setSaving(true);
    try {
      final exportBytes = await _captureCanvas(pixelRatio: 3.0);
      if (exportBytes == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(AppStrings.sharePrepareError),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      final projectTitle = ref.read(editorViewModelProvider).project.title;
      final shareResult = await ref
          .read(collageExportServiceProvider)
          .shareImage(exportBytes, title: projectTitle);

      if (!mounted) return;
      if (!shareResult.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              shareResult.errorMessage ?? AppStrings.shareGenericError,
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted && ref.read(editorViewModelProvider).isSaving) {
        vm.setSaving(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final editorState = ref.watch(editorViewModelProvider);
    final vm = ref.read(editorViewModelProvider.notifier);
    final project = editorState.project;
    final frameStyle = FrameStyle.byId(project.frameId);
    final useTransparentFrameBg = frameStyle.id == FrameStyleId.none &&
        !project.gridShape.isArtistic &&
        project.spacing <= 0.5 &&
        project.cornerRadius > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.surface,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _handleExit();
          }
        },
        child: Scaffold(
        backgroundColor: AppColors.background,
        extendBodyBehindAppBar: true,
        appBar: EditorAppBar(
          title: project.title,
          isExpanded: editorState.isExpanded,
          isSaving: editorState.isSaving,
          isEditingTitle: _isEditingTitle,
          titleController: _titleController,
          titleFocusNode: _titleFocusNode,
          onExit: _handleExit,
          onStartEditTitle: () => _startEditingTitle(project.title),
          onCommitTitle: _commitTitleEdit,
          onSave: _handleSaveTap,
          onShare: _handleShareTap,
        ),
        body: editorState.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Stack(
                fit: StackFit.expand,
                children: [
                  // Full-bleed interactive canvas stage (pinch to zoom/pan freely)
                  Positioned.fill(
                    child: Visibility(
                      visible: !_isPreviewing,
                      maintainState: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () {
                          vm.selectOverlay(null);
                          vm.selectSlot(null);
                        },
                        child: InteractiveViewer(
                          minScale: 0.6,
                          maxScale: 4.0,
                          panEnabled: !editorState.isMovingGrid,
                          scaleEnabled: !editorState.isMovingGrid,
                          boundaryMargin: const EdgeInsets.all(220),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final topSafe =
                                  MediaQuery.of(context).padding.top + 66.0;
                              const bottomReserve = 270.0;
                              const sidePad = 20.0;

                              final availW =
                                  (constraints.maxWidth - sidePad * 2)
                                      .clamp(1.0, double.infinity);
                              final availH = (constraints.maxHeight -
                                      topSafe -
                                      bottomReserve)
                                  .clamp(140.0, double.infinity);

                              double cW = availW;
                              double cH = cW / project.aspectRatio;
                              if (cH > availH) {
                                cH = availH;
                                cW = cH * project.aspectRatio;
                              }

                              final collageRect = Rect.fromLTWH(
                                (constraints.maxWidth - cW) / 2,
                                topSafe + (availH - cH) / 2,
                                cW,
                                cH,
                              );

                              final selectedId = editorState.selectedOverlayId;
                              final showFloatingSelected =
                                  !editorState.isExportMode &&
                                      selectedId != null;

                              final behindOverlays = project.overlays
                                  .where(
                                    (o) =>
                                        o.behindFrame &&
                                        !(showFloatingSelected &&
                                            o.id == selectedId),
                                  )
                                  .toList();

                              final frontOverlays = project.overlays
                                  .where(
                                    (o) =>
                                        !o.behindFrame &&
                                        !(showFloatingSelected &&
                                            o.id == selectedId),
                                  )
                                  .toList();

                              final floatingOverlays = showFloatingSelected
                                  ? project.overlays
                                      .where((o) => o.id == selectedId)
                                      .toList()
                                  : const <CanvasOverlay>[];

                              return Stack(
                                fit: StackFit.expand,
                                clipBehavior: Clip.none,
                                children: [
                                  // Layer 1: Collage + Clipped finalized overlays
                                  Positioned.fromRect(
                                    rect: collageRect,
                                    child: RepaintBoundary(
                                      key: _canvasBoundaryKey,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          frameStyle.cornerRadius,
                                        ),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            CollageFrameContainer(
                                              frameStyle: frameStyle,
                                              transparentBackground:
                                                  useTransparentFrameBg,
                                              customColor1:
                                                  project.customFrameColor1,
                                              customColor2:
                                                  project.customFrameColor2,
                                              customColor3:
                                                  project.customFrameColor3,
                                              customGradientCount: project
                                                  .customFrameGradientCount,
                                              customStop1:
                                                  project.customFrameStop1,
                                              customStop2:
                                                  project.customFrameStop2,
                                              customStop3:
                                                  project.customFrameStop3,
                                              customStrokeEnabled: project
                                                  .customFrameStrokeEnabled,
                                              customStrokeColor: project
                                                  .customFrameStrokeColor,
                                              customStrokeWidth: project
                                                  .customFrameStrokeWidth,
                                              customStrokeStyle: project
                                                  .customFrameStrokeStyle,
                                              behindFrameOverlays:
                                                  behindOverlays.isNotEmpty
                                                      ? CollageOverlayLayer(
                                                          overlays:
                                                              behindOverlays,
                                                          selectedOverlayId:
                                                              editorState
                                                                  .selectedOverlayId,
                                                          isExportMode:
                                                              editorState
                                                                  .isExportMode,
                                                          onSelectOverlay:
                                                              _handleSelectOverlay,
                                                          onTransformOverlay: (
                                                            id,
                                                            x,
                                                            y,
                                                            scale,
                                                            rotation,
                                                          ) {
                                                            vm.updateOverlayTransform(
                                                              id,
                                                              x: x,
                                                              y: y,
                                                              scale: scale,
                                                              rotation:
                                                                  rotation,
                                                            );
                                                          },
                                                          onRemoveOverlay:
                                                              vm.removeOverlay,
                                                          onEditTextOverlay:
                                                              _handleEditText,
                                                        )
                                                      : null,
                                              child: MovableGridWrapper(
                                                gridScale: project.gridScale,
                                                gridOffsetX:
                                                    project.gridOffsetX,
                                                gridOffsetY:
                                                    project.gridOffsetY,
                                                isMovingGrid:
                                                    !editorState.isExportMode &&
                                                        editorState
                                                            .isMovingGrid,
                                                onTransform: (scale, dx, dy) {
                                                  vm.updateGridTransform(
                                                    gridScale: scale,
                                                    gridOffsetX: dx,
                                                    gridOffsetY: dy,
                                                  );
                                                },
                                                child: CollageGridCanvas(
                                                  project: project,
                                                  selectedSlotIndex: editorState
                                                      .selectedSlotIndex,
                                                  hasFrameShadow:
                                                      frameStyle.id !=
                                                          FrameStyleId.none,
                                                  isExportMode:
                                                      editorState.isExportMode,
                                                  onSlotTap: _handleSlotTap,
                                                  onSlotTransform:
                                                      (index, scale, dx, dy) {
                                                    vm.updateSlotTransform(
                                                      index,
                                                      scale: scale,
                                                      offsetX: dx,
                                                      offsetY: dy,
                                                    );
                                                  },
                                                  onSwapSlots: vm.swapSlots,
                                                  onUpdateSplits:
                                                      vm.updateGridSplits,
                                                ),
                                              ),
                                            ),
                                            CollageOverlayLayer(
                                              overlays: frontOverlays,
                                              selectedOverlayId:
                                                  editorState.selectedOverlayId,
                                              isExportMode:
                                                  editorState.isExportMode,
                                              onSelectOverlay:
                                                  _handleSelectOverlay,
                                              onTransformOverlay:
                                                  (id, x, y, scale, rotation) {
                                                vm.updateOverlayTransform(
                                                  id,
                                                  x: x,
                                                  y: y,
                                                  scale: scale,
                                                  rotation: rotation,
                                                );
                                              },
                                              onRemoveOverlay: vm.removeOverlay,
                                              onEditTextOverlay:
                                                  _handleEditText,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Layer 2: Active selected overlay rendered UNCLIPPED
                                  if (floatingOverlays.isNotEmpty)
                                    CollageOverlayLayer(
                                      overlays: floatingOverlays,
                                      selectedOverlayId:
                                          editorState.selectedOverlayId,
                                      collageRect: collageRect,
                                      isExportMode: false,
                                      onSelectOverlay: _handleSelectOverlay,
                                      onTransformOverlay:
                                          (id, x, y, scale, rotation) {
                                        vm.updateOverlayTransform(
                                          id,
                                          x: x,
                                          y: y,
                                          scale: scale,
                                          rotation: rotation,
                                        );
                                      },
                                      onRemoveOverlay: vm.removeOverlay,
                                      onEditTextOverlay: _handleEditText,
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Floating semi-transparent bottom controls deck
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: EditorBottomDeck(
                      activeTool: editorState.activeTool,
                      isExpanded: editorState.isExpanded,
                      canUndo: editorState.canUndo,
                      canRedo: editorState.canRedo,
                      onUndo: vm.undo,
                      onRedo: vm.redo,
                      onPreview: _handlePreviewTap,
                      onSelectTool: vm.setActiveTool,
                      toolPanel: _buildToolPanel(editorState, vm),
                    ),
                  ),
                ],
              ),
        ),
      ),
    );
  }

  Widget _buildToolPanel(EditorState editorState, EditorViewModel vm) {
    final selected = vm.selectedOverlay;
    final allTexts = editorState.project.overlays
        .whereType<TextOverlayItem>()
        .toList();
    final allEmojis = editorState.project.overlays
        .whereType<EmojiOverlayItem>()
        .toList();
    final allImages = editorState.project.overlays
        .whereType<ImageOverlayItem>()
        .toList();

    return switch (editorState.activeTool) {
      EditorTool.grid => GridToolPanel(
          project: editorState.project,
          isMovingGrid: editorState.isMovingGrid,
          onToggleMoveGrid: vm.toggleMoveGridMode,
          onGridScaleChanged: (s) => vm.updateGridTransform(gridScale: s),
          onGridShapeChanged: vm.setGridShape,
          onLayoutChanged: vm.changeLayout,
          onAspectRatioChanged: vm.setAspectRatio,
          onSpacingChanged: vm.setSpacing,
          onCornerRadiusChanged: vm.setCornerRadius,
          onResetSplits: vm.resetGridSplits,
        ),
      EditorTool.frame => FrameToolPanel(
          project: editorState.project,
          onFrameSelected: vm.setFrame,
          onUpdateCustomFrame: vm.updateCustomFrame,
        ),
      EditorTool.text => TextToolPanel(
          allTexts: allTexts,
          selectedText: selected is TextOverlayItem ? selected : null,
          onSelectText: _handleSelectOverlay,
          onAddText: _handleAddText,
          onEditSelected: () {
            if (selected is TextOverlayItem) {
              _handleEditText(selected);
            }
          },
          onOpacityChanged: (v) => vm.updateSelectedOverlayStyle(opacity: v),
          onBehindFrameChanged: (b) =>
              vm.updateSelectedOverlayStyle(behindFrame: b),
        ),
      EditorTool.emoji => EmojiToolPanel(
          allEmojis: allEmojis,
          selectedEmoji: selected is EmojiOverlayItem ? selected : null,
          onSelectEmoji: _handleSelectOverlay,
          onAddEmoji: vm.addEmojiOverlay,
          onAddIcon: (codePoint, colorVal) =>
              vm.addIconOverlay(codePoint, colorValue: colorVal),
          onIconColorChanged: vm.updateSelectedIconColor,
          onOpacityChanged: (v) => vm.updateSelectedOverlayStyle(opacity: v),
          onBehindFrameChanged: (b) =>
              vm.updateSelectedOverlayStyle(behindFrame: b),
        ),
      EditorTool.image => ImageOverlayToolPanel(
          allImages: allImages,
          selectedImage: selected is ImageOverlayItem ? selected : null,
          onSelectImage: _handleSelectOverlay,
          onPickGallery: () => _handleAddImageOverlay(ImageSource.gallery),
          onPickCamera: () => _handleAddImageOverlay(ImageSource.camera),
          onOpacityChanged: (v) => vm.updateSelectedOverlayStyle(opacity: v),
          onBehindFrameChanged: (b) =>
              vm.updateSelectedOverlayStyle(behindFrame: b),
        ),
    };
  }
}
