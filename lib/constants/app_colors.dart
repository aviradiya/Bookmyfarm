import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color royalMaroon = Color(0xFF800020);
  static const Color royalGold = Color(0xFFD4AF37);
  static const Color ivory = Color(0xFFFAF8F5);
  static const Color ink = Color(0xFF292323);
  static const Color muted = Color(0xFF77716D);
  static const Color border = Color(0xFFE8E1DC);
  static const Color success = Color(0xFF287A4B);
  static const Color danger = Color(0xFFB3261E);

  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: royalMaroon,
      primary: royalMaroon,
      secondary: royalGold,
      surface: ivory,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: ivory,
      appBarTheme: const AppBarTheme(
        backgroundColor: ivory,
        foregroundColor: ink,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: royalMaroon, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: royalMaroon,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
