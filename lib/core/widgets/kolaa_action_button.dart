import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/theme/app_colors.dart';

/// Semantic color tones so every distinct function in Kolaa has its own
/// recognizable, harmonious color while keeping one unified button aesthetic.
enum KolaaButtonTone {
  /// Primary / Continue / Gallery / Save (Sky Blue)
  primary,

  /// Camera / Done / Success (Emerald Green)
  success,

  /// Preview / Move Grid / Edit (Warm Amber)
  amber,

  /// Add Text / Creative Accent (Soft Violet)
  violet,

  /// Delete / Destructive (Rose Red)
  danger,

  /// Cancel / Reset / Neutral (Cool Slate)
  neutral,
}

/// Unified, aesthetic button used across Kolaa (screens, bottom sheets, dialogs).
/// Supports soft-tinted (default) and solid filled variants with identical
/// geometry, borders, and typography.
class KolaaActionButton extends StatelessWidget {
  const KolaaActionButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.tone = KolaaButtonTone.primary,
    this.isSolid = false,
    this.height = 42,
    this.fontSize = 13.5,
    this.iconSize = 17,
    this.borderRadius = 12,
    this.horizontalPadding = 12,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final KolaaButtonTone tone;
  final bool isSolid;
  final double height;
  final double fontSize;
  final double iconSize;
  final double borderRadius;
  final double horizontalPadding;
  final bool expand;

  (Color bg, Color fg, Color? border) _resolveColors() {
    if (isSolid) {
      return switch (tone) {
        KolaaButtonTone.primary => (AppColors.primary, Colors.white, null),
        KolaaButtonTone.success => (AppColors.success, Colors.white, null),
        KolaaButtonTone.amber => (const Color(0xFFD97706), Colors.white, null),
        KolaaButtonTone.violet => (const Color(0xFF7C3AED), Colors.white, null),
        KolaaButtonTone.danger => (AppColors.danger, Colors.white, null),
        KolaaButtonTone.neutral => (AppColors.textPrimary, Colors.white, null),
      };
    }

    return switch (tone) {
      KolaaButtonTone.primary => (
          AppColors.primaryLight,
          AppColors.primaryDark,
          AppColors.primary.withValues(alpha: 0.24),
        ),
      KolaaButtonTone.success => (
          const Color(0xFFDCFCE7),
          const Color(0xFF15803D),
          AppColors.success.withValues(alpha: 0.24),
        ),
      KolaaButtonTone.amber => (
          const Color(0xFFFEF3C7),
          const Color(0xFFB45309),
          const Color(0xFFD97706).withValues(alpha: 0.26),
        ),
      KolaaButtonTone.violet => (
          const Color(0xFFEDE9FE),
          const Color(0xFF6D28D9),
          const Color(0xFF7C3AED).withValues(alpha: 0.24),
        ),
      KolaaButtonTone.danger => (
          AppColors.danger.withValues(alpha: 0.09),
          AppColors.danger,
          AppColors.danger.withValues(alpha: 0.22),
        ),
      KolaaButtonTone.neutral => (
          AppColors.background,
          AppColors.textPrimary,
          AppColors.border,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _resolveColors();
    final isDisabled = onTap == null;

    final inner = Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: border != null ? Border.all(color: border, width: 1) : null,
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: iconSize, color: fg),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );

    return Opacity(
      opacity: isDisabled ? 0.5 : 1.0,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: inner,
        ),
      ),
    );
  }
}
