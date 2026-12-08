import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/theme/app_colors.dart';

/// Multi-thumb gradient stop slider (2 or 3 draggable colored dots) allowing
/// users to directly control each color's position & contrast on the gradient.
class GradientStopSlider extends StatefulWidget {
  const GradientStopSlider({
    super.key,
    required this.colors,
    required this.stops,
    required this.onStopChanged,
  });

  final List<Color> colors;
  final List<double> stops;
  final void Function(int index, double value) onStopChanged;

  @override
  State<GradientStopSlider> createState() => _GradientStopSliderState();
}

class _GradientStopSliderState extends State<GradientStopSlider> {
  int? _activeThumb;

  List<(Color, double)> _sortedPairs() {
    final pairs = [
      for (int i = 0; i < widget.colors.length; i++)
        (widget.colors[i], widget.stops[i].clamp(0.0, 1.0)),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return pairs;
  }

  void _handleTouch(double localX, double trackWidth, {required bool isStart}) {
    const thumbRadius = 12.0;
    final usableWidth = (trackWidth - thumbRadius * 2).clamp(1.0, double.infinity);
    final t = ((localX - thumbRadius) / usableWidth).clamp(0.0, 1.0);

    if (isStart || _activeThumb == null) {
      int bestIndex = 0;
      double bestDist = double.infinity;
      for (int i = 0; i < widget.stops.length; i++) {
        final d = (widget.stops[i] - t).abs();
        if (d < bestDist) {
          bestDist = d;
          bestIndex = i;
        }
      }
      setState(() => _activeThumb = bestIndex);
    }

    if (_activeThumb != null) {
      widget.onStopChanged(_activeThumb!, t);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sorted = _sortedPairs();

    return SizedBox(
      height: 36,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.clamp(40.0, double.infinity);
          const thumbSize = 24.0;
          const thumbRadius = thumbSize / 2;
          final usableWidth = (width - thumbSize).clamp(1.0, double.infinity);

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (d) =>
                _handleTouch(d.localPosition.dx, width, isStart: true),
            onHorizontalDragUpdate: (d) =>
                _handleTouch(d.localPosition.dx, width, isStart: false),
            onHorizontalDragEnd: (_) => setState(() => _activeThumb = null),
            onTapDown: (d) =>
                _handleTouch(d.localPosition.dx, width, isStart: true),
            onTapUp: (_) => setState(() => _activeThumb = null),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                // Live gradient track bar
                Positioned(
                  left: thumbRadius,
                  right: thumbRadius,
                  child: Container(
                    height: 14,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [for (final p in sorted) p.$1],
                        stops: [for (final p in sorted) p.$2],
                      ),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.border,
                        width: 1,
                      ),
                    ),
                  ),
                ),
                // Draggable colored dots (2 or 3)
                for (int i = 0; i < widget.colors.length; i++)
                  Positioned(
                    left: widget.stops[i].clamp(0.0, 1.0) * usableWidth,
                    child: AnimatedScale(
                      scale: _activeThumb == i ? 1.18 : 1.0,
                      duration: const Duration(milliseconds: 100),
                      child: Container(
                        width: thumbSize,
                        height: thumbSize,
                        decoration: BoxDecoration(
                          color: widget.colors[i],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _activeThumb == i
                                ? AppColors.primary
                                : Colors.white,
                            width: 2.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.22),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
