import 'package:flutter/material.dart';

class HeritageTheme {
  static const Color navy = Color(0xFF1A2942);
  static const Color crimson = Color(0xFF8C2131);
  static const Color gold = Color(0xFFB58932);
  static const Color parchment = Color(0xFFF9F6F0);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF1E222B);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: navy,
      brightness: Brightness.light,
      primary: navy,
      secondary: gold,
      tertiary: crimson,
      surface: parchment,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: parchment,
      appBarTheme: const AppBarTheme(
        backgroundColor: parchment,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.brown.withValues(alpha: 0.16)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide(color: Colors.brown.withValues(alpha: 0.2)),
      ),
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: gold,
      brightness: Brightness.dark,
      primary: const Color(0xFFE0BA63),
      secondary: const Color(0xFF89A7D6),
      surface: const Color(0xFF11151D),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0D1118),
      cardTheme: CardThemeData(
        color: const Color(0xFF171C26),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF283142)),
        ),
      ),
    );
  }
}
