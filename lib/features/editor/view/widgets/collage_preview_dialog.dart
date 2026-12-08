import 'package:material_ui/material_ui.dart';

import 'package:kolaa/core/constants/app_strings.dart';
import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/editor/view/widgets/collage_frame_container.dart';
import 'package:kolaa/features/editor/view/widgets/collage_grid_canvas.dart';
import 'package:kolaa/features/editor/view/widgets/collage_overlay_layer.dart';
import 'package:kolaa/features/editor/view/widgets/movable_grid_wrapper.dart';

/// Full-screen dark preview modal with pinch-zoom/pan and a minimal X close icon.
class CollagePreviewDialog extends StatelessWidget {
  const CollagePreviewDialog({
    super.key,
    required this.project,
    required this.frameStyle,
  });

  final CollageProject project;
  final FrameStyle frameStyle;

  static Future<void> show(
    BuildContext context, {
    required CollageProject project,
    required FrameStyle frameStyle,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.90),
      builder: (_) => CollagePreviewDialog(
        project: project,
        frameStyle: frameStyle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final useTransparentBg = frameStyle.id == FrameStyleId.none &&
        !project.gridShape.isArtistic &&
        project.spacing <= 0.5 &&
        project.cornerRadius > 0;

    return Dialog.fullscreen(
      backgroundColor: Colors.transparent,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    AppStrings.previewTitle,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: AppStrings.close,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.5,
                boundaryMargin: const EdgeInsets.all(120),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: AspectRatio(
                      aspectRatio: project.aspectRatio,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          frameStyle.cornerRadius,
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CollageFrameContainer(
                              frameStyle: frameStyle,
                              transparentBackground: useTransparentBg,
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
                              behindFrameOverlays: CollageOverlayLayer(
                                overlays: project.overlays
                                    .where((o) => o.behindFrame)
                                    .toList(),
                                selectedOverlayId: null,
                                isExportMode: true,
                                onSelectOverlay: (_) {},
                                onTransformOverlay: (_, _, _, _, _) {},
                                onRemoveOverlay: (_) {},
                                onEditTextOverlay: (_) {},
                              ),
                              child: MovableGridWrapper(
                                gridScale: project.gridScale,
                                gridOffsetX: project.gridOffsetX,
                                gridOffsetY: project.gridOffsetY,
                                isMovingGrid: false,
                                onTransform: (_, _, _) {},
                                child: CollageGridCanvas(
                                  project: project,
                                  selectedSlotIndex: null,
                                  hasFrameShadow:
                                      frameStyle.id != FrameStyleId.none,
                                  isExportMode: true,
                                  onSlotTap: (_) {},
                                  onSlotTransform: (_, _, _, _) {},
                                  onSwapSlots: (_, _) {},
                                  onUpdateSplits: ({
                                    splitX,
                                    splitY,
                                    splitX2,
                                  }) {},
                                ),
                              ),
                            ),
                            CollageOverlayLayer(
                              overlays: project.overlays
                                  .where((o) => !o.behindFrame)
                                  .toList(),
                              selectedOverlayId: null,
                              isExportMode: true,
                              onSelectOverlay: (_) {},
                              onTransformOverlay: (_, _, _, _, _) {},
                              onRemoveOverlay: (_) {},
                              onEditTextOverlay: (_) {},
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
