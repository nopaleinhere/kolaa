import 'package:material_ui/material_ui.dart';

/// Design tokens adapted from the user's KotoLog Light Theme:
/// crisp slate surfaces, pure white cards, sky-blue primary accent,
/// emerald success, amber pills, and high-contrast slate typography
/// tailored for older-adult readability.
class AppColors {
  const AppColors._();

  // Primary: KotoLog Sky Blue (Light Theme)
  static const Color primary = Color(0xFF0284C7);
  static const Color primaryLight = Color(0xFFE0F2FE);
  static const Color primaryDark = Color(0xFF0369A1);

  // Secondary / Amber Pill (KotoLog StreakPill)
  static const Color secondary = Color(0xFFB45309);
  static const Color secondaryLight = Color(0x24F59E0B);
  static const Color secondaryBorder = Color(0x59F59E0B);

  // KotoLog Light Slate Surfaces & Subtle Hairlines
  static const Color background = Color(0xFFF1F5F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFE2E8F0);
  static const Color border = Color(0x1A0F172A); // rgba(15, 23, 42, 0.10)

  // High-Contrast Slate Typography
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);

  // Semantic
  static const Color success = Color(0xFF059669);
  static const Color successLight = Color(0x24059669);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEE2E2);
}
