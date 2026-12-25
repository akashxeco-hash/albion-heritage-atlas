import 'package:flutter/material.dart';

/// White — English Culture & Tradition Academy Design System.
/// Primary ("Oxford Ivory"): Warm Ivory (#FAF8F3) & Crisp White sheets,
/// Deep Oxford Navy (#132238), Heritage Burgundy (#7A1B29), Antique Gold (#B08D3E).
/// Night ("Bodleian Midnight"): Deep Obsidian (#0A0C11), Ivory Ink & Champagne Gold.
class HeritageTheme {
  static const Color navy = Color(0xFF132238);
  static const Color burgundy = Color(0xFF7A1B29);
  static const Color crimson = Color(0xFFA51C30);
  static const Color crimsonBright = Color(0xFFD0384E);
  static const Color gold = Color(0xFFB08D3E);
  static const Color goldBright = Color(0xFFD9B863);
  static const Color emerald = Color(0xFF236B4E);
  static const Color royalBlue = Color(0xFF1A3A63);

  // Oxford Ivory (DEFAULT)
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color ivoryBg = Color(0xFFFAF8F3);
  static const Color alabaster = Color(0xFFF4F0E7);
  static const Color warmHairline = Color(0xFFE2DBCC);
  static const Color midnightInk = Color(0xFF132238);
  static const Color slateMuted = Color(0xFF5A616E);

  // Midnight Mode
  static const Color midnightBg = Color(0xFF0A0C11);
  static const Color midnightSurface = Color(0xFF131720);
  static const Color midnightElevated = Color(0xFF1B202D);
  static const Color midnightBorder = Color(0xFF272F40);
  static const Color ivory = Color(0xFFFAF8F4);

  static ThemeData light() {
    final cs = ColorScheme.fromSeed(
      seedColor: navy,
      brightness: Brightness.light,
      primary: navy,
      onPrimary: Colors.white,
      secondary: gold,
      onSecondary: Colors.white,
      tertiary: burgundy,
      surface: pureWhite,
      onSurface: navy,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: cs,
      scaffoldBackgroundColor: ivoryBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: ivoryBg,
        foregroundColor: navy,
        elevation: 0,
        scrolledUnderElevation: 0.6,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontSize: 18.5,
          fontWeight: FontWeight.w700,
          color: navy,
          letterSpacing: 0.7,
        ),
      ),
      cardTheme: CardThemeData(
        color: pureWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: warmHairline, width: 0.9),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFAFAF8F3),
        elevation: 0,
        height: 64,
        indicatorColor: gold.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((s) {
          final sel = s.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 10.5,
            fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
            color: sel ? navy : slateMuted,
            letterSpacing: 0.25,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((s) {
          final sel = s.contains(WidgetState.selected);
          return IconThemeData(
            color: sel ? navy : slateMuted,
            size: 22,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: pureWhite,
        selectedColor: navy,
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
          fontSize: 18.5,
          fontWeight: FontWeight.w700,
          color: ivory,
          letterSpacing: 0.7,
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
            fontSize: 10.5,
            fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
            color: sel ? goldBright : const Color(0xFF8C96A8),
            letterSpacing: 0.25,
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

  static Color deptAccent(String id) {
    switch (id) {
      case 'history':
        return burgundy;
      case 'food':
        return const Color(0xFF8C4A1E);
      case 'fashion':
        return const Color(0xFF4A2545);
      case 'etiquette':
        return navy;
      case 'architecture':
        return const Color(0xFF284863);
      case 'literature':
        return const Color(0xFF6B1626);
      case 'art':
        return const Color(0xFF8F6B24);
      case 'religion':
        return const Color(0xFF1F3861);
      case 'geography':
        return emerald;
      case 'music':
        return const Color(0xFF63321B);
      case 'education':
        return const Color(0xFF0E2A47);
      case 'family':
        return const Color(0xFF556B45);
      case 'festivals':
        return const Color(0xFF9C2E2B);
      case 'language':
        return const Color(0xFF2A415C);
      default:
        return navy;
    }
  }

  static IconData deptIcon(String id) {
    switch (id) {
      case 'history':
        return Icons.history_edu_outlined;
      case 'food':
        return Icons.restaurant_outlined;
      case 'fashion':
        return Icons.checkroom_outlined;
      case 'etiquette':
        return Icons.auto_awesome_outlined;
      case 'architecture':
        return Icons.account_balance_outlined;
      case 'literature':
        return Icons.menu_book_outlined;
      case 'art':
        return Icons.palette_outlined;
      case 'religion':
        return Icons.church_outlined;
      case 'geography':
        return Icons.landscape_outlined;
      case 'music':
        return Icons.music_note_outlined;
      case 'education':
        return Icons.school_outlined;
      case 'family':
        return Icons.home_outlined;
      case 'festivals':
        return Icons.celebration_outlined;
      case 'language':
        return Icons.translate_outlined;
      default:
        return Icons.local_library_outlined;
    }
  }

  static List<Color> categoryGradient(String id) {
    final c = deptAccent(id);
    return [c, c.withValues(alpha: 0.78)];
  }

  static IconData categoryIcon(String id) => deptIcon(id);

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
