/// Base class for all draggable/scalable overlays on top of the collage canvas.
/// Coordinates [x] and [y] are normalized (0.0 to 1.0) relative to canvas size
/// so restoring drafts works accurately across different screen sizes.
sealed class CanvasOverlay {
  const CanvasOverlay({
    required this.id,
    required this.x,
    required this.y,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.opacity = 1.0,
    this.behindFrame = false,
  });

  final String id;
  final double x;
  final double y;
  final double scale;
  final double rotation;
  final double opacity;
  final bool behindFrame;

  String get type;

  CanvasOverlay copyWithTransform({
    double? x,
    double? y,
    double? scale,
    double? rotation,
  });

  CanvasOverlay copyWithStyle({
    double? opacity,
    bool? behindFrame,
  });

  Map<String, dynamic> toJson();

  static CanvasOverlay fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    return switch (type) {
      'text' => TextOverlayItem.fromJson(json),
      'emoji' => EmojiOverlayItem.fromJson(json),
      'image' => ImageOverlayItem.fromJson(json),
      _ => throw FormatException('Unknown CanvasOverlay type: $type'),
    };
  }
}

/// Custom text overlay with selectable font family, color, and background badge.
class TextOverlayItem extends CanvasOverlay {
  const TextOverlayItem({
    required super.id,
    required this.text,
    this.fontFamily = 'Poppins',
    this.colorValue = 0xFF1C1917,
    this.backgroundColorValue,
    this.fontSize = 26.0,
    this.isBold = true,
    super.x = 0.5,
    super.y = 0.5,
    super.scale = 1.0,
    super.rotation = 0.0,
    super.opacity = 1.0,
    super.behindFrame = false,
  });

  final String text;
  final String fontFamily;
  final int colorValue;
  final int? backgroundColorValue;
  final double fontSize;
  final bool isBold;

  @override
  String get type => 'text';

  TextOverlayItem copyWith({
    String? text,
    String? fontFamily,
    int? colorValue,
    int? backgroundColorValue,
    bool clearBackgroundColor = false,
    double? fontSize,
    bool? isBold,
    double? x,
    double? y,
    double? scale,
    double? rotation,
    double? opacity,
    bool? behindFrame,
  }) {
    return TextOverlayItem(
      id: id,
      text: text ?? this.text,
      fontFamily: fontFamily ?? this.fontFamily,
      colorValue: colorValue ?? this.colorValue,
      backgroundColorValue: clearBackgroundColor
          ? null
          : (backgroundColorValue ?? this.backgroundColorValue),
      fontSize: fontSize ?? this.fontSize,
      isBold: isBold ?? this.isBold,
      x: x ?? this.x,
      y: y ?? this.y,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      opacity: opacity ?? this.opacity,
      behindFrame: behindFrame ?? this.behindFrame,
    );
  }

  @override
  TextOverlayItem copyWithTransform({
    double? x,
    double? y,
    double? scale,
    double? rotation,
  }) {
    return copyWith(x: x, y: y, scale: scale, rotation: rotation);
  }

  @override
  TextOverlayItem copyWithStyle({
    double? opacity,
    bool? behindFrame,
  }) {
    return copyWith(opacity: opacity, behindFrame: behindFrame);
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'id': id,
      'text': text,
      'fontFamily': fontFamily,
      'colorValue': colorValue,
      'backgroundColorValue': backgroundColorValue,
      'fontSize': fontSize,
      'isBold': isBold,
      'x': x,
      'y': y,
      'scale': scale,
      'rotation': rotation,
      'opacity': opacity,
      'behindFrame': behindFrame,
    };
  }

  factory TextOverlayItem.fromJson(Map<String, dynamic> json) {
    return TextOverlayItem(
      id: json['id'] as String,
      text: json['text'] as String,
      fontFamily: json['fontFamily'] as String? ?? 'Poppins',
      colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF1C1917,
      backgroundColorValue: (json['backgroundColorValue'] as num?)?.toInt(),
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 26.0,
      isBold: json['isBold'] as bool? ?? true,
      x: (json['x'] as num?)?.toDouble() ?? 0.5,
      y: (json['y'] as num?)?.toDouble() ?? 0.5,
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
      behindFrame: json['behindFrame'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TextOverlayItem &&
            other.id == id &&
            other.text == text &&
            other.fontFamily == fontFamily &&
            other.colorValue == colorValue &&
            other.backgroundColorValue == backgroundColorValue &&
            other.fontSize == fontSize &&
            other.isBold == isBold &&
            other.x == x &&
            other.y == y &&
            other.scale == scale &&
            other.rotation == rotation &&
            other.opacity == opacity &&
            other.behindFrame == behindFrame;
  }

  @override
  int get hashCode => Object.hash(
        id,
        text,
        fontFamily,
        colorValue,
        backgroundColorValue,
        fontSize,
        isBold,
        x,
        y,
        scale,
        rotation,
        opacity,
        behindFrame,
      );
}

/// Emoji or Material icon sticker overlay.
class EmojiOverlayItem extends CanvasOverlay {
  const EmojiOverlayItem({
    required super.id,
    this.emoji,
    this.iconCodePoint,
    this.colorValue = 0xFF0F766E,
    this.size = 48.0,
    super.x = 0.5,
    super.y = 0.5,
    super.scale = 1.0,
    super.rotation = 0.0,
    super.opacity = 1.0,
    super.behindFrame = false,
  });

  final String? emoji;
  final int? iconCodePoint;
  final int colorValue;
  final double size;

  bool get isIcon => iconCodePoint != null;

  @override
  String get type => 'emoji';

  EmojiOverlayItem copyWith({
    String? emoji,
    int? iconCodePoint,
    int? colorValue,
    double? size,
    double? x,
    double? y,
    double? scale,
    double? rotation,
    double? opacity,
    bool? behindFrame,
  }) {
    return EmojiOverlayItem(
      id: id,
      emoji: emoji ?? this.emoji,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
      size: size ?? this.size,
      x: x ?? this.x,
      y: y ?? this.y,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      opacity: opacity ?? this.opacity,
      behindFrame: behindFrame ?? this.behindFrame,
    );
  }

  @override
  EmojiOverlayItem copyWithTransform({
    double? x,
    double? y,
    double? scale,
    double? rotation,
  }) {
    return copyWith(x: x, y: y, scale: scale, rotation: rotation);
  }

  @override
  EmojiOverlayItem copyWithStyle({
    double? opacity,
    bool? behindFrame,
  }) {
    return copyWith(opacity: opacity, behindFrame: behindFrame);
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'id': id,
      'emoji': emoji,
      'iconCodePoint': iconCodePoint,
      'colorValue': colorValue,
      'size': size,
      'x': x,
      'y': y,
      'scale': scale,
      'rotation': rotation,
      'opacity': opacity,
      'behindFrame': behindFrame,
    };
  }

  factory EmojiOverlayItem.fromJson(Map<String, dynamic> json) {
    return EmojiOverlayItem(
      id: json['id'] as String,
      emoji: json['emoji'] as String?,
      iconCodePoint: (json['iconCodePoint'] as num?)?.toInt(),
      colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF0F766E,
      size: (json['size'] as num?)?.toDouble() ?? 48.0,
      x: (json['x'] as num?)?.toDouble() ?? 0.5,
      y: (json['y'] as num?)?.toDouble() ?? 0.5,
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
      behindFrame: json['behindFrame'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is EmojiOverlayItem &&
            other.id == id &&
            other.emoji == emoji &&
            other.iconCodePoint == iconCodePoint &&
            other.colorValue == colorValue &&
            other.size == size &&
            other.x == x &&
            other.y == y &&
            other.scale == scale &&
            other.rotation == rotation &&
            other.opacity == opacity &&
            other.behindFrame == behindFrame;
  }

  @override
  int get hashCode => Object.hash(
        id,
        emoji,
        iconCodePoint,
        colorValue,
        size,
        x,
        y,
        scale,
        rotation,
        opacity,
        behindFrame,
      );
}

/// Additional image overlay placed freely on top of the collage canvas.
class ImageOverlayItem extends CanvasOverlay {
  const ImageOverlayItem({
    required super.id,
    required this.imagePath,
    this.width = 110.0,
    this.height = 110.0,
    this.borderRadius = 12.0,
    super.x = 0.5,
    super.y = 0.5,
    super.scale = 1.0,
    super.rotation = 0.0,
    super.opacity = 1.0,
    super.behindFrame = false,
  });

  final String imagePath;
  final double width;
  final double height;
  final double borderRadius;

  @override
  String get type => 'image';

  ImageOverlayItem copyWith({
    String? imagePath,
    double? width,
    double? height,
    double? borderRadius,
    double? x,
    double? y,
    double? scale,
    double? rotation,
    double? opacity,
    bool? behindFrame,
  }) {
    return ImageOverlayItem(
      id: id,
      imagePath: imagePath ?? this.imagePath,
      width: width ?? this.width,
      height: height ?? this.height,
      borderRadius: borderRadius ?? this.borderRadius,
      x: x ?? this.x,
      y: y ?? this.y,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      opacity: opacity ?? this.opacity,
      behindFrame: behindFrame ?? this.behindFrame,
    );
  }

  @override
  ImageOverlayItem copyWithTransform({
    double? x,
    double? y,
    double? scale,
    double? rotation,
  }) {
    return copyWith(x: x, y: y, scale: scale, rotation: rotation);
  }

  @override
  ImageOverlayItem copyWithStyle({
    double? opacity,
    bool? behindFrame,
  }) {
    return copyWith(opacity: opacity, behindFrame: behindFrame);
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'id': id,
      'imagePath': imagePath,
      'width': width,
      'height': height,
      'borderRadius': borderRadius,
      'x': x,
      'y': y,
      'scale': scale,
      'rotation': rotation,
      'opacity': opacity,
      'behindFrame': behindFrame,
    };
  }

  factory ImageOverlayItem.fromJson(Map<String, dynamic> json) {
    return ImageOverlayItem(
      id: json['id'] as String,
      imagePath: json['imagePath'] as String,
      width: (json['width'] as num?)?.toDouble() ?? 110.0,
      height: (json['height'] as num?)?.toDouble() ?? 110.0,
      borderRadius: (json['borderRadius'] as num?)?.toDouble() ?? 12.0,
      x: (json['x'] as num?)?.toDouble() ?? 0.5,
      y: (json['y'] as num?)?.toDouble() ?? 0.5,
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
      behindFrame: json['behindFrame'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ImageOverlayItem &&
            other.id == id &&
            other.imagePath == imagePath &&
            other.width == width &&
            other.height == height &&
            other.borderRadius == borderRadius &&
            other.x == x &&
            other.y == y &&
            other.scale == scale &&
            other.rotation == rotation &&
            other.opacity == opacity &&
            other.behindFrame == behindFrame;
  }

  @override
  int get hashCode => Object.hash(
        id,
        imagePath,
        width,
        height,
        borderRadius,
        x,
        y,
        scale,
        rotation,
        opacity,
        behindFrame,
      );
}
