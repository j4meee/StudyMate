import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF3949AB);
  static const Color backgroundColor = Color(0xFFF1F2FA);
  static const Color cardColor = Color(0xFFFFFFFF);
  static const Color progressColor = Color(0xFFE3E7FF);

  static const Color primaryText = Color(0xFF212121);
  static const Color secondaryText = Color(0xFF616161);
  static const Color dividerColor = Color(0xFFE0E0E0);

  static const Color overdueColor = Color(0xFFC62828);
  static const Color completedColor = Color(0xFF2E7D32);

  static const heading = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      fontFamily: 'DM Sans',
      textTheme: TextTheme(
        titleLarge: heading.copyWith(fontSize: 24),
        headlineSmall: heading.copyWith(fontSize: 22),
        labelLarge: const TextStyle(fontWeight: FontWeight.w600),
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        surface: cardColor,
        error: overdueColor,
      ),
      scaffoldBackgroundColor: backgroundColor,
      dividerColor: dividerColor,

      appBarTheme: const AppBarThemeData(
        backgroundColor: cardColor,
        foregroundColor: primaryText,
        centerTitle: false,
      ),
    );
  }
}
