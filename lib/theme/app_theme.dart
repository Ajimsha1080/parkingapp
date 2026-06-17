import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Brand Colors (Constant across modes)
  static const primary = Color(0xFF185FA5);
  static const primaryLight = Color(0xFFE6F1FB);
  static const primaryDark = Color(0xFF0C447C);
  static const secondary = Color(0xFF534AB7);
  static const secondaryLight = Color(0xFFEEEDFE);

  // Functional Colors
  static const success = Color(0xFF3B6D11);
  static const successLight = Color(0xFFEAF3DE);
  static const warning = Color(0xFF854F0B);
  static const warningLight = Color(0xFFFAEEDA);
  static const danger = Color(0xFFA32D2D);
  static const dangerLight = Color(0xFFFCEBEB);

  // Neutral Palette - Light
  static const backgroundLight = Color(0xFFF8FAFC);
  static const surfaceLight = Colors.white;
  static const borderLight = Color(0xFFE2E8F0);
  static const textPrimaryLight = Color(0xFF0F172A);
  static const textSecondaryLight = Color(0xFF475569);
  static const textPlaceholderLight = Color(0xFF94A3B8);

  // Neutral Palette - Dark
  static const backgroundDark = Color(0xFF0F172A); // Slate 900
  static const surfaceDark = Color(0xFF1E293B);    // Slate 800
  static const borderDark = Color(0xFF334155);     // Slate 700
  static const textPrimaryDark = Color(0xFFF8FAFC);
  static const textSecondaryDark = Color(0xFF94A3B8);
  static const textPlaceholderDark = Color(0xFF64748B);

  // Adaptive getters (for usage in widgets)
  static Color getBorder(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? borderDark : borderLight;
  static Color getText1(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? textPrimaryDark : textPrimaryLight;
  static Color getText2(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? textSecondaryDark : textSecondaryLight;

  // Static constants (For backward compatibility and simple usage)
  static const background = backgroundLight;
  static const border = borderLight;
  static const text1 = textPrimaryLight;
  static const text2 = textSecondaryLight;
  static const text3 = textPlaceholderLight;
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

class AppRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
}

ThemeData buildTheme({required bool isDarkMode}) {
  final baseTextTheme = GoogleFonts.dmSansTextTheme();
  final brightness = isDarkMode ? Brightness.dark : Brightness.light;

  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: brightness,
    background: isDarkMode ? AppColors.backgroundDark : AppColors.backgroundLight,
    surface: isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    error: AppColors.danger,
    onPrimary: Colors.white,
    onSurface: isDarkMode ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.background,
    textTheme: baseTextTheme.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    ).copyWith(
      displayLarge: baseTextTheme.displayLarge?.copyWith(
        fontSize: 32, fontWeight: FontWeight.w800, color: colorScheme.onSurface, letterSpacing: -0.5),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontSize: 20, fontWeight: FontWeight.w700, color: colorScheme.onSurface),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontSize: 16, fontWeight: FontWeight.w600, color: colorScheme.onSurface),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 14, color: isDarkMode ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurface,
      ),
      surfaceTintColor: Colors.transparent,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: isDarkMode ? AppColors.surfaceDark : Colors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: isDarkMode ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
    ),
    // Remove the Material 3 selection indicator (the "pill")
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: Colors.transparent,
      labelTextStyle: MaterialStateProperty.all(const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    ),
    cardTheme: CardTheme(
      color: colorScheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: isDarkMode ? AppColors.borderDark : AppColors.borderLight),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDarkMode ? AppColors.backgroundDark : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: isDarkMode ? AppColors.borderDark : AppColors.borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: isDarkMode ? AppColors.borderDark : AppColors.borderLight),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
