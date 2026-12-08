import 'package:material_ui/material_ui.dart';

class KolaaIconOption {
  const KolaaIconOption({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}

/// Curated constant icons & emojis for Kolaa stickers.
/// Keeping constant [IconData] references ensures Flutter's icon tree-shaker
/// works cleanly in release builds.
class IconCatalog {
  const IconCatalog._();

  static const List<String> emojis = [
    '❤️',
    '🎂',
    '🌸',
    '🎉',
    '😊',
    '🙏',
    '💐',
    '⭐',
    '🏡',
    '☀️',
    '🎈',
    '🥳',
    '🌿',
    '💝',
    '📸',
    '✨',
  ];

  static const List<KolaaIconOption> icons = [
    KolaaIconOption(icon: Icons.favorite_rounded, label: 'Hati'),
    KolaaIconOption(icon: Icons.star_rounded, label: 'Bintang'),
    KolaaIconOption(icon: Icons.cake_rounded, label: 'Kue'),
    KolaaIconOption(icon: Icons.local_florist_rounded, label: 'Bunga'),
    KolaaIconOption(icon: Icons.celebration_rounded, label: 'Pesta'),
    KolaaIconOption(icon: Icons.wb_sunny_rounded, label: 'Matahari'),
    KolaaIconOption(icon: Icons.home_rounded, label: 'Rumah'),
    KolaaIconOption(icon: Icons.thumb_up_rounded, label: 'Jempol'),
    KolaaIconOption(icon: Icons.emoji_emotions_rounded, label: 'Senyum'),
    KolaaIconOption(icon: Icons.card_giftcard_rounded, label: 'Hadiah'),
    KolaaIconOption(icon: Icons.camera_alt_rounded, label: 'Kamera'),
    KolaaIconOption(icon: Icons.music_note_rounded, label: 'Musik'),
  ];

  static IconData resolveIcon(int? codePoint) {
    for (final option in icons) {
      if (option.icon.codePoint == codePoint) {
        return option.icon;
      }
    }
    return Icons.star_rounded;
  }
}
