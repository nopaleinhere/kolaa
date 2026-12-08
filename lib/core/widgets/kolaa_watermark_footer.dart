import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';

/// Kotolog-family brand watermark footer placed at the bottom of primary views.
class KolaaWatermarkFooter extends StatelessWidget {
  const KolaaWatermarkFooter({
    super.key,
    this.padding = const EdgeInsets.fromLTRB(16, 22, 16, 4),
  });

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        children: [
          Text(
            AppStrings.appName,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.textSecondary.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.appTagline,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary.withValues(alpha: 0.56),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            AppStrings.appVersionLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary.withValues(alpha: 0.50),
            ),
          ),
        ],
      ),
    );
  }
}
