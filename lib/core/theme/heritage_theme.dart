import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HeritageColors {
  HeritageColors._();

  static const Color deepMaroon = Color(0xFF6D1B2D);
  static const Color royalMaroon = Color(0xFF470D1B);
  static const Color saffron = Color(0xFFE66C1F);
  static const Color marigold = Color(0xFFF39C2B);
  static const Color gold = Color(0xFFD49B27);
  static const Color antiqueGold = Color(0xFFF3D47E);
  static const Color cream = Color(0xFFFDF8EE);
  static const Color warmIvory = Color(0xFFF5EAD6);
  static const Color softSand = Color(0xFFEBD9BC);
  static const Color charcoal = Color(0xFF241714);
  static const Color mutedUmber = Color(0xFF6B584E);
  static const Color templeGreen = Color(0xFF286947);
  static const Color crimsonAlert = Color(0xFFB3261E);
  static const Color darkSurface = Color(0xFF1A110F);
  static const Color darkCard = Color(0xFF281B18);
}

class HeritageTheme {
  HeritageTheme._();

  static ThemeData light() {
    final baseText = GoogleFonts.notoSansTextTheme();
    final displayFont = GoogleFonts.playfairDisplayTextTheme();

    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: HeritageColors.deepMaroon,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFF7D9DF),
      onPrimaryContainer: HeritageColors.royalMaroon,
      secondary: HeritageColors.saffron,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFFFE5D0),
      onSecondaryContainer: Color(0xFF5A2300),
      tertiary: HeritageColors.gold,
      onTertiary: HeritageColors.charcoal,
      tertiaryContainer: Color(0xFFFFF0C7),
      onTertiaryContainer: HeritageColors.charcoal,
      error: HeritageColors.crimsonAlert,
      onError: Colors.white,
      surface: HeritageColors.cream,
      onSurface: HeritageColors.charcoal,
      surfaceContainerHighest: HeritageColors.warmIvory,
      onSurfaceVariant: HeritageColors.mutedUmber,
      outline: Color(0xFFD8C4A6),
      outlineVariant: Color(0xFFEADBC4),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: HeritageColors.cream,
      textTheme: baseText.copyWith(
        displayLarge: displayFont.displayLarge?.copyWith(
          color: HeritageColors.charcoal,
          fontWeight: FontWeight.w700,
        ),
        headlineLarge: displayFont.headlineLarge?.copyWith(
          color: HeritageColors.charcoal,
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: displayFont.headlineMedium?.copyWith(
          color: HeritageColors.charcoal,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          color: HeritageColors.charcoal,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          color: HeritageColors.charcoal,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: baseText.bodyLarge?.copyWith(color: HeritageColors.charcoal),
        bodyMedium: baseText.bodyMedium?.copyWith(color: HeritageColors.mutedUmber),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: HeritageColors.cream,
        foregroundColor: HeritageColors.charcoal,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: displayFont.titleLarge?.copyWith(
          color: HeritageColors.deepMaroon,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1.5,
        shadowColor: HeritageColors.deepMaroon.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: HeritageColors.gold.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: HeritageColors.deepMaroon,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: HeritageColors.deepMaroon,
          side: const BorderSide(color: HeritageColors.gold, width: 1.3),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD8C4A6)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD8C4A6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HeritageColors.deepMaroon, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: HeritageColors.warmIvory,
        selectedColor: HeritageColors.deepMaroon,
        labelStyle: const TextStyle(fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: HeritageColors.gold.withValues(alpha: 0.3)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: HeritageColors.saffron.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? HeritageColors.deepMaroon : HeritageColors.mutedUmber,
          );
        }),
      ),
    );
  }

  static ThemeData dark() {
    final baseText = GoogleFonts.notoSansTextTheme(ThemeData.dark().textTheme);
    final displayFont = GoogleFonts.playfairDisplayTextTheme(ThemeData.dark().textTheme);

    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: HeritageColors.saffron,
      onPrimary: Colors.white,
      primaryContainer: HeritageColors.deepMaroon,
      onPrimaryContainer: HeritageColors.antiqueGold,
      secondary: HeritageColors.gold,
      onSecondary: HeritageColors.charcoal,
      secondaryContainer: Color(0xFF4A3516),
      onSecondaryContainer: HeritageColors.antiqueGold,
      tertiary: HeritageColors.templeGreen,
      onTertiary: Colors.white,
      error: Color(0xFFFF897D),
      onError: HeritageColors.charcoal,
      surface: HeritageColors.darkSurface,
      onSurface: HeritageColors.cream,
      surfaceContainerHighest: HeritageColors.darkCard,
      onSurfaceVariant: Color(0xFFD0BFB2),
      outline: Color(0xFF4E3B34),
      outlineVariant: Color(0xFF3A2B26),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: HeritageColors.darkSurface,
      textTheme: baseText.copyWith(
        headlineMedium: displayFont.headlineMedium?.copyWith(
          color: HeritageColors.antiqueGold,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: HeritageColors.darkCard,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: HeritageColors.gold.withValues(alpha: 0.25)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: HeritageColors.darkSurface,
        foregroundColor: HeritageColors.cream,
        elevation: 0,
        titleTextStyle: displayFont.titleLarge?.copyWith(
          color: HeritageColors.antiqueGold,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
