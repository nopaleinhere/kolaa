import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/core/widgets/kolaa_action_button.dart';
import 'package:kolaa/features/editor/data/models/canvas_overlay.dart';
import 'package:kolaa/features/editor/view/widgets/overlay_style_bar.dart';

/// Compact PicsArt-style bottom panel for adding/editing custom text overlays.
class TextToolPanel extends StatelessWidget {
  const TextToolPanel({
    super.key,
    required this.allTexts,
    required this.selectedText,
    required this.onSelectText,
    required this.onAddText,
    required this.onEditSelected,
    required this.onOpacityChanged,
    required this.onBehindFrameChanged,
  });

  final List<TextOverlayItem> allTexts;
  final TextOverlayItem? selectedText;
  final ValueChanged<String> onSelectText;
  final VoidCallback onAddText;
  final VoidCallback onEditSelected;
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
                  label: AppStrings.addTextButton,
                  icon: Icons.text_fields_rounded,
                  tone: KolaaButtonTone.violet,
                  height: 44,
                  onTap: onAddText,
                ),
              ),
              if (selectedText != null) ...[
                const SizedBox(width: 8),
                KolaaActionButton(
                  label: AppStrings.editTextButton,
                  icon: Icons.edit_outlined,
                  tone: KolaaButtonTone.amber,
                  height: 44,
                  expand: false,
                  onTap: onEditSelected,
                ),
              ],
            ],
          ),
          if (allTexts.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 30,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: allTexts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final item = allTexts[index];
                  final active = item.id == selectedText?.id;
                  return InkWell(
                    onTap: () => onSelectText(item.id),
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
                        item.behindFrame
                            ? AppStrings.withBehindSuffix(item.text)
                            : item.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
          if (selectedText != null)
            OverlayStyleBar(
              overlay: selectedText!,
              onOpacityChanged: onOpacityChanged,
              onBehindFrameChanged: onBehindFrameChanged,
            )
          else ...[
            const SizedBox(height: 8),
            const Text(
              AppStrings.textOverlayHint,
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
