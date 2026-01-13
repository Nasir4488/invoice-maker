// // lib/themes/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Modern Blue Theme
  static const modernBlue = ColorTheme(
    primary: Color(0xFF3B82F6),
    secondary: Color(0xFF06B6D4),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF8FAFC),
    onPrimary: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1E293B),
    success: Color(0xFF10B981),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFEF4444),
  );

  // Purple Theme
  static const purple = ColorTheme(
    primary: Color(0xFF8B5CF6),
    secondary: Color(0xFFEC4899),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFDF4FF),
    onPrimary: Color(0xFFFFFFFF),
    onSurface: Color(0xFF2D1B3D),
    success: Color(0xFF10B981),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFE11D48),
  );

  // Green Theme
  static const green = ColorTheme(
    primary: Color(0xFF10B981),
    secondary: Color(0xFF059669),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF0FDF4),
    onPrimary: Color(0xFFFFFFFF),
    onSurface: Color(0xFF064E3B),
    success: Color(0xFF10B981),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFDC2626),
  );

  // Orange Theme
  static const orange = ColorTheme(
    primary: Color(0xFFF97316),
    secondary: Color(0xFFEAB308),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFF7ED),
    onPrimary: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1C1917),
    success: Color(0xFF10B981),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFDC2626),
  );

  // Dark Theme
  static const dark = ColorTheme(
    primary: Color(0xFF60A5FA),
    secondary: Color(0xFF34D399),
    background: Color(0xFF0F172A),
    surface: Color(0xFF1E293B),
    onPrimary: Color(0xFF0F172A),
    onSurface: Color(0xFFF1F5F9),
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
  );

  // Gray Professional Theme
  static const gray = ColorTheme(
    primary: Color(0xFF475569),
    secondary: Color(0xFF64748B),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF1F5F9),
    onPrimary: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F172A),
    success: Color(0xFF10B981),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFDC2626),
  );
}

class ColorTheme {
  final Color primary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color onPrimary;
  final Color onSurface;
  final Color success;
  final Color warning;
  final Color error;

  const ColorTheme({
    required this.primary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.onPrimary,
    required this.onSurface,
    required this.success,
    required this.warning,
    required this.error,
  });
}

