import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/features/editor/data/font_catalog.dart';
import 'package:kolaa/features/editor/data/icon_catalog.dart';
import 'package:kolaa/features/editor/data/models/canvas_overlay.dart';

/// PicsArt-style interactive overlay layer supporting:
/// - Dashed thin selection border
/// - 1-finger drag on body to move
/// - 2-finger pinch & twist to resize + rotate
/// - Reliable 1-finger corner handles (always inside Stack hit-test bounds!)
///   even after rotation or zoom in/out
class CollageOverlayLayer extends StatelessWidget {
  const CollageOverlayLayer({
    super.key,
    required this.overlays,
    required this.selectedOverlayId,
    required this.onSelectOverlay,
    required this.onTransformOverlay,
    required this.onRemoveOverlay,
    required this.onEditTextOverlay,
    this.collageRect,
    this.isExportMode = false,
  });

  final List<CanvasOverlay> overlays;
  final String? selectedOverlayId;
  final ValueChanged<String?> onSelectOverlay;
  final void Function(
    String id,
    double x,
    double y,
    double scale,
    double rotation,
  ) onTransformOverlay;
  final ValueChanged<String> onRemoveOverlay;
  final ValueChanged<TextOverlayItem> onEditTextOverlay;

  /// When provided, positions overlays relative to [collageRect] inside a
  /// larger workspace Stack so overlays and their corner handles remain
  /// unclipped and fully clickable even when dragged outside the collage.
  final Rect? collageRect;
  final bool isExportMode;

  @override
  Widget build(BuildContext context) {
    if (overlays.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final workspaceSize = Size(constraints.maxWidth, constraints.maxHeight);
        final activeRect = collageRect ?? (Offset.zero & workspaceSize);
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            for (final overlay in overlays)
              _InteractiveOverlayItem(
                key: ValueKey(overlay.id),
                overlay: overlay,
                collageRect: activeRect,
                isSelected: !isExportMode && selectedOverlayId == overlay.id,
                isExportMode: isExportMode,
                onSelect: () => onSelectOverlay(overlay.id),
                onTransform: (x, y, scale, rot) =>
                    onTransformOverlay(overlay.id, x, y, scale, rot),
                onRemove: () => onRemoveOverlay(overlay.id),
                onEditText: overlay is TextOverlayItem
                    ? () => onEditTextOverlay(overlay)
                    : null,
              ),
          ],
        );
      },
    );
  }
}

class _InteractiveOverlayItem extends StatefulWidget {
  const _InteractiveOverlayItem({
    super.key,
    required this.overlay,
    required this.collageRect,
    required this.isSelected,
    required this.isExportMode,
    required this.onSelect,
    required this.onTransform,
    required this.onRemove,
    this.onEditText,
  });

  final CanvasOverlay overlay;
  final Rect collageRect;
  final bool isSelected;
  final bool isExportMode;
  final VoidCallback onSelect;
  final void Function(double x, double y, double scale, double rotation)
      onTransform;
  final VoidCallback onRemove;
  final VoidCallback? onEditText;

  @override
  State<_InteractiveOverlayItem> createState() =>
      _InteractiveOverlayItemState();
}

class _InteractiveOverlayItemState extends State<_InteractiveOverlayItem> {
  final GlobalKey _stackKey = GlobalKey();

  // Body drag / 2-finger pinch-rotate state
  double _baseX = 0.5;
  double _baseY = 0.5;
  double _baseScale = 1.0;
  double _baseRotation = 0.0;
  Offset _focalStart = Offset.zero;

  // PicsArt corner resize+rotate handle state
  Offset _handleCenter = Offset.zero;
  double _handleStartDist = 40.0;
  double _handleStartAngle = 0.0;
  double _handleBaseScale = 1.0;
  double _handleBaseRotation = 0.0;

  void _onHandleStart(DragStartDetails details) {
    widget.onSelect();
    final renderBox =
        _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    _handleCenter = renderBox.localToGlobal(renderBox.size.center(Offset.zero));
    final v0 = details.globalPosition - _handleCenter;
    _handleStartDist = math.max(v0.distance, 18.0);
    _handleStartAngle = math.atan2(v0.dy, v0.dx);
    _handleBaseScale = widget.overlay.scale;
    _handleBaseRotation = widget.overlay.rotation;
  }

  void _onHandleUpdate(DragUpdateDetails details) {
    final v1 = details.globalPosition - _handleCenter;
    final distRatio = v1.distance / _handleStartDist;
    final nextScale = (_handleBaseScale * distRatio).clamp(0.4, 3.5);
    final angleDelta = math.atan2(v1.dy, v1.dx) - _handleStartAngle;
    final nextRotation = _handleBaseRotation + angleDelta;

    widget.onTransform(
      widget.overlay.x,
      widget.overlay.y,
      nextScale,
      nextRotation,
    );
  }

  @override
  Widget build(BuildContext context) {
    final overlay = widget.overlay;
    final rect = widget.collageRect;

    final centerX = rect.left + overlay.x * rect.width;
    final centerY = rect.top + overlay.y * rect.height;

    // Reserve padding inside the Stack so corner handles are strictly within
    // the Stack's hit-test box even when rotated or zoomed in/out.
    const handlePadding = 16.0;

    return Positioned(
      left: centerX,
      top: centerY,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: Transform.rotate(
          angle: overlay.rotation,
          child: Stack(
            key: _stackKey,
            clipBehavior: Clip.none,
            children: [
              // Inner body with its own GestureDetector (sibling to corner handles
              // so corner handles ALWAYS win taps and drags!).
              Padding(
                padding: EdgeInsets.all(widget.isSelected ? handlePadding : 0),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.isExportMode ? null : widget.onSelect,
                  onDoubleTap: widget.isExportMode ? null : widget.onEditText,
                  onScaleStart: widget.isExportMode
                      ? null
                      : (details) {
                          widget.onSelect();
                          _baseX = overlay.x;
                          _baseY = overlay.y;
                          _baseScale = overlay.scale;
                          _baseRotation = overlay.rotation;
                          _focalStart = details.focalPoint;
                        },
                  onScaleUpdate: widget.isExportMode
                      ? null
                      : (details) {
                          final delta = details.focalPoint - _focalStart;
                          final dx =
                              rect.width > 0 ? delta.dx / rect.width : 0.0;
                          final dy =
                              rect.height > 0 ? delta.dy / rect.height : 0.0;

                          widget.onTransform(
                            _baseX + dx,
                            _baseY + dy,
                            _baseScale * details.scale,
                            _baseRotation + details.rotation,
                          );
                        },
                  child: CustomPaint(
                    foregroundPainter: widget.isSelected
                        ? const _DashedSelectionBorderPainter(
                            color: AppColors.primary,
                          )
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Opacity(
                        opacity: overlay.opacity.clamp(0.15, 1.0),
                        child: _buildScaledContent(overlay),
                      ),
                    ),
                  ),
                ),
              ),
              // Top-left Edit handle for Text overlays (strictly inside Stack bounds)
              if (widget.isSelected && widget.onEditText != null)
                Positioned(
                  top: 0,
                  left: 0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onEditText,
                    child: const _CornerHandle(
                      icon: Icons.edit_outlined,
                      backgroundColor: AppColors.surface,
                      iconColor: AppColors.primary,
                      borderColor: AppColors.primary,
                    ),
                  ),
                ),
              // Top-right Delete handle (strictly inside Stack bounds)
              if (widget.isSelected)
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onRemove,
                    child: const _CornerHandle(
                      icon: Icons.close_rounded,
                      backgroundColor: AppColors.danger,
                      iconColor: Colors.white,
                    ),
                  ),
                ),
              // Bottom-right PicsArt-style 1-finger Resize + Rotate handle
              if (widget.isSelected)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: _onHandleStart,
                    onPanUpdate: _onHandleUpdate,
                    child: const _CornerHandle(
                      icon: Icons.open_in_full_rounded,
                      backgroundColor: AppColors.primary,
                      iconColor: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Scales content layout size directly by [overlay.scale] so the dashed box
  /// and corner handles stay crisp, un-distorted, and always clickable!
  Widget _buildScaledContent(CanvasOverlay overlay) {
    final s = overlay.scale;
    return switch (overlay) {
      TextOverlayItem item => Container(
          padding: EdgeInsets.symmetric(
            horizontal: 10 * s.clamp(0.7, 1.8),
            vertical: 5 * s.clamp(0.7, 1.8),
          ),
          decoration: item.backgroundColorValue != null
              ? BoxDecoration(
                  color: Color(item.backgroundColorValue!),
                  borderRadius: BorderRadius.circular(8),
                )
              : null,
          child: Text(
            item.text,
            textAlign: TextAlign.center,
            style: FontCatalog.resolveStyle(
              fontFamily: item.fontFamily,
              fontSize: (item.fontSize * s).clamp(12.0, 96.0),
              color: Color(item.colorValue),
              isBold: item.isBold,
            ),
          ),
        ),
      EmojiOverlayItem item => item.isIcon
          ? Icon(
              IconCatalog.resolveIcon(item.iconCodePoint),
              size: (item.size * s).clamp(20.0, 180.0),
              color: Color(item.colorValue),
            )
          : Text(
              item.emoji ?? '❤️',
              style: TextStyle(fontSize: (item.size * s).clamp(20.0, 160.0)),
            ),
      ImageOverlayItem item => ClipRRect(
          borderRadius: BorderRadius.circular(item.borderRadius),
          child: Image.file(
            File(item.imagePath),
            width: (item.width * s).clamp(44.0, 320.0),
            height: (item.height * s).clamp(44.0, 320.0),
            fit: BoxFit.cover,
            cacheWidth: 1080,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => Container(
              width: (item.width * s).clamp(44.0, 320.0),
              height: (item.height * s).clamp(44.0, 320.0),
              color: AppColors.surfaceVariant,
              child: const Icon(
                Icons.broken_image_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
    };
  }
}

class _DashedSelectionBorderPainter extends CustomPainter {
  const _DashedSelectionBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final rect = Rect.fromLTWH(0.6, 0.6, size.width - 1.2, size.height - 1.2);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    final path = Path()..addRRect(rrect);

    const dashWidth = 5.0;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedSelectionBorderPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _CornerHandle extends StatelessWidget {
  const _CornerHandle({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    this.borderColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor ?? Colors.white,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Icon(icon, size: 15, color: iconColor),
    );
  }
}
