import 'package:flutter/material.dart';

/// Centralized brand color definitions used across the app.
class AppPalette {
  AppPalette._();

  // Brand
  static const Color primary = Color(0xFF2D9CDB);
  static const Color secondary = Color(0xFF6C5CE7);

  // Semantic
  static const Color success = Color(0xFF27AE60);
  static const Color warning = Color(0xFFF2C94C);
  static const Color danger = Color(0xFFEB5757);

  // Surfaces
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Colors.white;
  static const Color backgroundDark = Color(0xFF0B0F14);
  static const Color surfaceDark = Color(0xFF11161C);

  // Enhanced UI Colors
  static const Color primaryLight = Color(0xFF5DADE2);
  static const Color primaryDark = Color(0xFF1B4F72);
  static const Color secondaryLight = Color(0xFF8E7CC3);
  static const Color secondaryDark = Color(0xFF4A3B7A);

  // Input & Button Colors
  static const Color inputBackground = Color(0xFFF5F7FA);
  static const Color inputBorder = Color(0xFFE1E8ED);
  static const Color inputFocused = Color(0xFF2D9CDB);
  static const Color buttonPrimary = Color(0xFF2D9CDB);
  static const Color buttonSecondary = Color(0xFFF5F7FA);
  static const Color buttonDanger = Color(0xFFEB5757);
  static const Color buttonSuccess = Color(0xFF27AE60);

  // Text Colors
  static const Color textPrimary = Color(0xFF1A202C);
  static const Color textSecondary = Color(0xFF4A5568);
  static const Color textMuted = Color(0xFF718096);
  static const Color textOnPrimary = Colors.white;

  // Shadow & Overlay
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x80000000);
  static const Color divider = Color(0xFFE2E8F0);
}
