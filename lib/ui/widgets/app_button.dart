import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Shared action button matching the StudyMate V4 Lavender gray design.
///
/// Set [filled] to `true` (default) for full-width primary buttons like
/// "Add assignment" or "Save changes", or `false` for text actions like
/// "Cancel" or destructive "Delete" links.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final bool destructive;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final actionColor = destructive
        ? AppTheme.overdueColor
        : AppTheme.primaryColor;

    if (!filled) {
      return TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: actionColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        child: Text(label),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: actionColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        child: Text(label),
      ),
    );
  }
}
