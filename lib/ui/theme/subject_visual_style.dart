import 'package:material_ui/material_ui.dart';

/// Deterministic icon and accent color for a subject card.
class SubjectVisualStyle {
  final IconData icon;
  final Color color;

  const SubjectVisualStyle({required this.icon, required this.color});

  static const List<SubjectVisualStyle> _palette = [
    SubjectVisualStyle(
      icon: Icons.smartphone_outlined,
      color: Color(0xFF3949AB),
    ),
    SubjectVisualStyle(icon: Icons.storage_outlined, color: Color(0xFF35786F)),
    SubjectVisualStyle(icon: Icons.palette_outlined, color: Color(0xFF94602C)),
    SubjectVisualStyle(icon: Icons.wifi, color: Color(0xFF466E90)),
    SubjectVisualStyle(icon: Icons.code, color: Color(0xFF72558C)),
  ];

  static SubjectVisualStyle forName(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('mobile') ||
        lower.contains('android') ||
        lower.contains('flutter')) {
      return _palette[0];
    }
    if (lower.contains('database') ||
        lower.contains('sql') ||
        lower.contains('data')) {
      return _palette[1];
    }
    if (lower.contains('design') ||
        lower.contains('ui') ||
        lower.contains('ux') ||
        lower.contains('art')) {
      return _palette[2];
    }
    if (lower.contains('network') ||
        lower.contains('web') ||
        lower.contains('cloud')) {
      return _palette[3];
    }
    if (lower.contains('software') ||
        lower.contains('program') ||
        lower.contains('algorithm') ||
        lower.contains('code')) {
      return _palette[4];
    }

    final index =
        lower.codeUnits.fold<int>(0, (sum, c) => sum + c) % _palette.length;
    return SubjectVisualStyle(
      icon: Icons.book_outlined,
      color: _palette[index].color,
    );
  }
}
