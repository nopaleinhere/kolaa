import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/theme/app_colors.dart';
import 'package:kolaa/features/editor/data/models/grid_layout_type.dart';

/// Visual miniature diagram of a [GridLayoutType] so older adults can
/// immediately see how photos will be arranged without guessing.
class GridLayoutPreview extends StatelessWidget {
  const GridLayoutPreview({
    super.key,
    required this.layoutType,
    this.size = 56,
    this.cellColor,
    this.borderColor,
    this.backgroundColor,
  });

  final GridLayoutType layoutType;
  final double size;
  final Color? cellColor;
  final Color? borderColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.surfaceVariant;
    final cell = cellColor ?? AppColors.primary.withValues(alpha: 0.25);
    final border = borderColor ?? AppColors.primary;

    Widget box() => Expanded(
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: cell,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: border, width: 1.2),
            ),
          ),
        );

    Widget content;
    switch (layoutType) {
      case GridLayoutType.twoVertical:
        content = Row(children: [box(), box()]);
      case GridLayoutType.twoHorizontal:
        content = Column(children: [box(), box()]);
      case GridLayoutType.threeTopOne:
        content = Column(
          children: [
            box(),
            Expanded(child: Row(children: [box(), box()])),
          ],
        );
      case GridLayoutType.threeLeftOne:
        content = Row(
          children: [
            box(),
            Expanded(child: Column(children: [box(), box()])),
          ],
        );
      case GridLayoutType.fourSquare:
        content = Column(
          children: [
            Expanded(child: Row(children: [box(), box()])),
            Expanded(child: Row(children: [box(), box()])),
          ],
        );
      case GridLayoutType.sixGrid:
        content = Column(
          children: [
            Expanded(child: Row(children: [box(), box(), box()])),
            Expanded(child: Row(children: [box(), box(), box()])),
          ],
        );
    }

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border.withValues(alpha: 0.5), width: 1.2),
      ),
      child: content,
    );
  }
}
