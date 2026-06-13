import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF2ECC71);
  static const Color primaryLight = Color(0xFF58D68D);
  static const Color primaryDark = Color(0xFF27AE60);

  static const Color accent = Color(0xFFFF6B35);

  static const Color background = Color(0xFFF8FAF9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFE8F5E9);

  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1A2E1A);
  static const Color onSurfaceVariant = Color(0xFF5C6B5C);

  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  static const Color darkBackground = Color(0xFF0D1A12);
  static const Color darkSurface = Color(0xFF1A2E22);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A5C3A), Color(0xFF2ECC71), Color(0xFF58D68D)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF27AE60), Color(0xFF58D68D)],
  );

  static const List<Color> categoryPalette = [
    Color(0xFF2ECC71),
    Color(0xFFFF6B35),
    Color(0xFF3498DB),
    Color(0xFF9B59B6),
    Color(0xFFE74C3C),
    Color(0xFFF39C12),
    Color(0xFF1ABC9C),
    Color(0xFFE91E63),
  ];
}
