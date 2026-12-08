import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';

enum PhotoSlotAction {
  pickGallery,
  pickCamera,
  zoomIn,
  zoomOut,
  resetPosition,
  removePhoto,
}

/// Parent-friendly bottom sheet for choosing or managing a photo in a grid slot.
class PhotoSlotActionSheet extends StatelessWidget {
  const PhotoSlotActionSheet({
    super.key,
    required this.hasExistingPhoto,
  });

  final bool hasExistingPhoto;

  static Future<PhotoSlotAction?> show(
    BuildContext context, {
    required bool hasExistingPhoto,
  }) {
    return showModalBottomSheet<PhotoSlotAction>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => PhotoSlotActionSheet(
        hasExistingPhoto: hasExistingPhoto,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasExistingPhoto
                  ? AppStrings.slotSheetTitleEdit
                  : AppStrings.slotSheetTitlePick,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            _ActionTile(
              icon: Icons.photo_library_rounded,
              label: hasExistingPhoto
                  ? AppStrings.slotReplaceFromGallery
                  : AppStrings.slotPickFromGallery,
              color: AppColors.primary,
              onTap: () =>
                  Navigator.of(context).pop(PhotoSlotAction.pickGallery),
            ),
            const SizedBox(height: 10),
            _ActionTile(
              icon: Icons.camera_alt_rounded,
              label: AppStrings.slotTakeWithCamera,
              color: AppColors.primary,
              onTap: () =>
                  Navigator.of(context).pop(PhotoSlotAction.pickCamera),
            ),
            if (hasExistingPhoto) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.zoom_in_rounded,
                      label: AppStrings.slotZoomIn,
                      color: AppColors.primary,
                      onTap: () =>
                          Navigator.of(context).pop(PhotoSlotAction.zoomIn),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.zoom_out_rounded,
                      label: AppStrings.slotZoomOut,
                      color: AppColors.textPrimary,
                      onTap: () =>
                          Navigator.of(context).pop(PhotoSlotAction.zoomOut),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _ActionTile(
                icon: Icons.center_focus_strong_rounded,
                label: AppStrings.slotResetPosition,
                color: AppColors.textPrimary,
                onTap: () =>
                    Navigator.of(context).pop(PhotoSlotAction.resetPosition),
              ),
              const SizedBox(height: 10),
              _ActionTile(
                icon: Icons.delete_outline_rounded,
                label: AppStrings.slotRemovePhoto,
                color: AppColors.danger,
                onTap: () =>
                    Navigator.of(context).pop(PhotoSlotAction.removePhoto),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
