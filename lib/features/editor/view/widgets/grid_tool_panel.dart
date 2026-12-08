import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/core/widgets/kolaa_action_button.dart';
import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/editor/data/models/grid_layout_type.dart';
import 'package:kolaa/features/editor/data/models/grid_shape_style.dart';
import 'package:kolaa/features/editor/view/widgets/artistic_grid_paths.dart';
import 'package:kolaa/features/home/view/widgets/grid_layout_preview.dart';

/// Compact PicsArt-style bottom panel for grid shapes & rectangular grid options.
/// When an artistic shape is active, manual layout count, spacing, and corner
/// controls are hidden because the artistic composition is fixed & curated.
class GridToolPanel extends StatelessWidget {
  const GridToolPanel({
    super.key,
    required this.project,
    required this.isMovingGrid,
    required this.onToggleMoveGrid,
    required this.onGridScaleChanged,
    required this.onGridShapeChanged,
    required this.onLayoutChanged,
    required this.onAspectRatioChanged,
    required this.onSpacingChanged,
    required this.onCornerRadiusChanged,
    required this.onResetSplits,
  });

  final CollageProject project;
  final bool isMovingGrid;
  final VoidCallback onToggleMoveGrid;
  final ValueChanged<double> onGridScaleChanged;
  final ValueChanged<GridShapeStyle> onGridShapeChanged;
  final ValueChanged<GridLayoutType> onLayoutChanged;
  final ValueChanged<double> onAspectRatioChanged;
  final ValueChanged<double> onSpacingChanged;
  final ValueChanged<double> onCornerRadiusChanged;
  final VoidCallback onResetSplits;

  static const _ratios = [
    (label: '1:1', value: 1.0),
    (label: '4:5', value: 0.8),
    (label: '4:3', value: 4 / 3),
  ];

  @override
  Widget build(BuildContext context) {
    final isArtistic = project.gridShape.isArtistic;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pinned header: title + ratio + reset (never scrolls away)
          Row(
            children: [
              const Expanded(
                child: Text(
                  AppStrings.gridPanelTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              for (final ratio in _ratios) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 5),
                  child: InkWell(
                    onTap: () => onAspectRatioChanged(ratio.value),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: (project.aspectRatio - ratio.value).abs() < 0.02
                            ? AppColors.primary
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color:
                              (project.aspectRatio - ratio.value).abs() < 0.02
                                  ? AppColors.primary
                                  : AppColors.border,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        ratio.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color:
                              (project.aspectRatio - ratio.value).abs() < 0.02
                                  ? Colors.white
                                  : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 5),
              InkWell(
                onTap: onResetSplits,
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    AppStrings.reset,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Scrollable content below the pinned header
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Visual artistic grid shape selector (11 options with live miniature previews)
                  SizedBox(
                    height: 68,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: GridShapeStyle.values.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final shape = GridShapeStyle.values[index];
                        final active = shape == project.gridShape;
                        return InkWell(
                          onTap: () => onGridShapeChanged(shape),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 76,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primaryLight
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: active
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: active ? 1.4 : 0.8,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ArtisticGridPreview(
                                  style: shape,
                                  size: 32,
                                  isSelected: active,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  shape.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: active
                                        ? AppColors.primaryDark
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Manual grid count, spacing, and corner controls ONLY for Grid Biasa
                  if (!isArtistic) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 62,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: GridLayoutType.values.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final layout = GridLayoutType.values[index];
                          final isSelected = layout == project.layoutType;
                          return InkWell(
                            onTap: () => onLayoutChanged(layout),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: 72,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryLight
                                    : AppColors.background,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: isSelected ? 1.4 : 0.8,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  GridLayoutPreview(
                                    layoutType: layout,
                                    size: 28,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppStrings.photoCount(layout.slotCount),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? AppColors.primaryDark
                                          : AppColors.textPrimary,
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
                  const SizedBox(height: 4),
                  _SliderRow(
                    label: AppStrings.gridScaleLabel,
                    value: project.gridScale * 100,
                    min: 45,
                    max: 100,
                    suffix: '%',
                    onChanged: (v) => onGridScaleChanged(v / 100),
                  ),
                  if (!isArtistic) ...[
                    _SliderRow(
                      label: AppStrings.gridSpacingLabel,
                      value: project.spacing,
                      min: 0,
                      max: 24,
                      onChanged: onSpacingChanged,
                    ),
                    _SliderRow(
                      label: AppStrings.gridCornerLabel,
                      value: project.cornerRadius,
                      min: 0,
                      max: 28,
                      onChanged: onCornerRadiusChanged,
                    ),
                  ],
                  const SizedBox(height: 8),
                  KolaaActionButton(
                    label: isMovingGrid
                        ? AppStrings.doneMoveGridButton
                        : AppStrings.moveGridButton,
                    icon: isMovingGrid
                        ? Icons.check_rounded
                        : Icons.open_with_rounded,
                    tone: isMovingGrid
                        ? KolaaButtonTone.success
                        : KolaaButtonTone.amber,
                    isSolid: isMovingGrid,
                    height: 40,
                    fontSize: 13,
                    onTap: onToggleMoveGrid,
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.suffix = '',
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 34,
            child: Text(
              '${value.round()}$suffix',
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
