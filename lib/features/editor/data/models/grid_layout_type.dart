/// Supported photo grid layouts in Kolaa.
enum GridLayoutType {
  twoVertical(
    id: 'two_vertical',
    label: '2 Foto (Kiri-Kanan)',
    slotCount: 2,
  ),
  twoHorizontal(
    id: 'two_horizontal',
    label: '2 Foto (Atas-Bawah)',
    slotCount: 2,
  ),
  threeTopOne(
    id: 'three_top_one',
    label: '3 Foto (1 Atas, 2 Bawah)',
    slotCount: 3,
  ),
  threeLeftOne(
    id: 'three_left_one',
    label: '3 Foto (1 Kiri, 2 Kanan)',
    slotCount: 3,
  ),
  fourSquare(
    id: 'four_square',
    label: '4 Foto (2x2)',
    slotCount: 4,
  ),
  sixGrid(
    id: 'six_grid',
    label: '6 Foto (2x3)',
    slotCount: 6,
  );

  const GridLayoutType({
    required this.id,
    required this.label,
    required this.slotCount,
  });

  final String id;
  final String label;
  final int slotCount;

  static GridLayoutType fromId(String? id) {
    return GridLayoutType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => GridLayoutType.fourSquare,
    );
  }
}
