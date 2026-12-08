import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/widgets/kolaa_dialog.dart';

enum ExportSuccessAction {
  goHome,
  keepEditing,
}

/// Warm, parent-friendly dialog shown after saving a collage to the Gallery.
class ExportSuccessDialog extends StatelessWidget {
  const ExportSuccessDialog({super.key});

  static Future<ExportSuccessAction?> show(BuildContext context) {
    return showDialog<ExportSuccessAction>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => const ExportSuccessDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KolaaDialog(
      icon: Icons.check_circle_rounded,
      tone: KolaaDialogTone.success,
      title: AppStrings.exportSuccessTitle,
      message: AppStrings.exportSuccessMessage,
      actions: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KolaaDialogButton(
            label: AppStrings.backToHome,
            icon: Icons.home_rounded,
            isPrimary: true,
            onTap: () => Navigator.of(context).pop(ExportSuccessAction.goHome),
          ),
          const SizedBox(height: 10),
          KolaaDialogButton(
            label: AppStrings.keepEditing,
            isSoftPrimary: true,
            onTap: () =>
                Navigator.of(context).pop(ExportSuccessAction.keepEditing),
          ),
        ],
      ),
    );
  }
}
