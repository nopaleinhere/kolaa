import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/core/widgets/kolaa_action_button.dart';
import 'package:kolaa/core/widgets/kolaa_labeled_icon_button.dart';
import 'package:kolaa/features/editor/view_model/editor_view_model.dart';

/// Floating semi-transparent bottom deck containing the studio quick-action bar
/// (Undo, Redo, Pratinjau), the active tool bottom sheet, and the 5-tab bar.
class EditorBottomDeck extends StatelessWidget {
  const EditorBottomDeck({
    super.key,
    required this.activeTool,
    required this.isExpanded,
    required this.canUndo,
    required this.canRedo,
    required this.onUndo,
    required this.onRedo,
    required this.onPreview,
    required this.onSelectTool,
    required this.toolPanel,
  });

  final EditorTool activeTool;
  final bool isExpanded;
  final bool canUndo;
  final bool canRedo;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onPreview;
  final ValueChanged<EditorTool> onSelectTool;
  final Widget toolPanel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Thumb-friendly studio bar: Undo, Redo, & Preview
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: LayoutBuilder(
            builder: (context, barConstraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: barConstraints.maxWidth,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _MiniBarAction(
                            icon: Icons.undo_rounded,
                            tooltip: AppStrings.undo,
                            onTap: canUndo ? onUndo : null,
                          ),
                          const SizedBox(width: 6),
                          _MiniBarAction(
                            icon: Icons.redo_rounded,
                            tooltip: AppStrings.redo,
                            onTap: canRedo ? onRedo : null,
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      KolaaActionButton(
                        label: AppStrings.previewButton,
                        icon: Icons.visibility_outlined,
                        tone: KolaaButtonTone.amber,
                        height: 32,
                        fontSize: 12,
                        iconSize: 15,
                        borderRadius: 10,
                        horizontalPadding: 11,
                        expand: false,
                        onTap: onPreview,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        // Semi-transparent bottom tool sheet (hidden when expanded)
        if (!isExpanded)
          Container(
            width: double.infinity,
            height: activeTool == EditorTool.grid ? 204 : null,
            constraints: const BoxConstraints(maxHeight: 204),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.86),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              border: const Border(
                top: BorderSide(color: AppColors.border, width: 0.8),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: toolPanel,
          ),
        // Semi-transparent 5-item bottom bar extending seamlessly into the system nav bar
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.94),
            border: const Border(
              top: BorderSide(color: AppColors.border, width: 0.8),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: KolaaLabeledIconButton(
                      icon: Icons.grid_view_rounded,
                      label: EditorTool.grid.label,
                      isSelected: !isExpanded && activeTool == EditorTool.grid,
                      onTap: () => onSelectTool(EditorTool.grid),
                    ),
                  ),
                  Expanded(
                    child: KolaaLabeledIconButton(
                      icon: Icons.filter_frames_rounded,
                      label: EditorTool.frame.label,
                      isSelected: !isExpanded && activeTool == EditorTool.frame,
                      onTap: () => onSelectTool(EditorTool.frame),
                    ),
                  ),
                  Expanded(
                    child: KolaaLabeledIconButton(
                      icon: Icons.text_fields_rounded,
                      label: EditorTool.text.label,
                      isSelected: !isExpanded && activeTool == EditorTool.text,
                      onTap: () => onSelectTool(EditorTool.text),
                    ),
                  ),
                  Expanded(
                    child: KolaaLabeledIconButton(
                      icon: Icons.emoji_emotions_rounded,
                      label: EditorTool.emoji.label,
                      isSelected: !isExpanded && activeTool == EditorTool.emoji,
                      onTap: () => onSelectTool(EditorTool.emoji),
                    ),
                  ),
                  Expanded(
                    child: KolaaLabeledIconButton(
                      icon: Icons.add_photo_alternate_rounded,
                      label: EditorTool.image.label,
                      isSelected: !isExpanded && activeTool == EditorTool.image,
                      onTap: () => onSelectTool(EditorTool.image),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniBarAction extends StatelessWidget {
  const _MiniBarAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled
                ? AppColors.textPrimary
                : AppColors.textSecondary.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}
