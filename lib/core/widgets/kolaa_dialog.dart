import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/core/widgets/kolaa_action_button.dart';

enum KolaaDialogTone {
  primary,
  danger,
  success,
}

/// Unified, precision-aligned, parent-friendly dialog shell used across Kolaa.
/// Guarantees consistent spacing, typography, icon badges, and button heights
/// across every confirmation and feedback dialog in the app.
class KolaaDialog extends StatelessWidget {
  const KolaaDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
    this.tone = KolaaDialogTone.primary,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget actions;
  final KolaaDialogTone tone;

  Color get _badgeBg => switch (tone) {
        KolaaDialogTone.primary => AppColors.primaryLight,
        KolaaDialogTone.danger => const Color(0xFFFEE2E2),
        KolaaDialogTone.success => const Color(0xFFDCFCE7),
      };

  Color get _iconColor => switch (tone) {
        KolaaDialogTone.primary => AppColors.primary,
        KolaaDialogTone.danger => AppColors.danger,
        KolaaDialogTone.success => AppColors.success,
      };

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border, width: 0.9),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: _badgeBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: _iconColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.48,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 22),
              actions,
            ],
          ),
        ),
      ),
    );
  }
}

/// Consistent, clean action button styled for [KolaaDialog].
class KolaaDialogButton extends StatelessWidget {
  const KolaaDialogButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.isPrimary = false,
    this.isDestructive = false,
    this.isSoftPrimary = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool isPrimary;
  final bool isDestructive;
  final bool isSoftPrimary;

  @override
  Widget build(BuildContext context) {
    final KolaaButtonTone tone;
    final bool solid;
    if (isDestructive) {
      tone = KolaaButtonTone.danger;
      solid = true;
    } else if (isPrimary) {
      tone = KolaaButtonTone.primary;
      solid = true;
    } else if (isSoftPrimary) {
      tone = KolaaButtonTone.primary;
      solid = false;
    } else {
      tone = KolaaButtonTone.neutral;
      solid = false;
    }

    return KolaaActionButton(
      label: label,
      icon: icon,
      tone: tone,
      isSolid: solid,
      height: 46,
      fontSize: 14.5,
      iconSize: 19,
      horizontalPadding: 14,
      onTap: onTap,
    );
  }
}
