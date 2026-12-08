import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:kolaa/features/editor/data/models/frame_style.dart';

/// Wraps the collage grid with smooth, organic, natural-looking fancy frames.
class CollageFrameContainer extends StatelessWidget {
  const CollageFrameContainer({
    super.key,
    required this.frameStyle,
    required this.child,
    this.behindFrameOverlays,
    this.customColor1,
    this.customColor2,
    this.customColor3,
    this.customGradientCount = 2,
    this.customStop1 = 0.0,
    this.customStop2 = 0.5,
    this.customStop3 = 1.0,
    this.customStrokeEnabled = false,
    this.customStrokeColor,
    this.customStrokeWidth = 4.0,
    this.customStrokeStyle = FrameStrokeStyle.solid,
    this.transparentBackground = false,
    this.isMiniPreview = false,
  });

  final FrameStyle frameStyle;
  final Widget child;
  final Widget? behindFrameOverlays;
  final int? customColor1;
  final int? customColor2;
  final int? customColor3;
  final int customGradientCount;
  final double customStop1;
  final double customStop2;
  final double customStop3;
  final bool customStrokeEnabled;
  final int? customStrokeColor;
  final double customStrokeWidth;
  final FrameStrokeStyle customStrokeStyle;
  final bool transparentBackground;
  final bool isMiniPreview;

  @override
  Widget build(BuildContext context) {
    final scale = isMiniPreview ? 0.36 : 1.0;
    final outerPad = frameStyle.outerPadding * scale;
    final topExtra = frameStyle.topExtraPadding * scale;
    final bottomExtra = frameStyle.bottomExtraPadding * scale;
    final radius = frameStyle.cornerRadius * scale;

    final isCustomSolid =
        frameStyle.decorationType == FrameDecorationType.customColor;
    final isCustomGrad =
        frameStyle.decorationType == FrameDecorationType.customGradient;
    final isCustom = isCustomSolid || isCustomGrad;

    final c1 = Color(customColor1 ?? frameStyle.backgroundColor.toARGB32());
    final c2 = Color(customColor2 ?? frameStyle.gradientColors.last.toARGB32());
    final c3 = Color(customColor3 ?? 0xFFFBCFE8);

    final List<Color> effectiveColors;
    final List<double>? effectiveStops;
    if (isCustomSolid) {
      effectiveColors = [c1, c1];
      effectiveStops = null;
    } else if (isCustomGrad) {
      final pairs = customGradientCount >= 3
          ? [
              (c1, customStop1.clamp(0.0, 1.0)),
              (c2, customStop2.clamp(0.0, 1.0)),
              (c3, customStop3.clamp(0.0, 1.0)),
            ]
          : [
              (c1, customStop1.clamp(0.0, 1.0)),
              (c2, customStop3.clamp(0.0, 1.0)),
            ];
      pairs.sort((a, b) => a.$2.compareTo(b.$2));
      effectiveColors = [for (final p in pairs) p.$1];
      effectiveStops = [for (final p in pairs) p.$2];
    } else {
      effectiveColors = frameStyle.gradientColors;
      effectiveStops = null;
    }

    final useNonSolidCustomStroke = isCustom &&
        customStrokeEnabled &&
        customStrokeStyle != FrameStrokeStyle.solid;

    final borderW = isCustom
        ? (customStrokeEnabled && !useNonSolidCustomStroke
            ? customStrokeWidth * (isMiniPreview ? 0.5 : 1.0)
            : 0.0)
        : frameStyle.borderWidth * (isMiniPreview ? 0.55 : 0.75);

    final effectiveBorderColor = isCustom
        ? Color(customStrokeColor ?? frameStyle.borderColor.toARGB32())
        : frameStyle.borderColor.withValues(alpha: 0.55);

    final padding = EdgeInsets.fromLTRB(
      outerPad,
      outerPad + topExtra,
      outerPad,
      outerPad + bottomExtra,
    );

    return Container(
      decoration: BoxDecoration(
        gradient: transparentBackground
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: effectiveColors,
                stops: effectiveStops,
              ),
        borderRadius: BorderRadius.circular(radius),
        border: !transparentBackground && borderW > 0
            ? Border.all(
                color: effectiveBorderColor,
                width: borderW,
              )
            : null,
        boxShadow: (isMiniPreview || transparentBackground)
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 20,
                  spreadRadius: -2,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((radius - borderW).clamp(0, 100)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Realistic high-resolution procedural texture asset when available
            if (frameStyle.assetPath != null)
              IgnorePointer(
                child: Image.asset(
                  frameStyle.assetPath!,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            if (frameStyle.decorationType != FrameDecorationType.none &&
                !isCustom &&
                frameStyle.assetPath == null)
              IgnorePointer(
                child: CustomPaint(
                  painter: _NaturalFramePainter(
                    frameStyle: frameStyle,
                    isMini: isMiniPreview,
                    isForeground: false,
                  ),
                ),
              ),
            // Overlays marked "Belakang Grid" render at full collage coordinates
            // right above the frame background and BEHIND the photo grid!
            ?behindFrameOverlays,
            // Photo grid area
            Padding(
              padding: padding,
              child: child,
            ),
            // Custom non-solid stroke styles (dashed, dotted, doubleLine)
            if (useNonSolidCustomStroke)
              IgnorePointer(
                child: CustomPaint(
                  painter: _CustomFrameStrokePainter(
                    color: effectiveBorderColor,
                    strokeWidth:
                        customStrokeWidth * (isMiniPreview ? 0.5 : 1.0),
                    radius: radius,
                    style: customStrokeStyle,
                    isMini: isMiniPreview,
                  ),
                ),
              ),
            // Keep subtle foreground details ONLY for frames without raster texture
            // (e.g. Film 35mm sprockets, Polaroid washi tape, Confetti, Neon, Hearts)
            if (frameStyle.decorationType != FrameDecorationType.none &&
                !isCustom &&
                frameStyle.assetPath == null)
              IgnorePointer(
                child: CustomPaint(
                  painter: _NaturalFramePainter(
                    frameStyle: frameStyle,
                    isMini: isMiniPreview,
                    isForeground: true,
                  ),
                ),
              ),
            if (frameStyle.decorationType ==
                    FrameDecorationType.polaroidAesthetic &&
                !isMiniPreview)
              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                child: IgnorePointer(
                  child: Text(
                    'moments  •  kolaa',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.italic,
                      color: frameStyle.accentColor.withValues(alpha: 0.85),
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
            if (frameStyle.decorationType == FrameDecorationType.film35mm &&
                !isMiniPreview)
              Positioned(
                left: 14,
                right: 14,
                bottom: 5,
                child: IgnorePointer(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'KODAK 400',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: frameStyle.accentColor.withValues(alpha: 0.78),
                          letterSpacing: 1.6,
                        ),
                      ),
                      Text(
                        '35MM  •  KOLAA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: frameStyle.accentColor,
                          letterSpacing: 1.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NaturalFramePainter extends CustomPainter {
  const _NaturalFramePainter({
    required this.frameStyle,
    required this.isMini,
    required this.isForeground,
  });

  final FrameStyle frameStyle;
  final bool isMini;
  final bool isForeground;

  @override
  void paint(Canvas canvas, Size size) {
    switch (frameStyle.decorationType) {
      case FrameDecorationType.none:
      case FrameDecorationType.customColor:
      case FrameDecorationType.customGradient:
        return;
      case FrameDecorationType.sunsetGlow:
        if (!isForeground) {
          _paintSoftSunsetBokeh(canvas, size);
        } else {
          _paintSoftGlassRim(canvas, size, Colors.white.withValues(alpha: 0.45));
        }
      case FrameDecorationType.pastelAurora:
        if (!isForeground) {
          _paintSoftAuroraWash(canvas, size);
        } else {
          _paintDelicateSparkles(canvas, size, Colors.white);
        }
      case FrameDecorationType.roseAesthetic:
        if (!isForeground) {
          _paintWatercolorRoseWash(canvas, size);
        } else {
          _paintOrganicGoldWaves(canvas, size);
        }
      case FrameDecorationType.luxuryGold:
        if (!isForeground) {
          _paintSoftGoldSheen(canvas, size);
        } else {
          _paintFineGoldLines(canvas, size);
        }
      case FrameDecorationType.neonPop:
        if (!isForeground) {
          _paintSoftNeonAura(canvas, size);
        } else {
          _paintDelicateSparkles(canvas, size, const Color(0xFFA5F3FC));
        }
      case FrameDecorationType.film35mm:
        if (isForeground) {
          _paintFilmSprockets(canvas, size);
        }
      case FrameDecorationType.polaroidAesthetic:
        if (isForeground) {
          _paintTranslucentWashiTape(canvas, size);
        }
      case FrameDecorationType.marbleChic:
        if (!isForeground) {
          _paintNaturalMarbleVeins(canvas, size);
        } else {
          _paintSoftGlassRim(
            canvas,
            size,
            frameStyle.accentColor.withValues(alpha: 0.55),
          );
        }
      case FrameDecorationType.confettiParty:
        if (isForeground) {
          _paintSoftConfetti(canvas, size);
        }
      case FrameDecorationType.sakuraGarden:
        if (!isForeground) {
          _paintSoftBlushWash(canvas, size);
        } else {
          _paintNaturalSakura(canvas, size);
        }
      case FrameDecorationType.goldenLeaf:
        if (!isForeground) {
          _paintSoftSageWash(canvas, size);
        } else {
          _paintNaturalBotanicalLeaves(canvas, size);
        }
      case FrameDecorationType.loveHearts:
        if (!isForeground) {
          _paintSoftBlushWash(canvas, size);
        } else {
          _paintSoftLoveHearts(canvas, size);
        }
    }
  }

  void _paintSoftSunsetBokeh(Canvas canvas, Size size) {
    final blur = isMini ? 4.0 : 18.0;
    final warmLight = Paint()
      ..color = const Color(0xFFFFF7D6).withValues(alpha: 0.42)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    final coralGlow = Paint()
      ..color = const Color(0xFFFF8FAB).withValues(alpha: 0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

    final r = isMini ? 12.0 : 42.0;
    canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.08), r, warmLight);
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.16),
      r * 0.85,
      coralGlow,
    );
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.92),
      r * 1.15,
      warmLight,
    );
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.85),
      r * 0.8,
      coralGlow,
    );
  }

  void _paintSoftGlassRim(Canvas canvas, Size size, Color color) {
    final inset = isMini ? 3.5 : 8.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = isMini ? 0.7 : 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(inset, inset, size.width - inset * 2, size.height - inset * 2),
        Radius.circular(isMini ? 4 : 13),
      ),
      paint,
    );
  }

  void _paintSoftAuroraWash(Canvas canvas, Size size) {
    final blur = isMini ? 5.0 : 22.0;
    final mint = Paint()
      ..color = const Color(0xFF6EE7B7).withValues(alpha: 0.4)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    final lilac = Paint()
      ..color = const Color(0xFFC4B5FD).withValues(alpha: 0.45)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    final rose = Paint()
      ..color = const Color(0xFFF9A8D4).withValues(alpha: 0.38)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

    final r = isMini ? 14.0 : 48.0;
    canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.1), r, mint);
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.2), r, lilac);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.92), r, rose);
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.9), r, lilac);
  }

  void _paintDelicateSparkles(Canvas canvas, Size size, Color color) {
    final glow = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, isMini ? 1.5 : 4.0);
    final core = Paint()..color = color.withValues(alpha: 0.92);
    final r = isMini ? 3.0 : 7.0;
    final inset = isMini ? 5.0 : 10.5;

    for (final pt in [
      Offset(inset, inset),
      Offset(size.width - inset, inset),
      Offset(inset, size.height - inset),
      Offset(size.width - inset, size.height - inset),
    ]) {
      canvas.drawCircle(pt, r * 0.65, glow);
      _drawStar4(canvas, pt, r, core);
    }
  }

  void _paintWatercolorRoseWash(Canvas canvas, Size size) {
    final blur = isMini ? 5.0 : 20.0;
    final blush = Paint()
      ..color = const Color(0xFFF9A8D4).withValues(alpha: 0.38)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    final peach = Paint()
      ..color = const Color(0xFFFDBA74).withValues(alpha: 0.32)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

    final r = isMini ? 14.0 : 44.0;
    canvas.drawCircle(Offset(0, size.height * 0.1), r, blush);
    canvas.drawCircle(Offset(size.width, size.height * 0.88), r * 1.1, blush);
    canvas.drawCircle(Offset(size.width * 0.9, 0), r * 0.9, peach);
    canvas.drawCircle(Offset(size.width * 0.1, size.height), r * 0.85, peach);
  }

  void _paintOrganicGoldWaves(Canvas canvas, Size size) {
    final gold = Paint()
      ..color = frameStyle.accentColor.withValues(alpha: 0.65)
      ..strokeWidth = isMini ? 0.7 : 1.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Smooth sweeping corner curves
    final wave1 = Path()
      ..moveTo(0, isMini ? 12 : 38)
      ..cubicTo(
        isMini ? 8 : 22,
        isMini ? 12 : 34,
        isMini ? 12 : 34,
        isMini ? 8 : 22,
        isMini ? 14 : 42,
        0,
      );
    final wave2 = Path()
      ..moveTo(size.width, size.height - (isMini ? 12 : 38))
      ..cubicTo(
        size.width - (isMini ? 8 : 22),
        size.height - (isMini ? 12 : 34),
        size.width - (isMini ? 12 : 34),
        size.height - (isMini ? 8 : 22),
        size.width - (isMini ? 14 : 42),
        size.height,
      );
    canvas.drawPath(wave1, gold);
    canvas.drawPath(wave2, gold);
  }

  void _paintSoftGoldSheen(Canvas canvas, Size size) {
    final sheen = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          const Color(0xFFF6E27A).withValues(alpha: 0.15),
          const Color(0xFFD4AF37).withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), sheen);
  }

  void _paintFineGoldLines(Canvas canvas, Size size) {
    final gold = Paint()
      ..color = frameStyle.accentColor.withValues(alpha: 0.78)
      ..strokeWidth = isMini ? 0.7 : 1.0
      ..style = PaintingStyle.stroke;

    final inset1 = isMini ? 3.2 : 8.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          inset1,
          inset1,
          size.width - inset1 * 2,
          size.height - inset1 * 2,
        ),
        Radius.circular(isMini ? 3 : 9),
      ),
      gold,
    );

    final glint = Paint()..color = frameStyle.accentColor;
    _drawStar4(canvas, Offset(inset1, inset1), isMini ? 2.4 : 5.5, glint);
    _drawStar4(
      canvas,
      Offset(size.width - inset1, size.height - inset1),
      isMini ? 2.4 : 5.5,
      glint,
    );
  }

  void _paintSoftNeonAura(Canvas canvas, Size size) {
    final inset = isMini ? 3.5 : 8.5;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, size.width - inset * 2, size.height - inset * 2),
      Radius.circular(isMini ? 4 : 13),
    );

    final outerGlow = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.55)
      ..strokeWidth = isMini ? 2.5 : 6.0
      ..style = PaintingStyle.stroke
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, isMini ? 2.0 : 6.0);
    final core = Paint()
      ..color = const Color(0xFFE0F2FE).withValues(alpha: 0.9)
      ..strokeWidth = isMini ? 0.8 : 1.4
      ..style = PaintingStyle.stroke;

    canvas.drawRRect(rect, outerGlow);
    canvas.drawRRect(rect, core);
  }

  void _paintFilmSprockets(Canvas canvas, Size size) {
    final holePaint = Paint()..color = const Color(0xFFE7E5E4);
    final holeW = isMini ? 3.2 : 9.5;
    final holeH = isMini ? 2.4 : 6.5;
    final step = isMini ? 6.8 : 20.0;
    final topY = isMini ? 2.5 : 7.0;
    final bottomY = size.height - (isMini ? 6.5 : 27.5);

    for (double x = (isMini ? 4.0 : 12.0); x < size.width - holeW; x += step) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, topY, holeW, holeH),
          Radius.circular(isMini ? 0.8 : 1.8),
        ),
        holePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, bottomY, holeW, holeH),
          Radius.circular(isMini ? 0.8 : 1.8),
        ),
        holePaint,
      );
    }
  }

  void _paintTranslucentWashiTape(Canvas canvas, Size size) {
    final tapeW = isMini ? 14.0 : 48.0;
    final tapeH = isMini ? 4.5 : 13.0;
    final tape1 = Paint()..color = const Color(0xFF99F6E4).withValues(alpha: 0.58);
    final tape2 = Paint()..color = const Color(0xFFFECDD3).withValues(alpha: 0.58);

    canvas.save();
    canvas.translate(isMini ? 8 : 22, isMini ? 6 : 16);
    canvas.rotate(-0.62);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: tapeW, height: tapeH),
        const Radius.circular(2),
      ),
      tape1,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(size.width - (isMini ? 8 : 22), isMini ? 6 : 16);
    canvas.rotate(0.62);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: tapeW, height: tapeH),
        const Radius.circular(2),
      ),
      tape2,
    );
    canvas.restore();
  }

  void _paintNaturalMarbleVeins(Canvas canvas, Size size) {
    final softVein = Paint()
      ..color = const Color(0xFF94A3B8).withValues(alpha: 0.22)
      ..strokeWidth = isMini ? 2.0 : 6.0
      ..style = PaintingStyle.stroke
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, isMini ? 1.5 : 4.5);
    final fineVein = Paint()
      ..color = const Color(0xFF64748B).withValues(alpha: 0.24)
      ..strokeWidth = isMini ? 0.6 : 1.2
      ..style = PaintingStyle.stroke;
    final goldVein = Paint()
      ..color = const Color(0xFFD4A5A5).withValues(alpha: 0.45)
      ..strokeWidth = isMini ? 0.6 : 1.1
      ..style = PaintingStyle.stroke;

    final p1 = Path()
      ..moveTo(0, size.height * 0.2)
      ..cubicTo(
        size.width * 0.2,
        size.height * 0.08,
        size.width * 0.35,
        size.height * 0.12,
        size.width * 0.58,
        0,
      );
    final p2 = Path()
      ..moveTo(size.width * 0.4, size.height)
      ..cubicTo(
        size.width * 0.65,
        size.height * 0.9,
        size.width * 0.82,
        size.height * 0.86,
        size.width,
        size.height * 0.7,
      );

    canvas.drawPath(p1, softVein);
    canvas.drawPath(p1, fineVein);
    canvas.drawPath(p2, softVein);
    canvas.drawPath(p2, goldVein);
  }

  void _paintSoftConfetti(Canvas canvas, Size size) {
    const colors = [
      Color(0xFFF472B6),
      Color(0xFFFBBF24),
      Color(0xFF34D399),
      Color(0xFF60A5FA),
      Color(0xFFA78BFA),
    ];

    final r = isMini ? 1.6 : 3.8;
    final spots = [
      Offset(size.width * 0.08, size.height * 0.04),
      Offset(size.width * 0.28, size.height * 0.03),
      Offset(size.width * 0.52, size.height * 0.035),
      Offset(size.width * 0.76, size.height * 0.03),
      Offset(size.width * 0.93, size.height * 0.05),
      Offset(size.width * 0.96, size.height * 0.32),
      Offset(size.width * 0.96, size.height * 0.68),
      Offset(size.width * 0.92, size.height * 0.96),
      Offset(size.width * 0.68, size.height * 0.965),
      Offset(size.width * 0.42, size.height * 0.96),
      Offset(size.width * 0.15, size.height * 0.965),
      Offset(size.width * 0.04, size.height * 0.72),
      Offset(size.width * 0.04, size.height * 0.36),
    ];

    for (int i = 0; i < spots.length; i++) {
      final paint = Paint()..color = colors[i % colors.length].withValues(alpha: 0.78);
      final pt = spots[i];
      if (i.isEven) {
        canvas.drawCircle(pt, r, paint);
      } else {
        canvas.save();
        canvas.translate(pt.dx, pt.dy);
        canvas.rotate(i * 0.65);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: r * 2.5, height: r * 1.0),
            Radius.circular(r),
          ),
          paint,
        );
        canvas.restore();
      }
    }
  }

  void _paintSoftBlushWash(Canvas canvas, Size size) {
    final wash = Paint()
      ..color = const Color(0xFFFBCFE8).withValues(alpha: 0.36)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, isMini ? 4 : 18);
    final r = isMini ? 12.0 : 40.0;
    canvas.drawCircle(Offset(0, 0), r, wash);
    canvas.drawCircle(Offset(size.width, size.height), r, wash);
  }

  void _paintSoftSageWash(Canvas canvas, Size size) {
    final wash = Paint()
      ..color = const Color(0xFFBBF7D0).withValues(alpha: 0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, isMini ? 4 : 18);
    final r = isMini ? 12.0 : 40.0;
    canvas.drawCircle(Offset(0, 0), r, wash);
    canvas.drawCircle(Offset(size.width, size.height), r, wash);
  }

  void _paintNaturalSakura(Canvas canvas, Size size) {
    final branch = Paint()
      ..color = const Color(0xFF8D5B4C).withValues(alpha: 0.72)
      ..strokeWidth = isMini ? 1.0 : 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final b1 = Path()
      ..moveTo(0, isMini ? 9 : 26)
      ..cubicTo(
        isMini ? 8 : 22,
        isMini ? 7 : 18,
        isMini ? 15 : 44,
        isMini ? 4 : 10,
        isMini ? 24 : 68,
        0,
      );
    final b2 = Path()
      ..moveTo(size.width, size.height - (isMini ? 9 : 26))
      ..cubicTo(
        size.width - (isMini ? 8 : 22),
        size.height - (isMini ? 7 : 18),
        size.width - (isMini ? 15 : 44),
        size.height - (isMini ? 4 : 10),
        size.width - (isMini ? 24 : 68),
        size.height,
      );
    canvas.drawPath(b1, branch);
    canvas.drawPath(b2, branch);

    final r = isMini ? 2.6 : 6.5;
    _drawOrganicSakura(canvas, Offset(isMini ? 8 : 18, isMini ? 7 : 16), r);
    _drawOrganicSakura(
      canvas,
      Offset(isMini ? 17 : 44, isMini ? 4 : 9),
      r * 0.78,
    );
    _drawOrganicSakura(
      canvas,
      Offset(size.width - (isMini ? 8 : 18), size.height - (isMini ? 7 : 16)),
      r,
    );
    _drawOrganicSakura(
      canvas,
      Offset(size.width - (isMini ? 17 : 44), size.height - (isMini ? 4 : 9)),
      r * 0.78,
    );
  }

  void _drawOrganicSakura(Canvas canvas, Offset center, double r) {
    final outerPetal = Paint()..color = const Color(0xFFF9A8D4).withValues(alpha: 0.9);
    final innerGlow = Paint()..color = const Color(0xFFF472B6).withValues(alpha: 0.55);
    final stamen = Paint()..color = const Color(0xFFFBBF24);

    for (int i = 0; i < 5; i++) {
      final angle = (i * 2 * math.pi) / 5 - math.pi / 2;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      final petal = Path()
        ..moveTo(0, 0)
        ..cubicTo(r * 0.6, -r * 0.5, r * 0.7, -r * 1.35, 0, -r * 1.45)
        ..cubicTo(-r * 0.7, -r * 1.35, -r * 0.6, -r * 0.5, 0, 0)
        ..close();
      canvas.drawPath(petal, outerPetal);
      canvas.drawCircle(Offset(0, -r * 0.45), r * 0.25, innerGlow);
      canvas.restore();
    }
    canvas.drawCircle(center, r * 0.32, stamen);
  }

  void _paintNaturalBotanicalLeaves(Canvas canvas, Size size) {
    final leafDark = Paint()..color = const Color(0xFF3F6212).withValues(alpha: 0.78);
    final leafSoft = Paint()..color = const Color(0xFF65A30D).withValues(alpha: 0.62);
    final berry = Paint()..color = const Color(0xFFD97706).withValues(alpha: 0.85);

    final len = isMini ? 6.5 : 17.0;
    final wid = isMini ? 3.2 : 8.5;

    void drawTaperedLeaf(Offset origin, double angle, Paint paint) {
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.rotate(angle);
      final path = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(len * 0.5, -wid * 0.7, len, 0)
        ..quadraticBezierTo(len * 0.5, wid * 0.7, 0, 0)
        ..close();
      canvas.drawPath(path, paint);
      canvas.restore();
    }

    void drawCluster(Offset origin, double baseAngle) {
      drawTaperedLeaf(origin, baseAngle - 0.5, leafSoft);
      drawTaperedLeaf(origin, baseAngle, leafDark);
      drawTaperedLeaf(origin, baseAngle + 0.5, leafSoft);
      canvas.drawCircle(origin, isMini ? 1.5 : 3.5, berry);
    }

    drawCluster(Offset(isMini ? 6 : 13, isMini ? 6 : 13), 0.75);
    drawCluster(
      Offset(size.width - (isMini ? 6 : 13), isMini ? 6 : 13),
      2.35,
    );
    drawCluster(
      Offset(isMini ? 6 : 13, size.height - (isMini ? 6 : 13)),
      -0.75,
    );
    drawCluster(
      Offset(size.width - (isMini ? 6 : 13), size.height - (isMini ? 6 : 13)),
      -2.35,
    );
  }

  void _paintSoftLoveHearts(Canvas canvas, Size size) {
    final rose = Paint()..color = const Color(0xFFE11D48).withValues(alpha: 0.75);
    final coral = Paint()..color = const Color(0xFFFB7185).withValues(alpha: 0.68);
    final soft = Paint()..color = const Color(0xFFFDA4AF).withValues(alpha: 0.75);

    final s = isMini ? 3.5 : 8.5;
    _drawHeart(canvas, Offset(isMini ? 7 : 15, isMini ? 7 : 14), s, rose);
    _drawHeart(
      canvas,
      Offset(size.width - (isMini ? 7 : 15), isMini ? 7 : 14),
      s,
      coral,
    );
    _drawHeart(
      canvas,
      Offset(isMini ? 7 : 15, size.height - (isMini ? 7 : 14)),
      s,
      coral,
    );
    _drawHeart(
      canvas,
      Offset(size.width - (isMini ? 7 : 15), size.height - (isMini ? 7 : 14)),
      s,
      rose,
    );
    _drawHeart(
      canvas,
      Offset(size.width * 0.5, isMini ? 4.5 : 10),
      s * 0.78,
      soft,
    );
    _drawHeart(
      canvas,
      Offset(size.width * 0.5, size.height - (isMini ? 4.5 : 10)),
      s * 0.78,
      soft,
    );
  }

  void _drawHeart(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy + size * 0.75)
      ..cubicTo(
        center.dx - size * 1.15,
        center.dy + size * 0.1,
        center.dx - size * 0.95,
        center.dy - size * 0.85,
        center.dx,
        center.dy - size * 0.25,
      )
      ..cubicTo(
        center.dx + size * 0.95,
        center.dy - size * 0.85,
        center.dx + size * 1.15,
        center.dy + size * 0.1,
        center.dx,
        center.dy + size * 0.75,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawStar4(Canvas canvas, Offset center, double radius, Paint paint) {
    final inner = radius * 0.28;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + inner, center.dy - inner)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx + inner, center.dy + inner)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - inner, center.dy + inner)
      ..lineTo(center.dx - radius, center.dy)
      ..lineTo(center.dx - inner, center.dy - inner)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _NaturalFramePainter oldDelegate) {
    return oldDelegate.frameStyle.id != frameStyle.id ||
        oldDelegate.isMini != isMini ||
        oldDelegate.isForeground != isForeground;
  }
}

class _CustomFrameStrokePainter extends CustomPainter {
  const _CustomFrameStrokePainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
    required this.style,
    required this.isMini,
  });

  final Color color;
  final double strokeWidth;
  final double radius;
  final FrameStrokeStyle style;
  final bool isMini;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = (strokeWidth / 2) + (isMini ? 1.5 : 3.0);
    final rect = Rect.fromLTWH(
      inset,
      inset,
      (size.width - inset * 2).clamp(1, double.infinity),
      (size.height - inset * 2).clamp(1, double.infinity),
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular((radius - inset * 0.5).clamp(2, 100)),
    );

    if (style == FrameStrokeStyle.doubleLine) {
      final lineW = (strokeWidth * 0.42).clamp(1.0, 5.0);
      final paint = Paint()
        ..color = color
        ..strokeWidth = lineW
        ..style = PaintingStyle.stroke;
      canvas.drawRRect(rrect, paint);

      final innerInset = inset + lineW * 2.2 + (isMini ? 1.0 : 2.5);
      final innerRect = Rect.fromLTWH(
        innerInset,
        innerInset,
        (size.width - innerInset * 2).clamp(1, double.infinity),
        (size.height - innerInset * 2).clamp(1, double.infinity),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          innerRect,
          Radius.circular((radius - innerInset * 0.5).clamp(2, 100)),
        ),
        paint,
      );
      return;
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()..addRRect(rrect);
    final isDotted = style == FrameStrokeStyle.dotted;
    final dashLen = isDotted
        ? 0.5
        : (isMini ? 5.0 : (strokeWidth * 2.4).clamp(8.0, 22.0));
    final gapLen = isDotted
        ? (isMini ? 4.0 : (strokeWidth * 2.0).clamp(7.0, 18.0))
        : (isMini ? 4.0 : (strokeWidth * 1.8).clamp(6.0, 16.0));

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashLen).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLen + gapLen;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CustomFrameStrokePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.radius != radius ||
        oldDelegate.style != style;
  }
}
