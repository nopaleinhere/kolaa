import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/editor/view/widgets/collage_frame_container.dart';
import 'package:kolaa/features/home/data/collage_template.dart';
import 'package:kolaa/features/home/view/widgets/grid_layout_preview.dart';

/// Horizontal catalog of ready-to-use collage templates on HomeScreen.
class TemplateCatalogCard extends StatelessWidget {
  const TemplateCatalogCard({
    super.key,
    required this.onChooseGrid,
    required this.onOpenTemplate,
  });

  final VoidCallback onChooseGrid;
  final ValueChanged<CollageTemplate> onOpenTemplate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  AppStrings.templateSectionTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onChooseGrid,
                child: const Text(
                  AppStrings.chooseGrid,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            AppStrings.templateSectionSubtitle,
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 138,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: CollageTemplate.featured.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final template = CollageTemplate.featured[index];
                final frame = FrameStyle.byId(template.frameId);
                return InkWell(
                  onTap: () => onOpenTemplate(template),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 112,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 68,
                          height: 68,
                          child: CollageFrameContainer(
                            frameStyle: frame,
                            isMiniPreview: true,
                            child: Center(
                              child: GridLayoutPreview(
                                layoutType: template.layoutType,
                                size: 42,
                                backgroundColor: Colors.transparent,
                                borderColor: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          template.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.photoCount(template.layoutType.slotCount),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
