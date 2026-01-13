// lib/themes/app_text_styles.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  // Heading Styles
  static TextStyle heading1(Color color) => GoogleFonts.inter(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: color,
    letterSpacing: -0.5,
  );

  static TextStyle heading2(Color color) => GoogleFonts.inter(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: -0.3,
  );

  static TextStyle heading3(Color color) => GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: color,
  );

  static TextStyle heading4(Color color) => GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color,
  );

  // Body Styles
  static TextStyle bodyLarge(Color color) => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: color,
    height: 1.5,
  );

  static TextStyle bodyMedium(Color color) => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: color,
    height: 1.4,
  );

  static TextStyle bodySmall(Color color) => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: color,
    height: 1.3,
  );

  // Button Styles
  static TextStyle buttonLarge(Color color) => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: color,
  );

  static TextStyle buttonMedium(Color color) => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: color,
  );

  static TextStyle buttonSmall(Color color) => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: color,
  );

  // Caption Styles
  static TextStyle caption(Color color) => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: color.withOpacity(0.7),
  );

  static TextStyle overline(Color color) => GoogleFonts.inter(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: color.withOpacity(0.8),
    letterSpacing: 1.5,
  );

  // Number/Amount Styles
  static TextStyle amount(Color color) => GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: color,
  );

  static TextStyle amountLarge(Color color) => GoogleFonts.inter(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: color,
  );

  static TextStyle amountSmall(Color color) => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: color,
  );

  // Label Styles
  static TextStyle label(Color color) => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: color,
  );

  static TextStyle labelSmall(Color color) => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: color,
  );

  // Invoice Specific Styles
  static TextStyle invoiceNumber(Color color) => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: color,
    letterSpacing: 0.5,
  );

  static TextStyle clientName(Color color) => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: color,
  );

  static TextStyle statusPaid(Color color) => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 0.5,
  );

  static TextStyle statusPending(Color color) => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 0.5,
  );

  static TextStyle statusOverdue(Color color) => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 0.5,
  );
}