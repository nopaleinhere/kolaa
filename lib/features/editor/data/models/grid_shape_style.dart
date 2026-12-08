/// Grid composition modes: either the standard adjustable rectangular grid
/// ([rectangle]) or one of 10 fixed, aesthetic geometric collage compositions
/// inspired by PicsArt / PhotoGrid.
enum GridShapeStyle {
  rectangle('Grid Biasa', 4),
  fanRays('Kipas', 3),
  diagonalSlices('Diagonal', 3),
  crossX('Silang X', 4),
  diamondCenter('Berlian', 5),
  chevronV('Panah V', 3),
  circleCenter('Lingkaran', 3),
  tripleArch('3 Lengkung', 3),
  honeycomb('Sarang Lebah', 3),
  heartInset('Hati', 2),
  slantedTrio('Miring', 3);

  const GridShapeStyle(this.label, this.fixedSlotCount);
  final String label;
  final int fixedSlotCount;

  bool get isArtistic => this != GridShapeStyle.rectangle;

  static GridShapeStyle fromName(String? value) {
    // Backward compatibility with previous shape names
    if (value == 'arch') return GridShapeStyle.tripleArch;
    if (value == 'oval') return GridShapeStyle.circleCenter;
    if (value == 'heart') return GridShapeStyle.heartInset;
    if (value == 'hexagon') return GridShapeStyle.honeycomb;
    if (value == 'diagonal') return GridShapeStyle.diagonalSlices;
    return GridShapeStyle.values.firstWhere(
      (e) => e.name == value,
      orElse: () => GridShapeStyle.rectangle,
    );
  }
}
