import 'package:flutter/material.dart';

/// الهوية البصرية لشركة الدقهلية للدواجن (Dakahlia Poultry)
class AppTheme {
  // الألوان الأساسية المستوحاة من الشعار
  static const Color primaryBlue = Color(0xFF07528F);
  static const Color darkBlue = Color(0xFF053B68);
  static const Color lightBlue = Color(0xFF1A73AE);
  static const Color accentYellow = Color(0xFFF2E500);
  static const Color softYellow = Color(0xFFFFF9C4);

  // ألوان الخلفيات والأسطح
  static const Color scaffoldBg = Color(0xFFF3F6F9);
  static const Color cardBg = Colors.white;
  static const Color borderColor = Color(0xFFDCE4EC);
  static const Color textPrimary = Color(0xFF162B3D);
  static const Color textSecondary = Color(0xFF5A7184);

  // ألوان الحالات
  static const Color acceptedGreen = Color(0xFF1E8449);
  static const Color acceptedBg = Color(0xFFE8F6EE);
  static const Color rejectedRed = Color(0xFFC0392B);
  static const Color rejectedBg = Color(0xFFFDEDEC);
  static const Color pendingAmber = Color(0xFFB7791F);
  static const Color pendingBg = Color(0xFFFEF5E7);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      primary: primaryBlue,
      secondary: accentYellow,
      surface: cardBg,
      error: rejectedRed,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Plex',
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: Colors.white,
        indicatorColor: accentYellow,
        selectedIconTheme: IconThemeData(color: darkBlue),
        selectedLabelTextStyle: TextStyle(
          fontFamily: 'Plex',
          color: primaryBlue,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: 'Plex',
          color: textSecondary,
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: accentYellow,
      ),
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        shape: const Border(
          bottom: BorderSide(color: accentYellow, width: 4),
        ),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: borderColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF9FBFD),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryBlue, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: rejectedRed),
        ),
        labelStyle: TextStyle(fontFamily: 'Plex', color: textSecondary, fontSize: 13.5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: TextStyle(fontFamily: 'Plex', fontSize: 14.5, fontWeight: FontWeight.w700),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryBlue,
          side: const BorderSide(color: primaryBlue),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: TextStyle(fontFamily: 'Plex', fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: const BorderSide(color: borderColor),
      ),
      dividerTheme: const DividerThemeData(color: borderColor, thickness: 1),
    );
  }
}
