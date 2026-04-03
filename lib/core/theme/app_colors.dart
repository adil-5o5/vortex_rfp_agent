import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Core surfaces
  static const Color surface = Color(0xFF0A1628);
  static const Color surfaceVariant = Color(0xFF111D32);
  static const Color surfaceElevated = Color(0xFF162236);

  // Primary
  static const Color primary = Color(0xFF4F9CF7);
  static const Color primaryDark = Color(0xFF2E6FD4);

  // Secondary
  static const Color secondary = Color(0xFF7C5CFC);

  // Semantic
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF475569);

  // Borders
  static const Color divider = Color(0xFF1E293B);

  // Glass
  static Color glassBg = Colors.white.withValues(alpha: 0.05);
  static Color glassBorder = Colors.white.withValues(alpha: 0.10);
  static Color glassBorderLight = Colors.white.withValues(alpha: 0.15);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, Color(0xFF5A3FD4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [surface, surfaceVariant],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
