import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/features/editor/data/models/canvas_overlay.dart';

/// Compact opacity slider + "Belakang Bingkai" toggle shared by Text, Emoji,
/// and Image overlay panels whenever an overlay is selected.
class OverlayStyleBar extends StatelessWidget {
  const OverlayStyleBar({
    super.key,
    required this.overlay,
    required this.onOpacityChanged,
    required this.onBehindFrameChanged,
  });

  final CanvasOverlay overlay;
  final ValueChanged<double> onOpacityChanged;
  final ValueChanged<bool> onBehindFrameChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 0.8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Text(
                AppStrings.opacityLabel,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              Expanded(
                child: SizedBox(
                  height: 26,
                  child: Slider(
                    value: overlay.opacity.clamp(0.15, 1.0),
                    min: 0.15,
                    max: 1.0,
                    onChanged: onOpacityChanged,
                  ),
                ),
              ),
              SizedBox(
                width: 34,
                child: Text(
                  '${(overlay.opacity * 100).round()}%',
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
          const SizedBox(height: 4),
          Row(
            children: [
              const Text(
                AppStrings.layerPositionLabel,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              _LayerChip(
                label: AppStrings.layerFrontLabel,
                selected: !overlay.behindFrame,
                onTap: () => onBehindFrameChanged(false),
              ),
              const SizedBox(width: 6),
              _LayerChip(
                label: AppStrings.layerBehindGridLabel,
                selected: overlay.behindFrame,
                onTap: () => onBehindFrameChanged(true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LayerChip extends StatelessWidget {
  const _LayerChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
