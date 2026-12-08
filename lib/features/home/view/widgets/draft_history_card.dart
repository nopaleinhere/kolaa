import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/core/widgets/kolaa_action_button.dart';
import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/home/view/widgets/grid_layout_preview.dart';

/// Card representing a saved or unsaved collage edit in the Home history list.
class DraftHistoryCard extends StatelessWidget {
  const DraftHistoryCard({
    super.key,
    required this.project,
    required this.onContinue,
    required this.onDelete,
  });

  final CollageProject project;
  final VoidCallback onContinue;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final frame = FrameStyle.byId(project.frameId);
    final isSaved = project.isSavedToGallery;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildThumbnail(frame),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatusBadge(isSaved: isSaved),
                      const SizedBox(height: 8),
                      Text(
                        project.title,
                        style: textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.photoSummary(
                          project.filledPhotoCount,
                          project.layoutType.slotCount,
                          frame.name,
                        ),
                        style: textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${AppStrings.lastEditedPrefix} ${_formatDate(project.updatedAt)}',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: KolaaActionButton(
                    label: AppStrings.continueEdit,
                    icon: Icons.edit_outlined,
                    tone: KolaaButtonTone.primary,
                    onTap: onContinue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: KolaaActionButton(
                    label: AppStrings.delete,
                    icon: Icons.delete_outline_rounded,
                    tone: KolaaButtonTone.danger,
                    horizontalPadding: 10,
                    onTap: onDelete,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(FrameStyle frame) {
    final thumbPath = project.thumbnailPath;
    if (thumbPath != null && File(thumbPath).existsSync()) {
      return Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 0.8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11.2),
          child: Image.file(
            File(thumbPath),
            key: ValueKey(
              '${thumbPath}_${project.updatedAt.millisecondsSinceEpoch}',
            ),
            width: 80,
            height: 80,
            cacheWidth: 256,
            gaplessPlayback: true,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    return GridLayoutPreview(
      layoutType: project.layoutType,
      size: 80,
      backgroundColor: frame.backgroundColor,
      borderColor: frame.borderColor == Colors.transparent
          ? AppColors.primary
          : frame.borderColor,
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');

    final isSameDay =
        now.year == date.year && now.month == date.month && now.day == date.day;
    if (isSameDay) {
      return AppStrings.todayTime(hh, mm);
    }

    const months = AppStrings.shortMonths;
    return '${date.day} ${months[date.month - 1]} ${date.year}, $hh:$mm';
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isSaved});

  final bool isSaved;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isSaved ? const Color(0xFFDCFCE7) : AppColors.secondaryLight;
    final fgColor = isSaved ? AppColors.success : AppColors.secondary;
    final label = isSaved ? AppStrings.statusSaved : AppStrings.statusDraft;
    final icon = isSaved ? Icons.check_circle_rounded : Icons.history_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fgColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}
