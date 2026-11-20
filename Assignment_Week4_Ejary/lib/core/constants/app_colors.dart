import 'package:flutter/material.dart';

/// AppColors defines the consistent design system palette for Ejary Platform.
/// Follows modern real-estate application styling with primary Emerald Teal.
class AppColors {
  AppColors._();

  // Primary Palette
  static const Color primary = Color(0xFF00897B);
  static const Color primaryDark = Color(0xFF005B4F);
  static const Color primaryLight = Color(0xFF4EBAAA);
  static const Color primarySoft = Color(0xFFE0F2F1);

  // Secondary & Accents
  static const Color secondary = Color(0xFFFFA000);
  static const Color secondaryLight = Color(0xFFFFD54F);
  static const Color accent = Color(0xFF2563EB);

  // Neutral - Light Theme
  static const Color backgroundLight = Color(0xFFF6F8FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color dividerLight = Color(0xFFEDF2F7);

  // Neutral - Dark Theme
  static const Color backgroundDark = Color(0xFF101418);
  static const Color surfaceDark = Color(0xFF181E24);
  static const Color cardDark = Color(0xFF202730);
  static const Color borderDark = Color(0xFF2C3540);
  static const Color dividerDark = Color(0xFF232A34);

  // Typography - Light
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textTertiaryLight = Color(0xFF94A3B8);

  // Typography - Dark
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textTertiaryDark = Color(0xFF64748B);

  // Feedback & Status
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFDBEAFE);

  // Custom Tag Colors
  static const Color tagApartment = Color(0xFF0284C7);
  static const Color tagVilla = Color(0xFF7C3AED);
  static const Color tagOffice = Color(0xFFD97706);
  static const Color tagChalet = Color(0xFF059669);
  static const Color tagStudio = Color(0xFFDC2626);
}
