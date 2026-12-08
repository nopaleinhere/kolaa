import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class KolaaFontOption {
  const KolaaFontOption({
    required this.family,
    required this.label,
  });

  final String family;
  final String label;
}

/// Curated attractive Google Fonts for custom text overlays in Kolaa.
class FontCatalog {
  const FontCatalog._();

  static const List<KolaaFontOption> options = [
    KolaaFontOption(family: 'Poppins', label: 'Modern Rapi'),
    KolaaFontOption(family: 'Playfair Display', label: 'Elegan Klasik'),
    KolaaFontOption(family: 'Pacifico', label: 'Tulisan Tangan'),
    KolaaFontOption(family: 'Fredoka', label: 'Bulat Ceria'),
    KolaaFontOption(family: 'Lora', label: 'Majalah Cantik'),
    KolaaFontOption(family: 'Dancing Script', label: 'Kaligrafi'),
    KolaaFontOption(family: 'Montserrat', label: 'Tegas Tebal'),
    KolaaFontOption(family: 'Merriweather', label: 'Klasik Hangat'),
  ];

  /// Safely resolves a GoogleFont [TextStyle] with graceful fallback if fonts
  /// cannot be fetched (e.g. offline first launch or widget tests).
  static TextStyle resolveStyle({
    required String fontFamily,
    required double fontSize,
    required Color color,
    required bool isBold,
  }) {
    final weight = isBold ? FontWeight.w700 : FontWeight.w500;
    try {
      return GoogleFonts.getFont(
        fontFamily,
        fontSize: fontSize,
        color: color,
        fontWeight: weight,
      );
    } catch (_) {
      return TextStyle(
        fontSize: fontSize,
        color: color,
        fontWeight: weight,
      );
    }
  }
}
