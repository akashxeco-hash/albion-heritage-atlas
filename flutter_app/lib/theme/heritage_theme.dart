import 'package:flutter/material.dart';

/// Harvard/Oxford-inspired editorial cinema palette:
/// Obsidian Charcoal, Royal Crimson, Heritage Gold, and Crisp White.
class HeritageTheme {
  // Brand accents
  static const Color crimson = Color(0xFFA51C30);
  static const Color crimsonBright = Color(0xFFD6324B);
  static const Color gold = Color(0xFFD4AF37);
  static const Color emerald = Color(0xFF2E7D5B);
  static const Color royalBlue = Color(0xFF1F4E79);

  // Dark Cinema palette (default — inspired by CS50 / museum showcase apps)
  static const Color obsidian = Color(0xFF0C0E13);
  static const Color slateSurface = Color(0xFF151922);
  static const Color slateElevated = Color(0xFF1E2431);
  static const Color slateBorder = Color(0xFF2A3244);

  // Clean Crisp White palette (user-toggleable)
  static const Color crispWhite = Color(0xFFFFFFFF);
  static const Color alabaster = Color(0xFFF6F7F9);
  static const Color inkDark = Color(0xFF12151C);

  static ThemeData dark() {
    final cs = ColorScheme.fromSeed(
      seedColor: crimson,
      brightness: Brightness.dark,
      primary: crimsonBright,
      onPrimary: Colors.white,
      secondary: gold,
      onSecondary: obsidian,
      tertiary: const Color(0xFF5FA8D3),
      surface: slateSurface,
      onSurface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: cs,
      scaffoldBackgroundColor: obsidian,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xE60C0E13),
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: slateSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: slateBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xF50E1117),
        indicatorColor: crimson.withValues(alpha: 0.35),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final sel = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
            color: sel ? Colors.white : const Color(0xFF98A2B3),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final sel = states.contains(WidgetState.selected);
          return IconThemeData(
            color: sel ? Colors.white : const Color(0xFF98A2B3),
            size: 22,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: slateElevated,
        selectedColor: crimson,
        labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
        side: const BorderSide(color: slateBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  static ThemeData light() {
    final cs = ColorScheme.fromSeed(
      seedColor: crimson,
      brightness: Brightness.light,
      primary: crimson,
      onPrimary: Colors.white,
      secondary: gold,
      onSecondary: inkDark,
      tertiary: royalBlue,
      surface: crispWhite,
      onSurface: inkDark,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: cs,
      scaffoldBackgroundColor: crispWhite,
      appBarTheme: const AppBarTheme(
        backgroundColor: crispWhite,
        foregroundColor: inkDark,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: inkDark,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: alabaster,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE2E5EC)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: crispWhite,
        indicatorColor: crimson.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final sel = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
            color: sel ? crimson : const Color(0xFF5D6575),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final sel = states.contains(WidgetState.selected);
          return IconThemeData(
            color: sel ? crimson : const Color(0xFF5D6575),
            size: 22,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: alabaster,
        selectedColor: crimson,
        side: const BorderSide(color: Color(0xFFD8DCE5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  /// Vibrant CS50-style gradient pairs per heritage category
  static List<Color> categoryGradient(String id) {
    switch (id) {
      case 'literature':
        return const [Color(0xFF7A1224), Color(0xFFB83A4B)];
      case 'hymns':
        return const [Color(0xFF1A2F5A), Color(0xFF3E63A8)];
      case 'music':
        return const [Color(0xFF5A2A0C), Color(0xFFB56E25)];
      case 'screen':
        return const [Color(0xFF1B1F2A), Color(0xFF47516B)];
      case 'games':
        return const [Color(0xFF144D3E), Color(0xFF2B8A6E)];
      case 'festivals':
        return const [Color(0xFF7C1D1D), Color(0xFFC87D28)];
      case 'royal':
        return const [Color(0xFF4A0E20), Color(0xFFB3892D)];
      case 'architecture':
        return const [Color(0xFF243447), Color(0xFF4E6B8A)];
      case 'food':
        return const [Color(0xFF5E2F1A), Color(0xFFA86A3B)];
      case 'sports':
        return const [Color(0xFF164A2C), Color(0xFF358A52)];
      case 'civic':
        return const [Color(0xFF38291E), Color(0xFF7D5C43)];
      case 'etiquette':
        return const [Color(0xFF26384B), Color(0xFF54728C)];
      case 'morals':
        return const [Color(0xFF14244C), Color(0xFFB58932)];
      default:
        return const [Color(0xFF2A2E3B), Color(0xFF4D566E)];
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
        return Icons.verified_user_outlined;
      default:
        return Icons.auto_stories_outlined;
    }
  }

  static Color nationColor(String nation) {
    switch (nation) {
      case 'Scotland':
        return const Color(0xFF2E6DB4);
      case 'Wales':
        return const Color(0xFFC82D37);
      case 'Northern Ireland':
        return const Color(0xFF2A8A62);
      case 'England':
        return const Color(0xFFD4AF37);
      default:
        return crimsonBright;
    }
  }
}
