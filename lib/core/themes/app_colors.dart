import 'package:flutter/material.dart';

/// App color palette
class AppColors {
  // ========== Background Colors ==========
  static const background = Color(0xFFF5F7FA);
  static const cardBackground = Color(0xFFFFFFFF);
  static const surfaceLight = Color(0xFFEEF2F7);
  static const surfaceColor = Color(0xFFF8FAFC);

  // ========== Main colors ==========
  static const primary = Color(0xFF6C63FF);
  static const primaryLight = Color(0xFF8B83FF);
  static const primaryDark = Color(0xFF5A52D9);

  // ==========accent Colors ==========
  static const accentColor = Color(0xFFFF6B9D);
  static const success = Color(0xFF00D2A0);
  static const warning = Color(0xFFFFB800);
  static const error = Color(0xFFFF6B6B);
  static const purple = Color(0xFFA855F7);
  static const pink = Color(0xFFFF6B9D);
  static const orange = Color(0xFFFF8A5C);
  static const teal = Color(0xFF2DD4BF);

  // ========== Text colors ==========
  static const textPrimary = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF4A4A6A);
  static const textTertiary = Color(0xFF8888A8);

  // ========== category colors ==========
  static const categoryWork = Color(0xFF6C63FF);
  static const categoryHealth = Color(0xFF00D2A0);
  static const categoryPersonal = Color(0xFFFF6B9D);
  static const categoryLearning = Color(0xFFFFB800);
  static const categorySocial = Color(0xFFFF8A5C);

  // ========== gradients==========
  static const gradientBlue = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF8B83FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientGreen = LinearGradient(
    colors: [Color(0xFF00D2A0), Color(0xFF00B894)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientPurple = LinearGradient(
    colors: [Color(0xFFA855F7), Color(0xFF6C63FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientProgress = LinearGradient(
    colors: [Color(0xFFFF6B9D), Color(0xFFFFB800), Color(0xFF00D2A0)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const gradientSunset = LinearGradient(
    colors: [Color(0xFFFF6B9D), Color(0xFFFF8A5C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientRainbow = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFFA855F7), Color(0xFFFF6B9D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ========== shadows ==========
  static const divider = Color(0xFFE8ECF1);
  static const shadow = Color(0x1A000000);
  static const overlay = Color(0x33000000);
}

/// App spacing constants
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

/// App border radius constants
class AppRadius {
  static const double sm = 8.0;
  static const double md = 14.0;
  static const double lg = 20.0;
  static const double xl = 28.0;
  static const double circular = 999.0;
}
