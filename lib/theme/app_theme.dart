import 'package:flutter/material.dart';

class AppTheme {
  // === RANGLAR ===
  static const Color primary = Color(0xFF2D6BE4);
  static const Color primaryLight = Color(0xFFEBF1FD);
  static const Color primaryDark = Color(0xFF1A4FB0);

  static const Color accent = Color(0xFFF59E0B);
  static const Color accentLight = Color(0xFFFEF3C7);

  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);

  static const Color danger = Color(0xFFEF4444);
  static const Color dangerLight = Color(0xFFFEE2E2);

  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleLight = Color(0xFFEDE9FE);

  static const Color orange = Color(0xFFF97316);
  static const Color orangeLight = Color(0xFFFFEDD5);

  static const Color teal = Color(0xFF0EA5E9);
  static const Color tealLight = Color(0xFFE0F2FE);

  static const Color background = Color(0xFFF0F4FF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color borderColor = Color(0xFFE5EAF2);

  static const Color textPrimary = Color(0xFF1E2A45);
  static const Color textSecondary = Color(0xFF6B7A99);
  static const Color textHint = Color(0xFFA0AABF);

  // === FONTLAR ===
  static const String fontFamily = 'Nunito';

  static const TextStyle headingLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: textPrimary,
  );

  static const TextStyle headingMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: textPrimary,
  );

  static const TextStyle headingSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: textSecondary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textHint,
  );

  static const TextStyle labelBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: textPrimary,
  );

  // === RADIUS ===
  static const double radiusXS = 6.0;
  static const double radiusSM = 10.0;
  static const double radiusMD = 14.0;
  static const double radiusLG = 18.0;
  static const double radiusXL = 24.0;
  static const double radiusFull = 100.0;

  static BorderRadius get borderRadiusMD =>
      BorderRadius.circular(radiusMD);
  static BorderRadius get borderRadiusLG =>
      BorderRadius.circular(radiusLG);
  static BorderRadius get borderRadiusXL =>
      BorderRadius.circular(radiusXL);

  // === SHADOWS ===
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: primary.withOpacity(0.08),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ];

  // === THEME DATA ===
  static ThemeData get lightTheme => ThemeData(
        fontFamily: fontFamily,
        primaryColor: primary,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.light(
          primary: primary,
          secondary: accent,
          surface: cardBg,
          background: background,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cardBg,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
          iconTheme: IconThemeData(color: textPrimary),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusMD),
            ),
            padding: const EdgeInsets.symmetric(
                horizontal: 24, vertical: 14),
            textStyle: const TextStyle(
              fontFamily: fontFamily,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusMD),
            borderSide: const BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusMD),
            borderSide: const BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusMD),
            borderSide: const BorderSide(color: primary, width: 2),
          ),
          hintStyle: const TextStyle(
            color: textHint,
            fontFamily: fontFamily,
          ),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 14),
        ),
        cardTheme: CardThemeData(
          color: cardBg,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMD),
            side: const BorderSide(color: borderColor),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: cardBg,
          selectedItemColor: primary,
          unselectedItemColor: textHint,
          selectedLabelStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
          ),
          type: BottomNavigationBarType.fixed,
          elevation: 8,
        ),
      );

  // === TIL RANGLARI ===
  static Color getLangColor(String lang) {
    switch (lang.toLowerCase()) {
      case 'english':
        return const Color(0xFF2D6BE4);
      case 'german':
        return const Color(0xFFEF4444);
      case 'french':
        return const Color(0xFF7C3AED);
      case 'spanish':
        return const Color(0xFFF59E0B);
      case 'chinese':
        return const Color(0xFFEF4444);
      case 'japanese':
        return const Color(0xFFEC4899);
      default:
        return primary;
    }
  }

  // === DARAJA RANGLARI ===
  static Color getLevelColor(String level) {
    switch (level) {
      case 'Boshlang\'ich':
        return success;
      case 'O\'rta':
        return accent;
      case 'Yuqori':
        return danger;
      default:
        return primary;
    }
  }
}
