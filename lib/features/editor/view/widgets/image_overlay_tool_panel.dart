import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/core/widgets/kolaa_action_button.dart';
import 'package:kolaa/features/editor/data/models/canvas_overlay.dart';
import 'package:kolaa/features/editor/view/widgets/overlay_style_bar.dart';

/// Compact PicsArt-style bottom panel for pasting extra image overlays.
class ImageOverlayToolPanel extends StatelessWidget {
  const ImageOverlayToolPanel({
    super.key,
    required this.allImages,
    required this.selectedImage,
    required this.onSelectImage,
    required this.onPickGallery,
    required this.onPickCamera,
    required this.onOpacityChanged,
    required this.onBehindFrameChanged,
  });

  final List<ImageOverlayItem> allImages;
  final ImageOverlayItem? selectedImage;
  final ValueChanged<String> onSelectImage;
  final VoidCallback onPickGallery;
  final VoidCallback onPickCamera;
  final ValueChanged<double> onOpacityChanged;
  final ValueChanged<bool> onBehindFrameChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: KolaaActionButton(
                  label: AppStrings.fromGalleryButton,
                  icon: Icons.photo_library_outlined,
                  tone: KolaaButtonTone.primary,
                  height: 44,
                  onTap: onPickGallery,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: KolaaActionButton(
                  label: AppStrings.fromCameraButton,
                  icon: Icons.camera_alt_outlined,
                  tone: KolaaButtonTone.success,
                  height: 44,
                  onTap: onPickCamera,
                ),
              ),
            ],
          ),
          if (allImages.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 30,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: allImages.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final item = allImages[index];
                  final active = item.id == selectedImage?.id;
                  return InkWell(
                    onTap: () => onSelectImage(item.id),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.primary
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              active ? AppColors.primary : AppColors.border,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        AppStrings.imageOverlayLabel(
                          index,
                          isBehind: item.behindFrame,
                        ),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          if (selectedImage != null)
            OverlayStyleBar(
              overlay: selectedImage!,
              onOpacityChanged: onOpacityChanged,
              onBehindFrameChanged: onBehindFrameChanged,
            )
          else ...[
            const SizedBox(height: 8),
            const Text(
              AppStrings.imageOverlayHint,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
