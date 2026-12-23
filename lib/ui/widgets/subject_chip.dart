import 'package:material_ui/material_ui.dart';

import '../../model/subject.dart';
import '../theme/app_theme.dart';

/// Deterministic icon and accent color for a subject matching the Figma V4
/// Lavender gray subject card palette.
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

/// Reusable chip displaying a subject's icon, accent color, and name.
class SubjectChip extends StatelessWidget {
  final Subject subject;
  final bool selected;
  final VoidCallback? onTap;

  const SubjectChip({
    super.key,
    required this.subject,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = SubjectVisualStyle.forName(subject.name);
    final backgroundColor = selected
        ? style.color.withValues(alpha: 0.12)
        : AppTheme.cardColor;
    final borderColor = selected ? style.color : AppTheme.dividerColor;

    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: borderColor, width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(style.icon, size: 18, color: style.color),
              const SizedBox(width: 8),
              Text(
                subject.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: selected ? style.color : AppTheme.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
