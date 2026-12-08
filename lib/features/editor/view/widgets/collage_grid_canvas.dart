import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/editor/data/models/grid_layout_type.dart';
import 'package:kolaa/features/editor/data/models/grid_photo_slot.dart';
import 'package:kolaa/features/editor/view/widgets/artistic_grid_paths.dart';

/// Interactive photo grid canvas supporting both:
/// 1. Standard adjustable rectangular grids (2, 3, 4, 6 photos with draggable
///    dividers, spacing, and corner radius), and
/// 2. 10 fixed, aesthetic geometric collage compositions (Kipas, Diagonal,
///    Silang X, Berlian, Panah V, Lingkaran, 3 Lengkung, Sarang Lebah, Hati, Miring).
class CollageGridCanvas extends StatelessWidget {
  const CollageGridCanvas({
    super.key,
    required this.project,
    required this.selectedSlotIndex,
    required this.onSlotTap,
    required this.onSlotTransform,
    required this.onSwapSlots,
    required this.onUpdateSplits,
    this.hasFrameShadow = false,
    this.isExportMode = false,
  });

  final CollageProject project;
  final int? selectedSlotIndex;
  final ValueChanged<int> onSlotTap;
  final void Function(
    int slotIndex,
    double scale,
    double offsetX,
    double offsetY,
  ) onSlotTransform;
  final void Function(int fromIndex, int toIndex) onSwapSlots;
  final void Function({double? splitX, double? splitY, double? splitX2})
      onUpdateSplits;
  final bool hasFrameShadow;
  final bool isExportMode;

  @override
  Widget build(BuildContext context) {
    // Fixed artistic geometric compositions (no manual spacing/dividers)
    if (project.gridShape.isArtistic) {
      return Padding(
        padding: const EdgeInsets.all(6),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(
              constraints.maxWidth.clamp(1.0, double.infinity),
              constraints.maxHeight.clamp(1.0, double.infinity),
            );
            final specs = ArtisticGridPaths.buildSlots(project.gridShape, size);
            return Stack(
              fit: StackFit.expand,
              children: [
                for (int i = 0; i < specs.length; i++)
                  Positioned.fill(
                    child: _ArtisticPhotoSlot(
                      slot: i < project.slots.length
                          ? project.slots[i]
                          : GridPhotoSlot(slotIndex: i),
                      spec: specs[i],
                      hasFrameShadow: hasFrameShadow,
                      isSelected: !isExportMode && selectedSlotIndex == i,
                      isExportMode: isExportMode,
                      onTap: () => onSlotTap(i),
                      onTransform: (scale, dx, dy) =>
                          onSlotTransform(i, scale, dx, dy),
                      onAcceptSwap: (fromIndex) => onSwapSlots(fromIndex, i),
                    ),
                  ),
              ],
            );
          },
        ),
      );
    }

    // Standard adjustable rectangular grid
    final gap = project.spacing;
    final isFlush = gap <= 0.5;
    return Padding(
      padding: EdgeInsets.all(gap),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalW = constraints.maxWidth.clamp(1.0, double.infinity);
          final totalH = constraints.maxHeight.clamp(1.0, double.infinity);

          Widget slotWidget(int index, {int flex = 1000}) {
            final slot = index < project.slots.length
                ? project.slots[index]
                : GridPhotoSlot(slotIndex: index);

            return Expanded(
              flex: flex.clamp(100, 9000),
              child: _PhotoSlotTile(
                slot: slot,
                // When spacing is flush (0), round the unified outer grid block
                // instead of individual inner cell corners.
                cornerRadius: isFlush ? 0.0 : project.cornerRadius,
                hasFrameShadow: !isFlush && hasFrameShadow,
                isSelected: !isExportMode && selectedSlotIndex == index,
                isExportMode: isExportMode,
                onTap: () => onSlotTap(index),
                onTransform: (scale, dx, dy) =>
                    onSlotTransform(index, scale, dx, dy),
                onAcceptSwap: (fromIndex) => onSwapSlots(fromIndex, index),
              ),
            );
          }

          Widget vGap() => SizedBox(width: gap);
          Widget hGap() => SizedBox(height: gap);

          final fx1 = (project.splitX * 1000).round();
          final fxRest = ((1 - project.splitX) * 1000).round();
          final fy1 = (project.splitY * 1000).round();
          final fyRest = ((1 - project.splitY) * 1000).round();

          late final Widget gridBody;
          final dividerOverlays = <Widget>[];
          const hitExtent = 24.0;
          final showDividers = !isExportMode && selectedSlotIndex != null;
          final maxOverlayX = (totalW - hitExtent).clamp(0.0, double.infinity);
          final maxOverlayY = (totalH - hitExtent).clamp(0.0, double.infinity);

          void addVerticalOverlay({
            required double centerX,
            double top = 0,
            double? bottom = 0,
            required double currentSplit,
            required ValueChanged<double> onChanged,
          }) {
            dividerOverlays.add(
              Positioned(
                left: (centerX - hitExtent / 2).clamp(0.0, maxOverlayX),
                top: top,
                bottom: bottom,
                width: hitExtent,
                child: _GridDividerOverlay(
                  axis: Axis.vertical,
                  onDragDelta: (delta) =>
                      onChanged(currentSplit + delta / totalW),
                ),
              ),
            );
          }

          void addHorizontalOverlay({
            required double centerY,
            double left = 0,
            double? right = 0,
            required double currentSplit,
            required ValueChanged<double> onChanged,
          }) {
            dividerOverlays.add(
              Positioned(
                top: (centerY - hitExtent / 2).clamp(0.0, maxOverlayY),
                left: left,
                right: right,
                height: hitExtent,
                child: _GridDividerOverlay(
                  axis: Axis.horizontal,
                  onDragDelta: (delta) =>
                      onChanged(currentSplit + delta / totalH),
                ),
              ),
            );
          }

          final seamX = (totalW - gap) * project.splitX + gap * 0.5;
          final seamY = (totalH - gap) * project.splitY + gap * 0.5;

          switch (project.layoutType) {
            case GridLayoutType.twoVertical:
              gridBody = Row(
                children: [
                  slotWidget(0, flex: fx1),
                  vGap(),
                  slotWidget(1, flex: fxRest),
                ],
              );
              if (showDividers) {
                addVerticalOverlay(
                  centerX: seamX,
                  currentSplit: project.splitX,
                  onChanged: (v) => onUpdateSplits(splitX: v),
                );
              }
            case GridLayoutType.twoHorizontal:
              gridBody = Column(
                children: [
                  slotWidget(0, flex: fy1),
                  hGap(),
                  slotWidget(1, flex: fyRest),
                ],
              );
              if (showDividers) {
                addHorizontalOverlay(
                  centerY: seamY,
                  currentSplit: project.splitY,
                  onChanged: (v) => onUpdateSplits(splitY: v),
                );
              }
            case GridLayoutType.threeTopOne:
              gridBody = Column(
                children: [
                  slotWidget(0, flex: fy1),
                  hGap(),
                  Expanded(
                    flex: fyRest.clamp(100, 9000),
                    child: Row(
                      children: [
                        slotWidget(1, flex: fx1),
                        vGap(),
                        slotWidget(2, flex: fxRest),
                      ],
                    ),
                  ),
                ],
              );
              if (showDividers) {
                addHorizontalOverlay(
                  centerY: seamY,
                  currentSplit: project.splitY,
                  onChanged: (v) => onUpdateSplits(splitY: v),
                );
                addVerticalOverlay(
                  centerX: seamX,
                  top: (seamY + gap * 0.5).clamp(0.0, totalH),
                  currentSplit: project.splitX,
                  onChanged: (v) => onUpdateSplits(splitX: v),
                );
              }
            case GridLayoutType.threeLeftOne:
              gridBody = Row(
                children: [
                  slotWidget(0, flex: fx1),
                  vGap(),
                  Expanded(
                    flex: fxRest.clamp(100, 9000),
                    child: Column(
                      children: [
                        slotWidget(1, flex: fy1),
                        hGap(),
                        slotWidget(2, flex: fyRest),
                      ],
                    ),
                  ),
                ],
              );
              if (showDividers) {
                addVerticalOverlay(
                  centerX: seamX,
                  currentSplit: project.splitX,
                  onChanged: (v) => onUpdateSplits(splitX: v),
                );
                addHorizontalOverlay(
                  centerY: seamY,
                  left: (seamX + gap * 0.5).clamp(0.0, totalW),
                  currentSplit: project.splitY,
                  onChanged: (v) => onUpdateSplits(splitY: v),
                );
              }
            case GridLayoutType.fourSquare:
              gridBody = Column(
                children: [
                  Expanded(
                    flex: fy1.clamp(100, 9000),
                    child: Row(
                      children: [
                        slotWidget(0, flex: fx1),
                        vGap(),
                        slotWidget(1, flex: fxRest),
                      ],
                    ),
                  ),
                  hGap(),
                  Expanded(
                    flex: fyRest.clamp(100, 9000),
                    child: Row(
                      children: [
                        slotWidget(2, flex: fx1),
                        vGap(),
                        slotWidget(3, flex: fxRest),
                      ],
                    ),
                  ),
                ],
              );
              if (showDividers) {
                addVerticalOverlay(
                  centerX: seamX,
                  currentSplit: project.splitX,
                  onChanged: (v) => onUpdateSplits(splitX: v),
                );
                addHorizontalOverlay(
                  centerY: seamY,
                  currentSplit: project.splitY,
                  onChanged: (v) => onUpdateSplits(splitY: v),
                );
              }
            case GridLayoutType.sixGrid:
              final c1 = (project.splitX * 1000).round();
              final c2 = ((project.splitX2 - project.splitX) * 1000).round();
              final c3 = ((1 - project.splitX2) * 1000).round();
              gridBody = Column(
                children: [
                  Expanded(
                    flex: fy1.clamp(100, 9000),
                    child: Row(
                      children: [
                        slotWidget(0, flex: c1),
                        vGap(),
                        slotWidget(1, flex: c2),
                        vGap(),
                        slotWidget(2, flex: c3),
                      ],
                    ),
                  ),
                  hGap(),
                  Expanded(
                    flex: fyRest.clamp(100, 9000),
                    child: Row(
                      children: [
                        slotWidget(3, flex: c1),
                        vGap(),
                        slotWidget(4, flex: c2),
                        vGap(),
                        slotWidget(5, flex: c3),
                      ],
                    ),
                  ),
                ],
              );
              if (showDividers) {
                final usableW = (totalW - gap * 2).clamp(1.0, double.infinity);
                addVerticalOverlay(
                  centerX: usableW * project.splitX + gap * 0.5,
                  currentSplit: project.splitX,
                  onChanged: (v) => onUpdateSplits(splitX: v),
                );
                addVerticalOverlay(
                  centerX: usableW * project.splitX2 + gap * 1.5,
                  currentSplit: project.splitX2,
                  onChanged: (v) => onUpdateSplits(splitX2: v),
                );
                addHorizontalOverlay(
                  centerY: seamY,
                  currentSplit: project.splitY,
                  onChanged: (v) => onUpdateSplits(splitY: v),
                );
              }
          }

          final boundedGrid = RepaintBoundary(child: gridBody);
          final content = dividerOverlays.isEmpty
              ? boundedGrid
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    boundedGrid,
                    ...dividerOverlays,
                  ],
                );

          if (isFlush) {
            final outerRadius = BorderRadius.circular(project.cornerRadius);
            return Container(
              decoration: hasFrameShadow
                  ? BoxDecoration(
                      borderRadius: outerRadius,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    )
                  : null,
              child: ClipRRect(
                borderRadius: outerRadius,
                child: content,
              ),
            );
          }

          return content;
        },
      ),
    );
  }
}

/// Interactive photo slot clipped to an arbitrary fixed [ArtisticSlotSpec] path.
class _ArtisticPhotoSlot extends StatefulWidget {
  const _ArtisticPhotoSlot({
    required this.slot,
    required this.spec,
    required this.hasFrameShadow,
    required this.isSelected,
    required this.isExportMode,
    required this.onTap,
    required this.onTransform,
    required this.onAcceptSwap,
  });

  final GridPhotoSlot slot;
  final ArtisticSlotSpec spec;
  final bool hasFrameShadow;
  final bool isSelected;
  final bool isExportMode;
  final VoidCallback onTap;
  final void Function(double scale, double offsetX, double offsetY) onTransform;
  final ValueChanged<int> onAcceptSwap;

  @override
  State<_ArtisticPhotoSlot> createState() => _ArtisticPhotoSlotState();
}

class _ArtisticPhotoSlotState extends State<_ArtisticPhotoSlot> {
  double _baseScale = 1.0;
  double _baseOffsetX = 0.0;
  double _baseOffsetY = 0.0;
  Offset _focalStart = Offset.zero;
  bool _hasFile = false;

  @override
  void initState() {
    super.initState();
    _refreshFileExists();
  }

  @override
  void didUpdateWidget(covariant _ArtisticPhotoSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slot.imagePath != widget.slot.imagePath) {
      _refreshFileExists();
    }
  }

  void _refreshFileExists() {
    _hasFile =
        widget.slot.hasPhoto && File(widget.slot.imagePath!).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = _hasFile;
    final path = widget.spec.path;
    final bounds = path.getBounds();

    // ClipPath MUST wrap DragTarget and LongPressDraggable so that hit-testing
    // (taps, drags, and drops) is strictly clipped to this slot's exact shape.
    // Otherwise DragTarget's translucent MetaData would swallow taps on slots underneath.
    return CustomPaint(
      painter: _PathSlotPainter(
        path: path,
        hasShadow: widget.hasFrameShadow,
        hasCutoutRing: widget.spec.hasCutoutRing,
      ),
      foregroundPainter: _PathSlotBorderPainter(
        path: path,
        borderColor: widget.isSelected
            ? AppColors.primary
            : (!hasFile && !widget.isExportMode ? AppColors.border : null),
        borderWidth: widget.isSelected ? 2.2 : 1.0,
      ),
      child: ClipPath(
        clipBehavior: Clip.antiAlias,
        clipper: _FixedPathClipper(path),
        child: Stack(
          children: [
            Positioned.fromRect(
              rect: bounds,
              child: DragTarget<int>(
                onWillAcceptWithDetails: (details) =>
                    !widget.isExportMode &&
                    details.data != widget.slot.slotIndex,
                onAcceptWithDetails: (details) =>
                    widget.onAcceptSwap(details.data),
                builder: (context, candidateData, rejectedData) {
                  final isDropTarget = candidateData.isNotEmpty;
                  final compactBadge =
                      bounds.shortestSide < 88 ? 28.0 : 38.0;

                  final canTransformPhoto =
                      hasFile && widget.isSelected && !widget.isExportMode;
                  final interactiveContent = GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.isExportMode ? null : widget.onTap,
                    onScaleStart: !canTransformPhoto
                        ? null
                        : (details) {
                            _baseScale = widget.slot.scale;
                            _baseOffsetX = widget.slot.offsetX;
                            _baseOffsetY = widget.slot.offsetY;
                            _focalStart = details.focalPoint;
                          },
                    onScaleUpdate: !canTransformPhoto
                        ? null
                        : (details) {
                            final nextScale = (_baseScale * details.scale)
                                .clamp(0.6, 4.5);
                            final delta = details.focalPoint - _focalStart;
                            widget.onTransform(
                              nextScale,
                              _baseOffsetX + delta.dx,
                              _baseOffsetY + delta.dy,
                            );
                          },
                    child: Container(
                      color: isDropTarget
                          ? AppColors.primaryLight
                          : AppColors.surfaceVariant,
                      child: hasFile
                          ? Transform.translate(
                              offset: Offset(
                                widget.slot.offsetX,
                                widget.slot.offsetY,
                              ),
                              child: Transform.scale(
                                scale: widget.slot.scale,
                                child: Image.file(
                                  File(widget.slot.imagePath!),
                                  fit: BoxFit.cover,
                                  width: bounds.width,
                                  height: bounds.height,
                                  cacheWidth: widget.isExportMode ? 2048 : 1080,
                                  gaplessPlayback: true,
                                  filterQuality: FilterQuality.medium,
                                ),
                              ),
                            )
                          : (widget.isExportMode
                              ? const SizedBox.expand()
                              : Stack(
                                  children: [
                                    Positioned(
                                      left: widget.spec.labelCenter.dx -
                                          bounds.left,
                                      top: widget.spec.labelCenter.dy -
                                          bounds.top,
                                      child: FractionalTranslation(
                                        translation: const Offset(-0.5, -0.5),
                                        child: Container(
                                          width: compactBadge,
                                          height: compactBadge,
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.92),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isDropTarget
                                                  ? AppColors.primary
                                                  : AppColors.primary
                                                      .withValues(alpha: 0.35),
                                              width: 1.4,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.08),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            isDropTarget
                                                ? Icons.swap_horiz_rounded
                                                : Icons.add_a_photo_outlined,
                                            size: compactBadge * 0.52,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )),
                    ),
                  );

                  if (!hasFile || widget.isExportMode) {
                    return interactiveContent;
                  }

                  return LongPressDraggable<int>(
                    data: widget.slot.slotIndex,
                    delay: const Duration(milliseconds: 350),
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    feedbackOffset: const Offset(-48, -48),
                    feedback: Material(
                      elevation: 10,
                      borderRadius: BorderRadius.circular(14),
                      clipBehavior: Clip.antiAlias,
                      child: Opacity(
                        opacity: 0.92,
                        child: Image.file(
                          File(widget.slot.imagePath!),
                          width: 96,
                          height: 96,
                          cacheWidth: 256,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.35,
                      child: interactiveContent,
                    ),
                    child: interactiveContent,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FixedPathClipper extends CustomClipper<Path> {
  const _FixedPathClipper(this.path);
  final Path path;

  @override
  Path getClip(Size size) => path;

  @override
  bool shouldReclip(covariant _FixedPathClipper oldClipper) => true;
}

class _PathSlotPainter extends CustomPainter {
  const _PathSlotPainter({
    required this.path,
    required this.hasShadow,
    required this.hasCutoutRing,
  });

  final Path path;
  final bool hasShadow;
  final bool hasCutoutRing;

  @override
  void paint(Canvas canvas, Size size) {
    if (hasShadow || hasCutoutRing) {
      final shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: hasCutoutRing ? 0.18 : 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0);
      canvas.save();
      canvas.translate(0, 3);
      canvas.drawPath(path, shadowPaint);
      canvas.restore();
    }

    if (hasCutoutRing) {
      final ringPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 10.0
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(path, ringPaint);
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant _PathSlotPainter oldDelegate) =>
      oldDelegate.path != path ||
      oldDelegate.hasShadow != hasShadow ||
      oldDelegate.hasCutoutRing != hasCutoutRing;
}

class _PathSlotBorderPainter extends CustomPainter {
  const _PathSlotBorderPainter({
    required this.path,
    this.borderColor,
    this.borderWidth = 1.0,
  });

  final Path path;
  final Color? borderColor;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (borderColor == null) return;
    final strokePaint = Paint()
      ..color = borderColor!
      ..strokeWidth = borderWidth
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(covariant _PathSlotBorderPainter oldDelegate) =>
      oldDelegate.path != path ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.borderWidth != borderWidth;
}

/// Zero-footprint translucent blue divider overlay floating directly over the
/// exact seam between rectangular grid cells so cells stay completely flush
/// when spacing is 0 (matching Preview 1:1) while keeping the divider clearly
/// visible when a grid slot is selected.
class _GridDividerOverlay extends StatelessWidget {
  const _GridDividerOverlay({
    required this.axis,
    required this.onDragDelta,
  });

  final Axis axis;
  final ValueChanged<double> onDragDelta;

  @override
  Widget build(BuildContext context) {
    final isVertical = axis == Axis.vertical;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate:
          isVertical ? (details) => onDragDelta(details.delta.dx) : null,
      onVerticalDragUpdate:
          !isVertical ? (details) => onDragDelta(details.delta.dy) : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Clear semi-transparent blue line directly over the flush seam
          Container(
            width: isVertical ? 2.0 : double.infinity,
            height: isVertical ? double.infinity : 2.0,
            color: AppColors.primary.withValues(alpha: 0.48),
          ),
          // Semi-transparent blue pill handle in the middle for easy dragging
          Container(
            width: isVertical ? 5.0 : 30.0,
            height: isVertical ? 30.0 : 5.0,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.75),
                width: 0.9,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoSlotTile extends StatefulWidget {
  const _PhotoSlotTile({
    required this.slot,
    required this.cornerRadius,
    required this.hasFrameShadow,
    required this.isSelected,
    required this.isExportMode,
    required this.onTap,
    required this.onTransform,
    required this.onAcceptSwap,
  });

  final GridPhotoSlot slot;
  final double cornerRadius;
  final bool hasFrameShadow;
  final bool isSelected;
  final bool isExportMode;
  final VoidCallback onTap;
  final void Function(double scale, double offsetX, double offsetY) onTransform;
  final ValueChanged<int> onAcceptSwap;

  @override
  State<_PhotoSlotTile> createState() => _PhotoSlotTileState();
}

class _PhotoSlotTileState extends State<_PhotoSlotTile> {
  double _baseScale = 1.0;
  double _baseOffsetX = 0.0;
  double _baseOffsetY = 0.0;
  Offset _focalStart = Offset.zero;
  bool _hasFile = false;

  @override
  void initState() {
    super.initState();
    _refreshFileExists();
  }

  @override
  void didUpdateWidget(covariant _PhotoSlotTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slot.imagePath != widget.slot.imagePath) {
      _refreshFileExists();
    }
  }

  void _refreshFileExists() {
    _hasFile =
        widget.slot.hasPhoto && File(widget.slot.imagePath!).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = _hasFile;

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) =>
          !widget.isExportMode && details.data != widget.slot.slotIndex,
      onAcceptWithDetails: (details) => widget.onAcceptSwap(details.data),
      builder: (context, candidateData, rejectedData) {
        final isDropTarget = candidateData.isNotEmpty;

        final canTransformPhoto =
            hasFile && widget.isSelected && !widget.isExportMode;
        final tileContent = GestureDetector(
          behavior: HitTestBehavior.deferToChild,
          onTap: widget.isExportMode ? null : widget.onTap,
          onScaleStart: !canTransformPhoto
              ? null
              : (details) {
                  _baseScale = widget.slot.scale;
                  _baseOffsetX = widget.slot.offsetX;
                  _baseOffsetY = widget.slot.offsetY;
                  _focalStart = details.focalPoint;
                },
          onScaleUpdate: !canTransformPhoto
              ? null
              : (details) {
                  final nextScale = (_baseScale * details.scale).clamp(0.6, 4.5);
                  final delta = details.focalPoint - _focalStart;
                  widget.onTransform(
                    nextScale,
                    _baseOffsetX + delta.dx,
                    _baseOffsetY + delta.dy,
                  );
                },
          child: Container(
            decoration: BoxDecoration(
              color: isDropTarget
                  ? AppColors.primaryLight
                  : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(widget.cornerRadius),
              border: isDropTarget
                  ? Border.all(color: AppColors.primary, width: 2.4)
                  : widget.isSelected
                      ? Border.all(color: AppColors.primary, width: 1.8)
                      : (!hasFile && !widget.isExportMode
                          ? Border.all(color: AppColors.border, width: 0.9)
                          : null),
              boxShadow: widget.hasFrameShadow
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                (widget.cornerRadius - (widget.isSelected ? 1.5 : 0))
                    .clamp(0, 100),
              ),
              child: hasFile
                  ? Container(
                      color: Colors.black.withValues(alpha: 0.04),
                      alignment: Alignment.center,
                      child: Transform.translate(
                        offset: Offset(widget.slot.offsetX, widget.slot.offsetY),
                        child: Transform.scale(
                          scale: widget.slot.scale,
                          child: Image.file(
                            File(widget.slot.imagePath!),
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                            cacheWidth: widget.isExportMode ? 2048 : 1080,
                            gaplessPlayback: true,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                      ),
                    )
                  : (widget.isExportMode
                      ? const SizedBox.expand()
                      : Center(
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isDropTarget
                                        ? Icons.swap_horiz_rounded
                                        : Icons.add_a_photo_outlined,
                                    size: 24,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isDropTarget
                                        ? AppStrings.dropPhotoHere
                                        : AppStrings.addPhotoPlaceholder,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )),
            ),
          ),
        );

        if (!hasFile || widget.isExportMode) {
          return tileContent;
        }

        return LongPressDraggable<int>(
          data: widget.slot.slotIndex,
          delay: const Duration(milliseconds: 350),
          dragAnchorStrategy: pointerDragAnchorStrategy,
          feedbackOffset: const Offset(-48, -48),
          feedback: Material(
            elevation: 10,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: Opacity(
              opacity: 0.92,
              child: Image.file(
                File(widget.slot.imagePath!),
                width: 96,
                height: 96,
                cacheWidth: 256,
                fit: BoxFit.cover,
              ),
            ),
          ),
          childWhenDragging: Opacity(
            opacity: 0.35,
            child: tileContent,
          ),
          child: tileContent,
        );
      },
    );
  }
}
