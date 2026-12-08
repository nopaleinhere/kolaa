import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';

/// Interactive wrapper allowing the entire collage grid block to be freely
/// repositioned and scaled inside the frame when Move Grid mode is active.
class MovableGridWrapper extends StatefulWidget {
  const MovableGridWrapper({
    super.key,
    required this.gridScale,
    required this.gridOffsetX,
    required this.gridOffsetY,
    required this.isMovingGrid,
    required this.onTransform,
    required this.child,
  });

  final double gridScale;
  final double gridOffsetX;
  final double gridOffsetY;
  final bool isMovingGrid;
  final void Function(double scale, double offsetX, double offsetY) onTransform;
  final Widget child;

  @override
  State<MovableGridWrapper> createState() => _MovableGridWrapperState();
}

class _MovableGridWrapperState extends State<MovableGridWrapper> {
  double _baseScale = 1.0;
  double _baseX = 0.0;
  double _baseY = 0.0;
  Offset _focalStart = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.clamp(1.0, double.infinity);
        final h = constraints.maxHeight.clamp(1.0, double.infinity);

        final transformed = Transform.translate(
          offset: Offset(widget.gridOffsetX * w, widget.gridOffsetY * h),
          child: Transform.scale(
            scale: widget.gridScale,
            child: Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  ignoring: widget.isMovingGrid,
                  child: widget.child,
                ),
                if (widget.isMovingGrid)
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary, width: 2),
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.primary.withValues(alpha: 0.06),
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          AppStrings.moveGridHint,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );

        if (!widget.isMovingGrid) {
          return transformed;
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: (details) {
            _baseScale = widget.gridScale;
            _baseX = widget.gridOffsetX;
            _baseY = widget.gridOffsetY;
            _focalStart = details.focalPoint;
          },
          onScaleUpdate: (details) {
            final delta = details.focalPoint - _focalStart;
            widget.onTransform(
              (_baseScale * details.scale).clamp(0.45, 1.0),
              _baseX + delta.dx / w,
              _baseY + delta.dy / h,
            );
          },
          child: transformed,
        );
      },
    );
  }
}
