/// Represents one photo slot inside a collage grid, including pan & zoom state.
class GridPhotoSlot {
  const GridPhotoSlot({
    required this.slotIndex,
    this.imagePath,
    this.scale = 1.0,
    this.offsetX = 0.0,
    this.offsetY = 0.0,
  });

  final int slotIndex;
  final String? imagePath;
  final double scale;
  final double offsetX;
  final double offsetY;

  bool get hasPhoto => imagePath != null && imagePath!.isNotEmpty;

  GridPhotoSlot copyWith({
    int? slotIndex,
    String? imagePath,
    bool clearImage = false,
    double? scale,
    double? offsetX,
    double? offsetY,
  }) {
    return GridPhotoSlot(
      slotIndex: slotIndex ?? this.slotIndex,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
      scale: scale ?? this.scale,
      offsetX: offsetX ?? this.offsetX,
      offsetY: offsetY ?? this.offsetY,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'slotIndex': slotIndex,
      'imagePath': imagePath,
      'scale': scale,
      'offsetX': offsetX,
      'offsetY': offsetY,
    };
  }

  factory GridPhotoSlot.fromJson(Map<String, dynamic> json) {
    return GridPhotoSlot(
      slotIndex: (json['slotIndex'] as num).toInt(),
      imagePath: json['imagePath'] as String?,
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      offsetX: (json['offsetX'] as num?)?.toDouble() ?? 0.0,
      offsetY: (json['offsetY'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is GridPhotoSlot &&
            other.slotIndex == slotIndex &&
            other.imagePath == imagePath &&
            other.scale == scale &&
            other.offsetX == offsetX &&
            other.offsetY == offsetY;
  }

  @override
  int get hashCode =>
      Object.hash(slotIndex, imagePath, scale, offsetX, offsetY);
}
