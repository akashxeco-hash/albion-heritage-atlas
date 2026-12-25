import 'package:flutter/material.dart';

/// Midnight White — Prestige Gallery Design System.
/// Default: Gallery White (#FFFFFF) with Midnight Ink & Burnished Gold.
/// Night:   Midnight Obsidian (#0A0C11) with Ivory Ink & Champagne Gold.
class HeritageTheme {
  static const Color burgundy = Color(0xFF7A1B29);
  static const Color crimson = Color(0xFFA51C30);
  static const Color crimsonBright = Color(0xFFD0384E);
  static const Color gold = Color(0xFFB08D3E);
  static const Color goldBright = Color(0xFFD9B863);
  static const Color emerald = Color(0xFF236B4E);
  static const Color royalBlue = Color(0xFF1A3A63);

  // Gallery White (DEFAULT)
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color alabaster = Color(0xFFF7F6F2);
  static const Color warmHairline = Color(0xFFE6E2D8);
  static const Color midnightInk = Color(0xFF101218);
  static const Color slateMuted = Color(0xFF5D6270);

  // Midnight Mode
  static const Color midnightBg = Color(0xFF0A0C11);
  static const Color midnightSurface = Color(0xFF131720);
  static const Color midnightElevated = Color(0xFF1B202D);
  static const Color midnightBorder = Color(0xFF272F40);
  static const Color ivory = Color(0xFFFAF8F4);

  static ThemeData light() {
    final cs = ColorScheme.fromSeed(
      seedColor: burgundy,
      brightness: Brightness.light,
      primary: midnightInk,
      onPrimary: Colors.white,
      secondary: gold,
      onSecondary: Colors.white,
      tertiary: burgundy,
      surface: pureWhite,
      onSurface: midnightInk,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: cs,
      scaffoldBackgroundColor: pureWhite,
      appBarTheme: const AppBarTheme(
        backgroundColor: pureWhite,
        foregroundColor: midnightInk,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: midnightInk,
          letterSpacing: 0.8,
        ),
      ),
      cardTheme: CardThemeData(
        color: alabaster,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: warmHairline, width: 0.9),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFAFFFFFF),
        elevation: 0,
        height: 64,
        indicatorColor: gold.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((s) {
          final sel = s.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
            color: sel ? midnightInk : slateMuted,
            letterSpacing: 0.3,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((s) {
          final sel = s.contains(WidgetState.selected);
          return IconThemeData(
            color: sel ? midnightInk : slateMuted,
            size: 22,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: alabaster,
        selectedColor: midnightInk,
        side: const BorderSide(color: warmHairline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  static ThemeData dark() {
    final cs = ColorScheme.fromSeed(
      seedColor: goldBright,
      brightness: Brightness.dark,
      primary: goldBright,
      onPrimary: midnightBg,
      secondary: crimsonBright,
      onSecondary: Colors.white,
      tertiary: const Color(0xFF7CA5D6),
      surface: midnightSurface,
      onSurface: ivory,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: cs,
      scaffoldBackgroundColor: midnightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xF00A0C11),
        foregroundColor: ivory,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: ivory,
          letterSpacing: 0.8,
        ),
      ),
      cardTheme: CardThemeData(
        color: midnightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: midnightBorder, width: 0.9),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xF50C0F16),
        elevation: 0,
        height: 64,
        indicatorColor: goldBright.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((s) {
          final sel = s.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
            color: sel ? goldBright : const Color(0xFF8C96A8),
            letterSpacing: 0.3,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((s) {
          final sel = s.contains(WidgetState.selected);
          return IconThemeData(
            color: sel ? goldBright : const Color(0xFF8C96A8),
            size: 22,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: midnightElevated,
        selectedColor: goldBright,
        side: const BorderSide(color: midnightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  static List<Color> categoryGradient(String id) {
    switch (id) {
      case 'literature':
        return const [Color(0xFF6B1626), Color(0xFF9E3446)];
      case 'hymns':
        return const [Color(0xFF16284F), Color(0xFF34568F)];
      case 'music':
        return const [Color(0xFF4F2B11), Color(0xFF9B682C)];
      case 'screen':
        return const [Color(0xFF1B1F29), Color(0xFF454E63)];
      case 'games':
        return const [Color(0xFF134436), Color(0xFF287D64)];
      case 'festivals':
        return const [Color(0xFF701D1D), Color(0xFFB57228)];
      case 'royal':
        return const [Color(0xFF3F0E1D), Color(0xFF9E7B2B)];
      case 'architecture':
        return const [Color(0xFF1F2F42), Color(0xFF466280)];
      case 'food':
        return const [Color(0xFF542C19), Color(0xFF996238)];
      case 'sports':
        return const [Color(0xFF144226), Color(0xFF2F7D4A)];
      case 'civic':
        return const [Color(0xFF33261C), Color(0xFF6E533E)];
      case 'etiquette':
        return const [Color(0xFF203242), Color(0xFF4C6880)];
      case 'morals':
        return const [Color(0xFF122142), Color(0xFFA68232)];
      default:
        return const [Color(0xFF252935), Color(0xFF4A5368)];
    }
  }

  static IconData categoryIcon(String id) {
    switch (id) {
      case 'literature':
        return Icons.menu_book_rounded;
      case 'hymns':
        return Icons.music_note_rounded;
      case 'music':
        return Icons.piano_rounded;
      case 'screen':
        return Icons.movie_outlined;
      case 'games':
        return Icons.sports_esports_outlined;
      case 'festivals':
        return Icons.celebration_outlined;
      case 'royal':
        return Icons.workspace_premium_outlined;
      case 'architecture':
        return Icons.account_balance_outlined;
      case 'food':
        return Icons.restaurant_outlined;
      case 'sports':
        return Icons.emoji_events_outlined;
      case 'civic':
        return Icons.local_library_outlined;
      case 'etiquette':
        return Icons.explore_outlined;
      case 'morals':
        return Icons.auto_awesome_outlined;
      default:
        return Icons.auto_stories_outlined;
    }
  }

  static Color nationColor(String nation) {
    switch (nation) {
      case 'Scotland':
        return const Color(0xFF245EA8);
      case 'Wales':
        return const Color(0xFFAA2630);
      case 'Northern Ireland':
        return const Color(0xFF217A54);
      case 'England':
        return const Color(0xFFB58E30);
      default:
        return burgundy;
    }
  }
}
