import 'package:flutter/material.dart';

/// ChittorTech IPC BNS Guide — Design System Color Tokens (Light Mode Only).
/// Aligned with Claude handover `design-tokens.json`.
class AppColors {
  AppColors._();

  // Brand & Primary Accent
  static const Color midnightNavy = Color(0xFF0B1F4B); // Primary Navy
  static const Color primaryLight = Color(0xFF0B1F4B);
  static const Color primaryDark = Color(0xFF7DB4FF);
  static const Color secondaryLight = Color(0xFF16336F); // Navy2
  static const Color secondaryDark = Color(0xFF93C5FD);
  static const Color secondaryContainerLight = Color(0xFFE6E9F1);
  static const Color secondaryContainerDark = Color(0xFF1E3A5F);

  // Navigation & Accent Aliases (unified Navy + Gold system)
  static const Color tabHomeLight = Color(0xFF0B1F4B);
  static const Color tabHomeDark = Color(0xFF5EEAD4);
  static const Color tabConverterLight = Color(0xFF1F4FBF);
  static const Color tabConverterDark = Color(0xFF818CF8);
  static const Color tabChangesLight = Color(0xFF8F5400);
  static const Color tabChangesDark = Color(0xFFF6AD55);
  static const Color tabQuickBookLight = Color(0xFF0B1F4B);
  static const Color tabQuickBookDark = Color(0xFFA78BFA);
  static const Color tabSituationsLight = Color(0xFF0E7A4F);
  static const Color tabSituationsDark = Color(0xFF4ADE80);

  // Restrained Gold Accents (AppBar 2px rule & BottomNav 3px indicator)
  static const Color goldAccentLight = Color(0xFFB8872B);
  static const Color goldTextLight = Color(0xFF8F5400);
  static const Color goldBgLight = Color(0xFFFBF5E6);
  static const Color goldAccentDark = Color(0xFFF6AD55);
  static const Color goldBgDark = Color(0xFF3A280B);

  // Light Mode Surfaces
  static const Color bgLight = Color(0xFFF4F6FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceSubtleLight = Color(0xFFE6E9F1);
  static const Color borderLight = Color(0xFFDDE1EA);
  static const Color textPrimaryLight = Color(0xFF131A2E);
  static const Color textSecondaryLight = Color(0xFF586280);
  static const Color textMutedLight = Color(0xFF586280);
  static const Color cardShadowLight = Color(0x00000000); // Flat 1px border cards

  // Dark Mode Surfaces (retained only for legacy symbol compatibility)
  static const Color bgDark = Color(0xFF0A0F1A);
  static const Color surfaceDark = Color(0xFF131B2B);
  static const Color surfaceSubtleDark = Color(0xFF1C263B);
  static const Color borderDark = Color(0xFF26334D);
  static const Color textPrimaryDark = Color(0xFFF0F6FC);
  static const Color textSecondaryDark = Color(0xFFC9D1D9);
  static const Color textMutedDark = Color(0xFF8B949E);

  // Semantic Status & Act Identification Colors (WCAG AA >= 4.5:1)
  static const Color verifiedFgLight = Color(0xFF0E7A4F); // BNS / New / Reference-only
  static const Color verifiedBgLight = Color(0xFFE3F4EC);
  static const Color verifiedFgDark = Color(0xFF5EEAD4);
  static const Color verifiedBgDark = Color(0xFF134E4A);

  static const Color pendingFgLight = Color(0xFF8F5400); // Caution / Pending / Amber
  static const Color pendingBgLight = Color(0xFFFDF1D8);
  static const Color pendingFgDark = Color(0xFFFCD34D);
  static const Color pendingBgDark = Color(0xFF451A03);

  static const Color cautionFgLight = Color(0xFFB3261E); // Danger / Needs Legal Review
  static const Color cautionBgLight = Color(0xFFFBE9E7);
  static const Color cautionFgDark = Color(0xFFFCA5A5);
  static const Color cautionBgDark = Color(0xFF450A0A);

  static const Color infoFgLight = Color(0xFF1F4FBF); // IPC / Direct
  static const Color infoBgLight = Color(0xFFE6EDFC);
  static const Color infoFgDark = Color(0xFF93C5FD);
  static const Color infoBgDark = Color(0xFF1E3A8A);
}
