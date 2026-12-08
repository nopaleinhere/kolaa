import 'package:material_ui/material_ui.dart';

/// Stroke styles for custom color/gradient frames.
enum FrameStrokeStyle {
  solid('Lurus'),
  dashed('Putus-putus'),
  dotted('Titik-titik'),
  doubleLine('Ganda');

  const FrameStrokeStyle(this.label);
  final String label;

  static FrameStrokeStyle fromName(String? value) {
    return FrameStrokeStyle.values.firstWhere(
      (e) => e.name == value,
      orElse: () => FrameStrokeStyle.solid,
    );
  }
}

/// Modern PicsArt/Canva-inspired decorative frame styles.
enum FrameDecorationType {
  none,
  customColor,
  customGradient,
  sunsetGlow,
  pastelAurora,
  roseAesthetic,
  luxuryGold,
  neonPop,
  film35mm,
  polaroidAesthetic,
  marbleChic,
  confettiParty,
  sakuraGarden,
  goldenLeaf,
  loveHearts,
}

/// Varied modern & fancy decorative frame catalog for Kolaa.
/// Existing enum names are preserved for backward compatibility with drafts.
enum FrameStyleId {
  none,
  customColor,
  customGradient,
  warmWood,
  pastelBlue,
  softPink,
  floralGold,
  festiveGreen,
  polaroid,
  vintageCream,
  marbleChic,
  confettiParty,
  sakuraGarden,
  goldenLeaf,
  loveHearts;

  static FrameStyleId fromName(String? value) {
    if (value == 'classicWhite') return FrameStyleId.none;
    return FrameStyleId.values.firstWhere(
      (e) => e.name == value,
      orElse: () => FrameStyleId.none,
    );
  }
}

class FrameStyle {
  const FrameStyle({
    required this.id,
    required this.name,
    required this.backgroundColor,
    required this.gradientColors,
    required this.borderColor,
    required this.accentColor,
    required this.outerPadding,
    required this.borderWidth,
    required this.cornerRadius,
    this.assetPath,
    this.topExtraPadding = 0,
    this.bottomExtraPadding = 0,
    this.decorationType = FrameDecorationType.none,
  });

  final FrameStyleId id;
  final String name;
  final Color backgroundColor;
  final List<Color> gradientColors;
  final Color borderColor;
  final Color accentColor;
  final double outerPadding;
  final double borderWidth;
  final double cornerRadius;
  final String? assetPath;
  final double topExtraPadding;
  final double bottomExtraPadding;
  final FrameDecorationType decorationType;

  static const List<FrameStyle> catalog = [
    FrameStyle(
      id: FrameStyleId.none,
      name: 'Tanpa Bingkai',
      backgroundColor: Color(0xFFFFFFFF),
      gradientColors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
      borderColor: Colors.transparent,
      accentColor: Colors.transparent,
      outerPadding: 0,
      borderWidth: 0,
      cornerRadius: 0,
      decorationType: FrameDecorationType.none,
    ),
    FrameStyle(
      id: FrameStyleId.customColor,
      name: 'Warna Polos',
      backgroundColor: Color(0xFFFFFFFF),
      gradientColors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
      borderColor: Color(0xFF0284C7),
      accentColor: Color(0xFF0284C7),
      outerPadding: 16,
      borderWidth: 0,
      cornerRadius: 14,
      decorationType: FrameDecorationType.customColor,
    ),
    FrameStyle(
      id: FrameStyleId.customGradient,
      name: 'Gradasi Warna',
      backgroundColor: Color(0xFFE0F2FE),
      gradientColors: [Color(0xFF38BDF8), Color(0xFF818CF8)],
      borderColor: Color(0xFF0284C7),
      accentColor: Color(0xFF818CF8),
      outerPadding: 16,
      borderWidth: 0,
      cornerRadius: 14,
      decorationType: FrameDecorationType.customGradient,
    ),
    FrameStyle(
      id: FrameStyleId.warmWood,
      name: 'Sunset Glow',
      backgroundColor: Color(0xFFFF7E5F),
      gradientColors: [
        Color(0xFFFF6B6B),
        Color(0xFFFF9A76),
        Color(0xFFFED36A),
      ],
      borderColor: Color(0xFFFFE4C4),
      accentColor: Color(0xFFFFFFFF),
      outerPadding: 18,
      borderWidth: 1.2,
      cornerRadius: 16,
      assetPath: 'assets/frames/sunset_glow.png',
      decorationType: FrameDecorationType.sunsetGlow,
    ),
    FrameStyle(
      id: FrameStyleId.pastelBlue,
      name: 'Pastel Silk',
      backgroundColor: Color(0xFFC4B5FD),
      gradientColors: [
        Color(0xFFA7F3D0),
        Color(0xFFBAE6FD),
        Color(0xFFDDD6FE),
        Color(0xFFFBCFE8),
      ],
      borderColor: Color(0xFFFFFFFF),
      accentColor: Color(0xFFFFFFFF),
      outerPadding: 18,
      borderWidth: 1.2,
      cornerRadius: 18,
      assetPath: 'assets/frames/pastel_silk.png',
      decorationType: FrameDecorationType.pastelAurora,
    ),
    FrameStyle(
      id: FrameStyleId.softPink,
      name: 'Kayu Walnut',
      backgroundColor: Color(0xFF7B4B2A),
      gradientColors: [
        Color(0xFF9C6644),
        Color(0xFF7B4B2A),
        Color(0xFF5C351B),
      ],
      borderColor: Color(0xFF4A2A14),
      accentColor: Color(0xFFE6CCB2),
      outerPadding: 18,
      borderWidth: 1.5,
      cornerRadius: 12,
      assetPath: 'assets/frames/warm_wood.png',
      decorationType: FrameDecorationType.roseAesthetic,
    ),
    FrameStyle(
      id: FrameStyleId.floralGold,
      name: 'Luxury Gold',
      backgroundColor: Color(0xFF18181B),
      gradientColors: [
        Color(0xFF27272A),
        Color(0xFF18181B),
        Color(0xFF09090B),
      ],
      borderColor: Color(0xFFD4AF37),
      accentColor: Color(0xFFF6E27A),
      outerPadding: 18,
      borderWidth: 1.4,
      cornerRadius: 14,
      assetPath: 'assets/frames/luxury_gold.png',
      decorationType: FrameDecorationType.luxuryGold,
    ),
    FrameStyle(
      id: FrameStyleId.festiveGreen,
      name: 'Neon Pop',
      backgroundColor: Color(0xFF1E1B4B),
      gradientColors: [
        Color(0xFF4C1D95),
        Color(0xFF86198F),
        Color(0xFF0E7490),
      ],
      borderColor: Color(0xFF38BDF8),
      accentColor: Color(0xFFF472B6),
      outerPadding: 18,
      borderWidth: 2,
      cornerRadius: 18,
      decorationType: FrameDecorationType.neonPop,
    ),
    FrameStyle(
      id: FrameStyleId.polaroid,
      name: 'Film 35mm',
      backgroundColor: Color(0xFF1C1917),
      gradientColors: [Color(0xFF262320), Color(0xFF171412)],
      borderColor: Color(0xFF44403C),
      accentColor: Color(0xFFF59E0B),
      outerPadding: 12,
      topExtraPadding: 18,
      bottomExtraPadding: 34,
      borderWidth: 1,
      cornerRadius: 6,
      decorationType: FrameDecorationType.film35mm,
    ),
    FrameStyle(
      id: FrameStyleId.vintageCream,
      name: 'Polaroid Estetik',
      backgroundColor: Color(0xFFFAF8F3),
      gradientColors: [Color(0xFFFFFFFF), Color(0xFFF5F0E6)],
      borderColor: Color(0xFFE5DED2),
      accentColor: Color(0xFF78716C),
      outerPadding: 16,
      bottomExtraPadding: 38,
      borderWidth: 1,
      cornerRadius: 8,
      decorationType: FrameDecorationType.polaroidAesthetic,
    ),
    FrameStyle(
      id: FrameStyleId.marbleChic,
      name: 'Marble Chic',
      backgroundColor: Color(0xFFF8FAFC),
      gradientColors: [
        Color(0xFFFFFFFF),
        Color(0xFFF1F5F9),
        Color(0xFFE2E8F0),
      ],
      borderColor: Color(0xFFD4A5A5),
      accentColor: Color(0xFFC08497),
      outerPadding: 18,
      borderWidth: 1.2,
      cornerRadius: 14,
      assetPath: 'assets/frames/marble_gold.png',
      decorationType: FrameDecorationType.marbleChic,
    ),
    FrameStyle(
      id: FrameStyleId.confettiParty,
      name: 'Confetti Party',
      backgroundColor: Color(0xFFFFFBEB),
      gradientColors: [
        Color(0xFFFFFBEB),
        Color(0xFFFFF1F2),
        Color(0xFFECFEFF),
      ],
      borderColor: Color(0xFFF472B6),
      accentColor: Color(0xFFF59E0B),
      outerPadding: 20,
      borderWidth: 1.2,
      cornerRadius: 16,
      decorationType: FrameDecorationType.confettiParty,
    ),
    FrameStyle(
      id: FrameStyleId.sakuraGarden,
      name: 'Sakura Cat Air',
      backgroundColor: Color(0xFFFFF0F6),
      gradientColors: [
        Color(0xFFFFE4F0),
        Color(0xFFFFF7FA),
        Color(0xFFE0F2FE),
      ],
      borderColor: Color(0xFFF4A8C4),
      accentColor: Color(0xFFEC4899),
      outerPadding: 20,
      borderWidth: 1.2,
      cornerRadius: 16,
      assetPath: 'assets/frames/sakura_watercolor.png',
      decorationType: FrameDecorationType.sakuraGarden,
    ),
    FrameStyle(
      id: FrameStyleId.goldenLeaf,
      name: 'Botani Cat Air',
      backgroundColor: Color(0xFFF3F7F0),
      gradientColors: [
        Color(0xFFECFDF5),
        Color(0xFFF8FAF5),
        Color(0xFFFEF9E7),
      ],
      borderColor: Color(0xFF84A98C),
      accentColor: Color(0xFFD97706),
      outerPadding: 20,
      borderWidth: 1.2,
      cornerRadius: 16,
      assetPath: 'assets/frames/botanical_leaves.png',
      decorationType: FrameDecorationType.goldenLeaf,
    ),
    FrameStyle(
      id: FrameStyleId.loveHearts,
      name: 'Cinta Keluarga',
      backgroundColor: Color(0xFFFFF1F2),
      gradientColors: [
        Color(0xFFFFE4E6),
        Color(0xFFFFF5F5),
        Color(0xFFFFEDD5),
      ],
      borderColor: Color(0xFFFB7185),
      accentColor: Color(0xFFE11D48),
      outerPadding: 22,
      borderWidth: 1.5,
      cornerRadius: 20,
      decorationType: FrameDecorationType.loveHearts,
    ),
  ];

  static FrameStyle byId(FrameStyleId id) {
    return catalog.firstWhere(
      (f) => f.id == id,
      orElse: () => catalog.first,
    );
  }
}
