import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/theme/app_colors.dart';

/// Premium gradient hero CTA button with frosted icon badge, soft colored glow,
/// and crisp forward affordance tailored for Kolaa's studio aesthetic.
class KolaaPrimaryButton extends StatelessWidget {
  const KolaaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final fg = foregroundColor ?? Colors.white;
    final isDisabled = onPressed == null || isLoading;
    final useGradient = backgroundColor == null;

    return Opacity(
      opacity: isDisabled ? 0.65 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          gradient: useGradient
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0EA5E9),
                    AppColors.primary,
                    AppColors.primaryDark,
                  ],
                )
              : null,
          color: useGradient ? null : backgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.28),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (backgroundColor ?? AppColors.primary)
                  .withValues(alpha: 0.30),
              blurRadius: 14,
              spreadRadius: -2,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: isDisabled ? null : onPressed,
            borderRadius: BorderRadius.circular(14),
            splashColor: Colors.white.withValues(alpha: 0.18),
            highlightColor: Colors.white.withValues(alpha: 0.08),
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: isLoading
                  ? Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: fg,
                        ),
                      ),
                    )
                  : Row(
                      children: [
                        if (icon != null) ...[
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(icon, size: 18, color: fg),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.1,
                              color: fg,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 19,
                          color: fg.withValues(alpha: 0.90),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
