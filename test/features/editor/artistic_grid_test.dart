import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kolaa/features/editor/data/models/collage_project.dart';
import 'package:kolaa/features/editor/data/models/grid_shape_style.dart';
import 'package:kolaa/features/editor/view/widgets/artistic_grid_paths.dart';
import 'package:kolaa/features/editor/view/widgets/collage_grid_canvas.dart';

void main() {
  group('ArtisticGridPaths geometry & hit-testing', () {
    test('honeycomb hexagons interlock equidistantly across all aspect ratios',
        () {
      const testSizes = [
        Size(300, 300), // 1:1
        Size(240, 300), // 4:5
        Size(180, 320), // 9:16
        Size(320, 180), // 16:9
      ];

      for (final size in testSizes) {
        final specs =
            ArtisticGridPaths.buildSlots(GridShapeStyle.honeycomb, size);
        expect(specs.length, 3);

        final d12 = (specs[0].labelCenter - specs[1].labelCenter).distance;
        final d13 = (specs[0].labelCenter - specs[2].labelCenter).distance;
        final d23 = (specs[1].labelCenter - specs[2].labelCenter).distance;

        // True equilateral interlocking triangle cluster
        expect(d12, closeTo(d13, 0.5));
        expect(d12, closeTo(d23, 0.5));

        // All hexagons stay strictly inside canvas bounds
        for (final spec in specs) {
          final b = spec.path.getBounds();
          expect(b.left, greaterThanOrEqualTo(-0.5));
          expect(b.top, greaterThanOrEqualTo(-0.5));
          expect(b.right, lessThanOrEqualTo(size.width + 0.5));
          expect(b.bottom, lessThanOrEqualTo(size.height + 0.5));
        }
      }
    });

    test('all artistic shapes match fixedSlotCount and contain their labelCenter',
        () {
      const size = Size(300, 360);
      for (final style in GridShapeStyle.values) {
        if (!style.isArtistic) continue;
        final specs = ArtisticGridPaths.buildSlots(style, size);
        expect(specs.length, style.fixedSlotCount, reason: style.name);
        for (int i = 0; i < specs.length; i++) {
          expect(
            specs[i].path.contains(specs[i].labelCenter),
            true,
            reason: '${style.name} slot $i labelCenter must be inside its path',
          );
        }
      }
    });

    testWidgets(
      'every slot in artistic shapes is independently tappable (no swallowed clicks)',
      (tester) async {
        const canvasSize = Size(300, 300);
        final stylesToTest =
            GridShapeStyle.values.where((s) => s.isArtistic).toList();

        for (final style in stylesToTest) {
          final tappedSlots = <int>[];
          final project = CollageProject.createNew()
              .copyWith(gridShape: style)
              .withSlotCount(style.fixedSlotCount);

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: canvasSize.width,
                    height: canvasSize.height,
                    child: CollageGridCanvas(
                      project: project,
                      selectedSlotIndex: null,
                      onSlotTap: tappedSlots.add,
                      onSlotTransform: (_, _, _, _) {},
                      onSwapSlots: (_, _) {},
                      onUpdateSplits: ({splitX, splitY, splitX2}) {},
                    ),
                  ),
                ),
              ),
            ),
          );

          final canvasTopLeft =
              tester.getTopLeft(find.byType(CollageGridCanvas));
          // CollageGridCanvas applies EdgeInsets.all(6) padding for artistic mode
          final innerSize =
              Size(canvasSize.width - 12, canvasSize.height - 12);
          final specs = ArtisticGridPaths.buildSlots(style, innerSize);

          for (int i = 0; i < specs.length; i++) {
            final tapPos =
                canvasTopLeft + const Offset(6, 6) + specs[i].labelCenter;
            await tester.tapAt(tapPos);
            await tester.pump();
          }

          expect(
            tappedSlots,
            List.generate(specs.length, (i) => i),
            reason: 'All slots in ${style.name} must respond to taps',
          );
        }
      },
    );
  });
}
