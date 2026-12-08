import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/features/editor/data/icon_catalog.dart';
import 'package:kolaa/features/editor/data/models/canvas_overlay.dart';
import 'package:kolaa/features/editor/view/widgets/overlay_style_bar.dart';

/// Compact PicsArt-style bottom panel for Emoji & Icons with live color updates.
class EmojiToolPanel extends StatefulWidget {
  const EmojiToolPanel({
    super.key,
    required this.allEmojis,
    required this.selectedEmoji,
    required this.onSelectEmoji,
    required this.onAddEmoji,
    required this.onAddIcon,
    required this.onIconColorChanged,
    required this.onOpacityChanged,
    required this.onBehindFrameChanged,
  });

  final List<EmojiOverlayItem> allEmojis;
  final EmojiOverlayItem? selectedEmoji;
  final ValueChanged<String> onSelectEmoji;
  final ValueChanged<String> onAddEmoji;
  final void Function(int iconCodePoint, int colorValue) onAddIcon;
  final ValueChanged<int> onIconColorChanged;
  final ValueChanged<double> onOpacityChanged;
  final ValueChanged<bool> onBehindFrameChanged;

  @override
  State<EmojiToolPanel> createState() => _EmojiToolPanelState();
}

class _EmojiToolPanelState extends State<EmojiToolPanel> {
  bool _showIcons = false;
  int _selectedIconColor = 0xFF0F766E;

  static const List<int> _iconColors = [
    0xFF0F766E,
    0xFFB91C1C,
    0xFFD97706,
    0xFF1D4ED8,
    0xFFDB2777,
    0xFF7E22CE,
    0xFF1C1917,
    0xFFFFFFFF,
  ];

  @override
  void didUpdateWidget(covariant EmojiToolPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selected = widget.selectedEmoji;
    if (selected != null && selected.isIcon) {
      _selectedIconColor = selected.colorValue;
    }
  }

  void _selectColor(int colorVal) {
    setState(() => _selectedIconColor = colorVal);
    widget.onIconColorChanged(colorVal);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SegmentTab(
                label: AppStrings.emojiTabLabel,
                isSelected: !_showIcons,
                onTap: () => setState(() => _showIcons = false),
              ),
              const SizedBox(width: 8),
              _SegmentTab(
                label: AppStrings.iconTabLabel,
                isSelected: _showIcons,
                onTap: () => setState(() => _showIcons = true),
              ),
            ],
          ),
          if (_showIcons) ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const Text(
                    AppStrings.iconColorLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  for (final c in _iconColors)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => _selectColor(c),
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Color(c),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedIconColor == c
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: _selectedIconColor == c ? 2.5 : 1.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            height: 58,
            child: _showIcons
                ? ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: IconCatalog.icons.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final opt = IconCatalog.icons[index];
                      return InkWell(
                        onTap: () => widget.onAddIcon(
                          opt.icon.codePoint,
                          _selectedIconColor,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 58,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.border,
                              width: 0.8,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                opt.icon,
                                size: 24,
                                color: _selectedIconColor == 0xFFFFFFFF
                                    ? AppColors.textPrimary
                                    : Color(_selectedIconColor),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                opt.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: IconCatalog.emojis.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final emoji = IconCatalog.emojis[index];
                      return InkWell(
                        onTap: () => widget.onAddEmoji(emoji),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.border,
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (widget.allEmojis.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 30,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.allEmojis.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final item = widget.allEmojis[index];
                  final active = item.id == widget.selectedEmoji?.id;
                  return InkWell(
                    onTap: () => widget.onSelectEmoji(item.id),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.isIcon)
                            Icon(
                              IconCatalog.resolveIcon(item.iconCodePoint),
                              size: 16,
                              color:
                                  active ? Colors.white : Color(item.colorValue),
                            )
                          else
                            Text(
                              item.emoji ?? '❤️',
                              style: const TextStyle(fontSize: 14),
                            ),
                          if (item.behindFrame) ...[
                            const SizedBox(width: 4),
                            Text(
                              AppStrings.behindShortLabel,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: active
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          if (widget.selectedEmoji != null)
            OverlayStyleBar(
              overlay: widget.selectedEmoji!,
              onOpacityChanged: widget.onOpacityChanged,
              onBehindFrameChanged: widget.onBehindFrameChanged,
            ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
