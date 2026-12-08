import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/editor/view/widgets/collage_frame_container.dart';
import 'package:kolaa/features/editor/view/widgets/gradient_stop_slider.dart';

/// Decorative frame selector + custom solid/gradient (up to 3 colors + 3-dot
/// stop slider) & varied stroke styles (solid, dashed, dotted, double).
class FrameToolPanel extends StatelessWidget {
  const FrameToolPanel({
    super.key,
    required this.project,
    required this.onFrameSelected,
    required this.onUpdateCustomFrame,
  });

  final CollageProject project;
  final ValueChanged<FrameStyleId> onFrameSelected;
  final void Function({
    int? color1,
    int? color2,
    int? color3,
    int? gradientCount,
    double? stop1,
    double? stop2,
    double? stop3,
    bool? strokeEnabled,
    int? strokeColor,
    double? strokeWidth,
    FrameStrokeStyle? strokeStyle,
  }) onUpdateCustomFrame;

  static const List<int> _palette = [
    0xFFFFFFFF,
    0xFFF8FAFC,
    0xFF0F172A,
    0xFFE0F2FE,
    0xFF38BDF8,
    0xFF0284C7,
    0xFFFEF3C7,
    0xFFF59E0B,
    0xFFFCE7F3,
    0xFFEC4899,
    0xFFDCFCE7,
    0xFF059669,
    0xFFEDE9FE,
    0xFF7C3AED,
  ];

  @override
  Widget build(BuildContext context) {
    final isCustomSolid = project.frameId == FrameStyleId.customColor;
    final isCustomGradient = project.frameId == FrameStyleId.customGradient;
    final isCustom = isCustomSolid || isCustomGradient;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            AppStrings.framePanelTitle,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: FrameStyle.catalog.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final frame = FrameStyle.catalog[index];
                final isSelected = frame.id == project.frameId;

                return InkWell(
                  onTap: () => onFrameSelected(frame.id),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 86,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryLight
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color:
                            isSelected ? AppColors.primary : AppColors.border,
                        width: isSelected ? 1.4 : 0.8,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.topRight,
                          children: [
                            SizedBox(
                              width: 46,
                              height: 46,
                              child: CollageFrameContainer(
                                frameStyle: frame,
                                customColor1: project.customFrameColor1,
                                customColor2: project.customFrameColor2,
                                customColor3: project.customFrameColor3,
                                customGradientCount:
                                    project.customFrameGradientCount,
                                customStop1: project.customFrameStop1,
                                customStop2: project.customFrameStop2,
                                customStop3: project.customFrameStop3,
                                customStrokeEnabled:
                                    project.customFrameStrokeEnabled,
                                customStrokeColor:
                                    project.customFrameStrokeColor,
                                customStrokeWidth:
                                    project.customFrameStrokeWidth,
                                customStrokeStyle:
                                    project.customFrameStrokeStyle,
                                isMiniPreview: true,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                  child: const Icon(
                                    Icons.image_outlined,
                                    size: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                            if (isSelected)
                              Container(
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(2),
                                child: const Icon(
                                  Icons.check,
                                  size: 11,
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          frame.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            height: 1.15,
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
          if (isCustom) ...[
            if (isCustomGradient) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    AppStrings.gradientCountLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _OptionChip(
                    label: AppStrings.twoColorsLabel,
                    active: project.customFrameGradientCount == 2,
                    onTap: () => onUpdateCustomFrame(gradientCount: 2),
                  ),
                  const SizedBox(width: 6),
                  _OptionChip(
                    label: AppStrings.threeColorsLabel,
                    active: project.customFrameGradientCount == 3,
                    onTap: () => onUpdateCustomFrame(gradientCount: 3),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            _ColorRow(
              label: isCustomGradient
                  ? AppStrings.color1Label
                  : AppStrings.colorSingleLabel,
              selectedColor: project.customFrameColor1,
              colors: _palette,
              onSelect: (c) => onUpdateCustomFrame(color1: c),
            ),
            if (isCustomGradient) ...[
              const SizedBox(height: 8),
              _ColorRow(
                label: AppStrings.color2Label,
                selectedColor: project.customFrameColor2,
                colors: _palette,
                onSelect: (c) => onUpdateCustomFrame(color2: c),
              ),
              if (project.customFrameGradientCount == 3) ...[
                const SizedBox(height: 8),
                _ColorRow(
                  label: AppStrings.color3Label,
                  selectedColor: project.customFrameColor3,
                  colors: _palette,
                  onSelect: (c) => onUpdateCustomFrame(color3: c),
                ),
              ],
              const SizedBox(height: 8),
              const Text(
                AppStrings.gradientStopsHint,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              GradientStopSlider(
                colors: project.customFrameGradientCount == 3
                    ? [
                        Color(project.customFrameColor1),
                        Color(project.customFrameColor2),
                        Color(project.customFrameColor3),
                      ]
                    : [
                        Color(project.customFrameColor1),
                        Color(project.customFrameColor2),
                      ],
                stops: project.customFrameGradientCount == 3
                    ? [
                        project.customFrameStop1,
                        project.customFrameStop2,
                        project.customFrameStop3,
                      ]
                    : [
                        project.customFrameStop1,
                        project.customFrameStop3,
                      ],
                onStopChanged: (index, value) {
                  if (project.customFrameGradientCount == 3) {
                    if (index == 0) {
                      onUpdateCustomFrame(stop1: value);
                    } else if (index == 1) {
                      onUpdateCustomFrame(stop2: value);
                    } else {
                      onUpdateCustomFrame(stop3: value);
                    }
                  } else {
                    if (index == 0) {
                      onUpdateCustomFrame(stop1: value);
                    } else {
                      onUpdateCustomFrame(stop3: value);
                    }
                  }
                },
              ),
            ],
            const SizedBox(height: 6),
            // Stroke mode toggle + 4 stroke styles + color + thickness
            Row(
              children: [
                const Text(
                  AppStrings.strokeSectionTitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Switch.adaptive(
                  value: project.customFrameStrokeEnabled,
                  activeTrackColor: AppColors.primary,
                  onChanged: (v) => onUpdateCustomFrame(strokeEnabled: v),
                ),
              ],
            ),
            if (project.customFrameStrokeEnabled) ...[
              SizedBox(
                height: 28,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: FrameStrokeStyle.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final style = FrameStrokeStyle.values[index];
                    return _OptionChip(
                      label: style.label,
                      active: style == project.customFrameStrokeStyle,
                      onTap: () => onUpdateCustomFrame(strokeStyle: style),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              _ColorRow(
                label: AppStrings.strokeColorLabel,
                selectedColor: project.customFrameStrokeColor,
                colors: _palette,
                onSelect: (c) => onUpdateCustomFrame(strokeColor: c),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 28,
                child: Row(
                  children: [
                    const SizedBox(
                      width: 64,
                      child: Text(
                        AppStrings.strokeWidthLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: project.customFrameStrokeWidth.clamp(1.0, 14.0),
                        min: 1.0,
                        max: 14.0,
                        onChanged: (v) => onUpdateCustomFrame(strokeWidth: v),
                      ),
                    ),
                    SizedBox(
                      width: 34,
                      child: Text(
                        project.customFrameStrokeWidth.round().toString(),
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
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.border,
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _ColorRow extends StatelessWidget {
  const _ColorRow({
    required this.label,
    required this.selectedColor,
    required this.colors,
    required this.onSelect,
  });

  final String label;
  final int selectedColor;
  final List<int> colors;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 64,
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
          child: SizedBox(
            height: 28,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: colors.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final c = colors[index];
                final active = c == selectedColor;
                return GestureDetector(
                  onTap: () => onSelect(c),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active ? AppColors.primary : AppColors.border,
                        width: active ? 2.5 : 1.0,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
