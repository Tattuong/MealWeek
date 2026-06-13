import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants/app_colors.dart';

class AppThemePreset {
  final String id;
  final Color primary;
  final Color primaryLight;
  final Color background;
  final Color surface;
  final Color darkBackground;
  final Color darkSurface;
  final LinearGradient headerGradient;
  final LinearGradient balanceGradient;

  const AppThemePreset({
    required this.id,
    required this.primary,
    required this.primaryLight,
    required this.background,
    required this.surface,
    required this.darkBackground,
    required this.darkSurface,
    required this.headerGradient,
    required this.balanceGradient,
  });

  ThemeData lightTheme() => _buildTheme(
        brightness: Brightness.light,
        scaffold: background,
        surfaceColor: surface,
        onSurface: AppColors.onSurface,
      );

  ThemeData darkTheme() => _buildTheme(
        brightness: Brightness.dark,
        scaffold: darkBackground,
        surfaceColor: darkSurface,
        onSurface: const Color(0xFFF1F5F9),
      );

  ThemeData _buildTheme({
    required Brightness brightness,
    required Color scaffold,
    required Color surfaceColor,
    required Color onSurface,
  }) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: scaffold,
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: primaryLight,
              secondary: primary,
              surface: surfaceColor,
              onSurface: onSurface,
              onPrimary: AppColors.onPrimary,
            )
          : ColorScheme.light(
              primary: primary,
              secondary: primaryLight,
              surface: surfaceColor,
              onPrimary: AppColors.onPrimary,
              onSurface: onSurface,
            ),
      textTheme: GoogleFonts.interTextTheme(isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: onSurface),
        iconTheme: IconThemeData(color: onSurface),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? primaryLight : primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 6,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? darkSurface : AppColors.surfaceVariant,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? primaryLight : primary,
          foregroundColor: AppColors.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

class AppThemePresets {
  AppThemePresets._();

  static const AppThemePreset defaultPreset = AppThemePreset(
    id: 'theme_default',
    primary: AppColors.primary,
    primaryLight: AppColors.primaryLight,
    background: AppColors.background,
    surface: AppColors.surface,
    darkBackground: AppColors.darkBackground,
    darkSurface: AppColors.darkSurface,
    headerGradient: AppColors.headerGradient,
    balanceGradient: AppColors.heroGradient,
  );

  static const AppThemePreset fresh = AppThemePreset(
    id: 'theme_fresh',
    primary: Color(0xFF27AE60),
    primaryLight: Color(0xFF58D68D),
    background: Color(0xFFF0FFF4),
    surface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF0D2818),
    darkSurface: Color(0xFF1A3D2A),
    headerGradient: LinearGradient(colors: [Color(0xFF1A5C3A), Color(0xFF2ECC71)]),
    balanceGradient: LinearGradient(colors: [Color(0xFF27AE60), Color(0xFF58D68D)]),
  );

  static const AppThemePreset harvest = AppThemePreset(
    id: 'theme_harvest',
    primary: Color(0xFFD97706),
    primaryLight: Color(0xFFFBBF24),
    background: Color(0xFFFFFBEB),
    surface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF451A03),
    darkSurface: Color(0xFF78350F),
    headerGradient: LinearGradient(colors: [Color(0xFFB45309), Color(0xFFF59E0B)]),
    balanceGradient: LinearGradient(colors: [Color(0xFFD97706), Color(0xFFFBBF24)]),
  );

  static const AppThemePreset berry = AppThemePreset(
    id: 'theme_berry',
    primary: Color(0xFFE91E63),
    primaryLight: Color(0xFFF48FB1),
    background: Color(0xFFFFF0F5),
    surface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF4A0E2E),
    darkSurface: Color(0xFF7B1F4A),
    headerGradient: LinearGradient(colors: [Color(0xFFC2185B), Color(0xFFE91E63)]),
    balanceGradient: LinearGradient(colors: [Color(0xFFE91E63), Color(0xFFF48FB1)]),
  );

  static const AppThemePreset ocean = AppThemePreset(
    id: 'theme_ocean',
    primary: Color(0xFF0891B2),
    primaryLight: Color(0xFF22D3EE),
    background: Color(0xFFECFEFF),
    surface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF083344),
    darkSurface: Color(0xFF164E63),
    headerGradient: LinearGradient(colors: [Color(0xFF0891B2), Color(0xFF06B6D4)]),
    balanceGradient: LinearGradient(colors: [Color(0xFF0891B2), Color(0xFF67E8F9)]),
  );

  static const Map<String, AppThemePreset> byId = {
    'theme_default': defaultPreset,
    'theme_fresh': fresh,
    'theme_harvest': harvest,
    'theme_berry': berry,
    'theme_ocean': ocean,
  };

  static AppThemePreset get(String? id) => byId[id] ?? defaultPreset;
}

class DashboardBackground {
  final String id;
  final LinearGradient gradient;

  const DashboardBackground({required this.id, required this.gradient});

  static const DashboardBackground defaultBg = DashboardBackground(
    id: 'bg_default',
    gradient: AppColors.heroGradient,
  );

  static const DashboardBackground kitchen = DashboardBackground(
    id: 'bg_kitchen',
    gradient: LinearGradient(colors: [Color(0xFF8D6E63), Color(0xFFBCAAA4), Color(0xFFD7CCC8)]),
  );

  static const DashboardBackground garden = DashboardBackground(
    id: 'bg_garden',
    gradient: LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF66BB6A), Color(0xFFA5D6A7)]),
  );

  static const DashboardBackground sunset = DashboardBackground(
    id: 'bg_sunset',
    gradient: LinearGradient(colors: [Color(0xFFE65100), Color(0xFFFF6B35), Color(0xFFFFB74D)]),
  );

  static const Map<String, DashboardBackground> byId = {
    'bg_default': defaultBg,
    'bg_kitchen': kitchen,
    'bg_garden': garden,
    'bg_sunset': sunset,
  };

  static DashboardBackground get(String? id) => byId[id] ?? defaultBg;
}
