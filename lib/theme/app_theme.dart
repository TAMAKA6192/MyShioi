import 'package:flutter/material.dart';

class AppTheme {
  // Wood-inspired colors
  static const Color woodLight = Color(0xFFDEB887);
  static const Color woodMedium = Color(0xFFCD853F);
  static const Color woodDark = Color(0xFF8B7355);
  static const Color boardColor = Color(0xFFDEB060);
  static const Color gridColor = Color(0xFF4A3728);

  // Deep blue accent
  static const Color primaryBlue = Color(0xFF1A3A5C);
  static const Color accentBlue = Color(0xFF2196F3);
  static const Color lightBlue = Color(0xFF64B5F6);

  // Stone colors
  static const Color blackStone = Color(0xFF1A1A1A);
  static const Color whiteStone = Color(0xFFF5F5F0);
  static const Color whiteStoneStroke = Color(0xFF888888);

  // Highlight colors
  static const Color attackHighlight = Color(0xFFFF5722);
  static const Color defenseHighlight = Color(0xFF4CAF50);
  static const Color lastMoveHighlight = Color(0xFFFFEB3B);

  // UI colors
  static const Color background = Color(0xFFF5F0E8);
  static const Color surfaceColor = Color(0xFFFFF8F0);
  static const Color cardColor = Color(0xFFFFFBF5);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        secondary: woodMedium,
        surface: surfaceColor,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryBlue,
          side: const BorderSide(color: primaryBlue),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
      ),
    );
  }
}
