import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/widgets/kolaa_dialog.dart';

/// Friendly, precision-aligned confirmation dialog tailored for older adults.
class KolaaConfirmDialog extends StatelessWidget {
  const KolaaConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel = AppStrings.cancel,
    this.isDestructive = false,
    this.icon,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;
  final IconData? icon;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = AppStrings.cancel,
    bool isDestructive = false,
    IconData? icon,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => KolaaConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
        icon: icon,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return KolaaDialog(
      icon: icon ??
          (isDestructive
              ? Icons.delete_outline_rounded
              : Icons.help_outline_rounded),
      tone: isDestructive ? KolaaDialogTone.danger : KolaaDialogTone.primary,
      title: title,
      message: message,
      actions: Row(
        children: [
          Expanded(
            child: KolaaDialogButton(
              label: cancelLabel,
              onTap: () => Navigator.of(context).pop(false),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: KolaaDialogButton(
              label: confirmLabel,
              isPrimary: !isDestructive,
              isDestructive: isDestructive,
              onTap: () => Navigator.of(context).pop(true),
            ),
          ),
        ],
      ),
    );
  }
}
