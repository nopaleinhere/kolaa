import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:kolaa/features/editor/data/models/grid_shape_style.dart';

/// Describes one fixed polygonal/curved photo slot in an artistic composition.
class ArtisticSlotSpec {
  const ArtisticSlotSpec({
    required this.path,
    required this.labelCenter,
    this.hasCutoutRing = false,
  });

  final Path path;
  final Offset labelCenter;
  final bool hasCutoutRing;
}

/// Generates fixed, curated, aesthetic geometric photo collage compositions
/// inspired by PicsArt / PhotoGrid.
class ArtisticGridPaths {
  const ArtisticGridPaths._();

  static List<ArtisticSlotSpec> buildSlots(GridShapeStyle style, Size size) {
    final w = size.width;
    final h = size.height;
    Offset pt(double x, double y) => Offset(x * w, y * h);

    Path poly(List<(double, double)> coords) {
      final p = Path()..moveTo(coords.first.$1 * w, coords.first.$2 * h);
      for (int i = 1; i < coords.length; i++) {
        p.lineTo(coords[i].$1 * w, coords[i].$2 * h);
      }
      return p..close();
    }

    switch (style) {
      case GridShapeStyle.rectangle:
        return const [];

      // Ref #1: 3 radiating wedges fanning from bottom-right corner
      case GridShapeStyle.fanRays:
        return [
          ArtisticSlotSpec(
            path: poly([(0.0, 0.0), (0.44, 0.0), (0.96, 0.92), (0.0, 0.16)]),
            labelCenter: pt(0.32, 0.24),
          ),
          ArtisticSlotSpec(
            path: poly([(0.0, 0.21), (0.93, 0.955), (0.0, 0.56)]),
            labelCenter: pt(0.26, 0.50),
          ),
          ArtisticSlotSpec(
            path: poly([(0.0, 0.61), (0.90, 0.99), (0.0, 1.0)]),
            labelCenter: pt(0.24, 0.85),
          ),
        ];

      // Ref #2: 3 parallel 45-degree diagonal bands with uniform white gaps
      case GridShapeStyle.diagonalSlices:
        // Uniform gap of 0.05 in (y - x) space around lines y - x = 0 and y - x = 0.52
        return [
          ArtisticSlotSpec(
            path: poly([(0.025, 0.0), (0.54, 0.0), (1.0, 0.46), (1.0, 0.975)]),
            labelCenter: pt(0.62, 0.36),
          ),
          ArtisticSlotSpec(
            path: poly([(0.0, 0.025), (0.975, 1.0), (0.505, 1.0), (0.0, 0.495)]),
            labelCenter: pt(0.36, 0.62),
          ),
          ArtisticSlotSpec(
            path: poly([(0.0, 0.545), (0.455, 1.0), (0.0, 1.0)]),
            labelCenter: pt(0.16, 0.84),
          ),
        ];

      // Ref #3: 4 crisp triangular quadrants forming an X-cross with uniform pixel gap
      case GridShapeStyle.crossX:
        final gap = math.min(w, h) * 0.032;
        final gx = (gap / w).clamp(0.015, 0.08);
        final gy = (gap / h).clamp(0.015, 0.08);
        return [
          ArtisticSlotSpec(
            path: poly([(gx, 0.0), (1.0 - gx, 0.0), (0.5, 0.5 - gy)]),
            labelCenter: pt(0.5, 0.18),
          ),
          ArtisticSlotSpec(
            path: poly([(0.0, gy), (0.5 - gx, 0.5), (0.0, 1.0 - gy)]),
            labelCenter: pt(0.18, 0.5),
          ),
          ArtisticSlotSpec(
            path: poly([(1.0, gy), (1.0, 1.0 - gy), (0.5 + gx, 0.5)]),
            labelCenter: pt(0.82, 0.5),
          ),
          ArtisticSlotSpec(
            path: poly([(0.5, 0.5 + gy), (1.0 - gx, 1.0), (gx, 1.0)]),
            labelCenter: pt(0.5, 0.82),
          ),
        ];

      // 4 corner triangles framing a bold center diamond with uniform pixel gap
      case GridShapeStyle.diamondCenter:
        final gap = math.min(w, h) * 0.036;
        final gx = (gap / w).clamp(0.02, 0.08);
        final gy = (gap / h).clamp(0.02, 0.08);
        return [
          ArtisticSlotSpec(
            path: poly([(0.0, 0.0), (0.5 - gx, 0.0), (0.0, 0.5 - gy)]),
            labelCenter: pt(0.15, 0.15),
          ),
          ArtisticSlotSpec(
            path: poly([(0.5 + gx, 0.0), (1.0, 0.0), (1.0, 0.5 - gy)]),
            labelCenter: pt(0.85, 0.15),
          ),
          ArtisticSlotSpec(
            path: poly([(0.0, 0.5 + gy), (0.5 - gx, 1.0), (0.0, 1.0)]),
            labelCenter: pt(0.15, 0.85),
          ),
          ArtisticSlotSpec(
            path: poly([(1.0, 0.5 + gy), (1.0, 1.0), (0.5 + gx, 1.0)]),
            labelCenter: pt(0.85, 0.85),
          ),
          ArtisticSlotSpec(
            path: poly([
              (0.5, gy),
              (1.0 - gx, 0.5),
              (0.5, 1.0 - gy),
              (gx, 0.5),
            ]),
            labelCenter: pt(0.5, 0.5),
          ),
        ];

      // Stylish V-chevron 3-photo composition with uniform pixel gap
      case GridShapeStyle.chevronV:
        final gap = math.min(w, h) * 0.032;
        final gx = (gap / w).clamp(0.015, 0.07);
        final gy = (gap / h).clamp(0.015, 0.07);
        return [
          ArtisticSlotSpec(
            path: poly([(gx, 0.0), (1.0 - gx, 0.0), (0.5, 0.48 - gy * 0.4)]),
            labelCenter: pt(0.5, 0.18),
          ),
          ArtisticSlotSpec(
            path: poly([
              (0.0, gy),
              (0.5 - gx * 0.6, 0.48 + gy * 0.6),
              (0.5 - gx * 0.6, 1.0),
              (0.0, 1.0),
            ]),
            labelCenter: pt(0.24, 0.68),
          ),
          ArtisticSlotSpec(
            path: poly([
              (1.0, gy),
              (1.0, 1.0),
              (0.5 + gx * 0.6, 1.0),
              (0.5 + gx * 0.6, 0.48 + gy * 0.6),
            ]),
            labelCenter: pt(0.76, 0.68),
          ),
        ];

      // Split duo background with a spotlight circle in center
      case GridShapeStyle.circleCenter:
        final r = math.min(w, h) * 0.30;
        final halfGap = (math.min(w, h) * 0.014 / w).clamp(0.008, 0.03);
        return [
          ArtisticSlotSpec(
            path: poly([
              (0.0, 0.0),
              (0.5 - halfGap, 0.0),
              (0.5 - halfGap, 1.0),
              (0.0, 1.0),
            ]),
            labelCenter: pt(0.2, 0.22),
          ),
          ArtisticSlotSpec(
            path: poly([
              (0.5 + halfGap, 0.0),
              (1.0, 0.0),
              (1.0, 1.0),
              (0.5 + halfGap, 1.0),
            ]),
            labelCenter: pt(0.8, 0.22),
          ),
          ArtisticSlotSpec(
            path: Path()
              ..addOval(Rect.fromCircle(center: pt(0.5, 0.5), radius: r)),
            labelCenter: pt(0.5, 0.5),
            hasCutoutRing: true,
          ),
        ];

      // 3 sleek vertical Canva-style arch doorway panels
      case GridShapeStyle.tripleArch:
        final gap = w * 0.03;
        final colW = (w - gap * 2) / 3;
        final archHeight = h * 0.92;
        final topR = Radius.circular(math.min(colW * 0.5, archHeight * 0.45));
        Path archRect(double left) {
          return Path()
            ..addRRect(
              RRect.fromRectAndCorners(
                Rect.fromLTWH(left, h * 0.04, colW, archHeight),
                topLeft: topR,
                topRight: topR,
                bottomLeft: const Radius.circular(8),
                bottomRight: const Radius.circular(8),
              ),
            );
        }

        return [
          ArtisticSlotSpec(
            path: archRect(0),
            labelCenter: Offset(colW * 0.5, h * 0.52),
          ),
          ArtisticSlotSpec(
            path: archRect(colW + gap),
            labelCenter: Offset(colW * 1.5 + gap, h * 0.52),
          ),
          ArtisticSlotSpec(
            path: archRect((colW + gap) * 2),
            labelCenter: Offset(colW * 2.5 + gap * 2, h * 0.52),
          ),
        ];

      // 3 mathematically interlocked regular hexagons with exact uniform gap
      // across every aspect ratio (1:1, 4:5, 3:4, 9:16, 16:9).
      case GridShapeStyle.honeycomb:
        final minDim = math.min(w, h);
        final g = minDim * 0.032;
        final sqrt3 = math.sqrt(3);
        // Total cluster height = 3.5 * r + 1.5 * g / sqrt3, width = 2*sqrt3*r + g
        final r = ((minDim * 0.94) - g) / 3.5;
        final pitch = r + g / sqrt3;

        Path hexAt(Offset c) {
          final pts = [
            for (int i = 0; i < 6; i++)
              Offset(
                c.dx + r * math.cos((math.pi / 3) * i - math.pi / 2),
                c.dy + r * math.sin((math.pi / 3) * i - math.pi / 2),
              ),
          ];
          return _roundedPoly(pts, r * 0.16);
        }

        final cx = w * 0.5;
        final cy = h * 0.5;
        final c1 = Offset(cx, cy - 0.75 * pitch);
        final c2 = Offset(cx - (sqrt3 * 0.5) * pitch, cy + 0.75 * pitch);
        final c3 = Offset(cx + (sqrt3 * 0.5) * pitch, cy + 0.75 * pitch);
        return [
          ArtisticSlotSpec(path: hexAt(c1), labelCenter: c1),
          ArtisticSlotSpec(path: hexAt(c2), labelCenter: c2),
          ArtisticSlotSpec(path: hexAt(c3), labelCenter: c3),
        ];

      // Full background photo + classic C1-smooth symmetric heart inset
      case GridShapeStyle.heartInset:
        final side = math.min(w, h) * 0.62;
        final ox = (w - side) * 0.5;
        final oy = (h - side) * 0.5 + side * 0.02;
        final heart = Path()
          ..moveTo(ox + side * 0.50, oy + side * 0.92)
          ..cubicTo(
            ox + side * 0.14,
            oy + side * 0.66,
            ox + side * 0.02,
            oy + side * 0.42,
            ox + side * 0.02,
            oy + side * 0.27,
          )
          ..cubicTo(
            ox + side * 0.02,
            oy + side * 0.11,
            ox + side * 0.14,
            oy + side * 0.04,
            ox + side * 0.27,
            oy + side * 0.04,
          )
          ..cubicTo(
            ox + side * 0.37,
            oy + side * 0.04,
            ox + side * 0.46,
            oy + side * 0.10,
            ox + side * 0.50,
            oy + side * 0.20,
          )
          ..cubicTo(
            ox + side * 0.54,
            oy + side * 0.10,
            ox + side * 0.63,
            oy + side * 0.04,
            ox + side * 0.73,
            oy + side * 0.04,
          )
          ..cubicTo(
            ox + side * 0.86,
            oy + side * 0.04,
            ox + side * 0.98,
            oy + side * 0.11,
            ox + side * 0.98,
            oy + side * 0.27,
          )
          ..cubicTo(
            ox + side * 0.98,
            oy + side * 0.42,
            ox + side * 0.86,
            oy + side * 0.66,
            ox + side * 0.50,
            oy + side * 0.92,
          )
          ..close();

        return [
          ArtisticSlotSpec(
            path: Path()
              ..addRRect(
                RRect.fromRectAndRadius(
                  Rect.fromLTWH(0, 0, w, h),
                  const Radius.circular(12),
                ),
              ),
            labelCenter: pt(0.18, 0.14),
          ),
          ArtisticSlotSpec(
            path: heart,
            labelCenter: Offset(ox + side * 0.50, oy + side * 0.46),
            hasCutoutRing: true,
          ),
        ];

      // 3 symmetric slanted editorial magazine columns
      case GridShapeStyle.slantedTrio:
        return [
          ArtisticSlotSpec(
            path: poly([(0.0, 0.0), (0.37, 0.0), (0.23, 1.0), (0.0, 1.0)]),
            labelCenter: pt(0.15, 0.5),
          ),
          ArtisticSlotSpec(
            path: poly([(0.41, 0.0), (0.73, 0.0), (0.59, 1.0), (0.27, 1.0)]),
            labelCenter: pt(0.50, 0.5),
          ),
          ArtisticSlotSpec(
            path: poly([(0.77, 0.0), (1.0, 0.0), (1.0, 1.0), (0.63, 1.0)]),
            labelCenter: pt(0.85, 0.5),
          ),
        ];
    }
  }

  static Path _roundedPoly(List<Offset> pts, double radius) {
    final path = Path();
    final count = pts.length;
    for (int i = 0; i < count; i++) {
      final prev = pts[(i - 1 + count) % count];
      final curr = pts[i];
      final next = pts[(i + 1) % count];

      final v1 = prev - curr;
      final v2 = next - curr;
      final d1 = v1.distance;
      final d2 = v2.distance;
      final r = math.min(radius, math.min(d1, d2) * 0.42);

      final start = curr + (v1 / (d1 == 0 ? 1 : d1)) * r;
      final end = curr + (v2 / (d2 == 0 ? 1 : d2)) * r;

      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }
      path.quadraticBezierTo(curr.dx, curr.dy, end.dx, end.dy);
    }
    return path..close();
  }
}

/// Miniature visual icon preview of any [GridShapeStyle] for the Grid picker.
class ArtisticGridPreview extends StatelessWidget {
  const ArtisticGridPreview({
    super.key,
    required this.style,
    this.size = 34,
    this.isSelected = false,
  });

  final GridShapeStyle style;
  final double size;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ArtisticPreviewPainter(
          style: style,
          isSelected: isSelected,
        ),
      ),
    );
  }
}

class _ArtisticPreviewPainter extends CustomPainter {
  const _ArtisticPreviewPainter({
    required this.style,
    required this.isSelected,
  });

  final GridShapeStyle style;
  final bool isSelected;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()
      ..color = isSelected
          ? const Color(0xFF0284C7).withValues(alpha: 0.28)
          : const Color(0xFF64748B).withValues(alpha: 0.22);
    final stroke = Paint()
      ..color = isSelected ? const Color(0xFF0284C7) : const Color(0xFF475569)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    if (!style.isArtistic) {
      final half = size.width / 2 - 1.5;
      for (final rect in [
        Rect.fromLTWH(0, 0, half, half),
        Rect.fromLTWH(half + 3, 0, half, half),
        Rect.fromLTWH(0, half + 3, half, half),
        Rect.fromLTWH(half + 3, half + 3, half, half),
      ]) {
        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(2.5));
        canvas.drawRRect(rr, fill);
        canvas.drawRRect(rr, stroke);
      }
      return;
    }

    final specs = ArtisticGridPaths.buildSlots(style, size);
    for (final spec in specs) {
      if (spec.hasCutoutRing) {
        final ring = Paint()
          ..color = Colors.white
          ..strokeWidth = 2.6
          ..style = PaintingStyle.stroke;
        canvas.drawPath(spec.path, ring);
      }
      canvas.drawPath(spec.path, fill);
      canvas.drawPath(spec.path, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _ArtisticPreviewPainter oldDelegate) {
    return oldDelegate.style != style || oldDelegate.isSelected != isSelected;
  }
}
