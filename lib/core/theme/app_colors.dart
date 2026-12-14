import 'package:flutter/material.dart';

/// ChittorTech IPC BNS Guide — Design System Color Tokens.
/// Cohesive Police/Legal Navy, Slate, Off-White, and restrained Gold accents.
class AppColors {
  AppColors._();

  // Brand & Primary Accent
  static const Color primaryLight = Color(0xFF0B2545); // Deep Legal Navy
  static const Color primaryDark = Color(0xFF60A5FA);
  static const Color secondaryLight = Color(0xFF1E3A5F); // Slate Navy
  static const Color secondaryDark = Color(0xFF93C5FD);
  static const Color secondaryContainerLight = Color(0xFFDCE7F5);
  static const Color secondaryContainerDark = Color(0xFF1E3A5F);
  static const Color goldAccentLight = Color(0xFFB7791F);
  static const Color goldAccentDark = Color(0xFFF6AD55);

  // Light Mode Surfaces
  static const Color bgLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceSubtleLight = Color(0xFFF1F5F9);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textMutedLight = Color(0xFF64748B);

  // Dark Mode Surfaces
  static const Color bgDark = Color(0xFF0D1117);
  static const Color surfaceDark = Color(0xFF161B22);
  static const Color surfaceSubtleDark = Color(0xFF21262D);
  static const Color borderDark = Color(0xFF30363D);
  static const Color textPrimaryDark = Color(0xFFF0F6FC);
  static const Color textSecondaryDark = Color(0xFFC9D1D9);
  static const Color textMutedDark = Color(0xFF8B949E);

  // Semantic Status Colors
  static const Color verifiedFgLight = Color(0xFF0F766E);
  static const Color verifiedBgLight = Color(0xFFCCFBF1);
  static const Color verifiedFgDark = Color(0xFF5EEAD4);
  static const Color verifiedBgDark = Color(0xFF134E4A);

  static const Color pendingFgLight = Color(0xFFB45309);
  static const Color pendingBgLight = Color(0xFFFEF3C7);
  static const Color pendingFgDark = Color(0xFFFCD34D);
  static const Color pendingBgDark = Color(0xFF451A03);

  static const Color cautionFgLight = Color(0xFFB91C1C);
  static const Color cautionBgLight = Color(0xFFFEE2E2);
  static const Color cautionFgDark = Color(0xFFFCA5A5);
  static const Color cautionBgDark = Color(0xFF450A0A);

  static const Color infoFgLight = Color(0xFF1D4ED8);
  static const Color infoBgLight = Color(0xFFDBEAFE);
  static const Color infoFgDark = Color(0xFF93C5FD);
  static const Color infoBgDark = Color(0xFF1E3A8A);
}
