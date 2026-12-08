import 'package:kolaa/features/editor/data/models/frame_style.dart';
import 'package:kolaa/features/editor/data/models/grid_layout_type.dart';

/// Ready-to-use collage template shown in the Home visual catalog so parents
/// can start editing with a curated layout + frame in a single tap.
class CollageTemplate {
  const CollageTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.layoutType,
    required this.frameId,
  });

  final String id;
  final String title;
  final String subtitle;
  final GridLayoutType layoutType;
  final FrameStyleId frameId;

  static const List<CollageTemplate> featured = [
    CollageTemplate(
      id: 'keluarga_polaroid',
      title: 'Kenangan Keluarga',
      subtitle: '4 Foto • Polaroid Estetik',
      layoutType: GridLayoutType.fourSquare,
      frameId: FrameStyleId.vintageCream,
    ),
    CollageTemplate(
      id: 'taman_sakura',
      title: 'Taman Sakura',
      subtitle: '3 Foto • Bunga Sakura',
      layoutType: GridLayoutType.threeTopOne,
      frameId: FrameStyleId.sakuraGarden,
    ),
    CollageTemplate(
      id: 'cinta_keluarga',
      title: 'Cinta Keluarga',
      subtitle: '2 Foto • Hati Hangat',
      layoutType: GridLayoutType.twoVertical,
      frameId: FrameStyleId.loveHearts,
    ),
    CollageTemplate(
      id: 'retro_35mm',
      title: 'Momen Retro',
      subtitle: '3 Foto • Film 35mm',
      layoutType: GridLayoutType.threeLeftOne,
      frameId: FrameStyleId.polaroid,
    ),
    CollageTemplate(
      id: 'sunset_hangat',
      title: 'Sunset Hangat',
      subtitle: '4 Foto • Sunset Glow',
      layoutType: GridLayoutType.fourSquare,
      frameId: FrameStyleId.warmWood,
    ),
    CollageTemplate(
      id: 'daun_tropis',
      title: 'Asri & Segar',
      subtitle: '2 Foto • Daun Tropis',
      layoutType: GridLayoutType.twoHorizontal,
      frameId: FrameStyleId.goldenLeaf,
    ),
  ];
}
