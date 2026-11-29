import 'package:material_ui/material_ui.dart';

class HabitIcons {
  static const _icons = <String, IconData>{
    'water': Icons.water_drop_outlined,
    'sun': Icons.wb_sunny_outlined,
    'book': Icons.menu_book_outlined,
    'moon': Icons.nightlight_outlined,
    'sparkle': Icons.auto_awesome_outlined,
  };

  static IconData fromKey(String? key) =>
      _icons[key] ?? Icons.auto_awesome_outlined;

  static String keyOf(IconData icon) {
    for (final e in _icons.entries) {
      if (e.value.codePoint == icon.codePoint) return e.key;
    }
    return 'sparkle';
  }
}