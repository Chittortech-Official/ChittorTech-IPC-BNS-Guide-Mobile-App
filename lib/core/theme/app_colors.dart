import 'package:flutter/material.dart';

/// NyayaSetu by ChittorTech — Phase 2A Heritage Design System Color Tokens.
/// Light Mode only; aligned with the NyayaSetu heritage visual identity.
class AppColors {
  AppColors._();

  // Approved Heritage Core Palette
  static const Color forestGreen = Color(0xFF1B5E3C);
  static const Color royalNavy = Color(0xFF102944);
  static const Color royalNavyHover = Color(0xFF193A63);
  static const Color heritageIvory = Color(0xFFFCF7ED);
  static const Color creamSurface = Color(0xFFFFFDF7);
  static const Color warmParchment = Color(0xFFF6EFE0);
  static const Color softForestGreen = Color(0xFFE6EFE7);
  static const Color navyContainer = Color(0xFFE8EEF5);
  static const Color terracotta = Color(0xFFA34E2D);
  static const Color antiqueGold = Color(0xFFC8943E);
  static const Color accessibleGoldText = Color(0xFF8C5A18);
  static const Color warmBorder = Color(0xFFDCD4C4);
  static const Color strongHeritageBorder = Color(0xFFC9B58C);
  static const Color primaryText = Color(0xFF102944);
  static const Color secondaryText = Color(0xFF435062);
  static const Color danger = Color(0xFFB3261E);
  static const Color dangerBackground = Color(0xFFFBE9E7);

  // Brand & Primary Accent (remapped to Phase 2A tokens)
  static const Color midnightNavy = royalNavy;
  static const Color primaryLight = forestGreen;
  static const Color primaryDark = Color(0xFF7DB4FF);
  static const Color secondaryLight = royalNavy;
  static const Color secondaryDark = Color(0xFF93C5FD);
  static const Color secondaryContainerLight = softForestGreen;
  static const Color secondaryContainerDark = Color(0xFF1E3A5F);

  // Navigation & Accent Aliases
  static const Color tabHomeLight = forestGreen;
  static const Color tabHomeDark = Color(0xFF5EEAD4);
  static const Color tabConverterLight = royalNavy;
  static const Color tabConverterDark = Color(0xFF818CF8);
  static const Color tabChangesLight = accessibleGoldText;
  static const Color tabChangesDark = Color(0xFFF6AD55);
  static const Color tabQuickBookLight = royalNavy;
  static const Color tabQuickBookDark = Color(0xFFA78BFA);
  static const Color tabSituationsLight = forestGreen;
  static const Color tabSituationsDark = Color(0xFF4ADE80);

  // Restrained Gold Accents (AppBar 2px rule & highlights)
  static const Color goldAccentLight = antiqueGold;
  static const Color goldTextLight = accessibleGoldText;
  static const Color goldBgLight = warmParchment;
  static const Color goldAccentDark = Color(0xFFF6AD55);
  static const Color goldBgDark = Color(0xFF3A280B);

  // Light Mode Surfaces
  static const Color bgLight = heritageIvory;
  static const Color surfaceLight = creamSurface;
  static const Color surfaceSubtleLight = warmParchment;
  static const Color borderLight = warmBorder;
  static const Color textPrimaryLight = primaryText;
  static const Color textSecondaryLight = secondaryText;
  static const Color textMutedLight = secondaryText;
  static const Color cardShadowLight = Color(0x00000000);

  // Dark Mode Surfaces (retained only for legacy symbol compatibility)
  static const Color bgDark = Color(0xFF0A0F1A);
  static const Color surfaceDark = Color(0xFF131B2B);
  static const Color surfaceSubtleDark = Color(0xFF1C263B);
  static const Color borderDark = Color(0xFF26334D);
  static const Color textPrimaryDark = Color(0xFFF0F6FC);
  static const Color textSecondaryDark = Color(0xFFC9D1D9);
  static const Color textMutedDark = Color(0xFF8B949E);

  // Semantic Status & Act Identification Colors (WCAG AA >= 4.5:1)
  static const Color verifiedFgLight = forestGreen;
  static const Color verifiedBgLight = softForestGreen;
  static const Color verifiedFgDark = Color(0xFF5EEAD4);
  static const Color verifiedBgDark = Color(0xFF134E4A);

  static const Color pendingFgLight = accessibleGoldText;
  static const Color pendingBgLight = warmParchment;
  static const Color pendingFgDark = Color(0xFFFCD34D);
  static const Color pendingBgDark = Color(0xFF451A03);

  static const Color cautionFgLight = danger;
  static const Color cautionBgLight = dangerBackground;
  static const Color cautionFgDark = Color(0xFFFCA5A5);
  static const Color cautionBgDark = Color(0xFF450A0A);

  static const Color infoFgLight = royalNavy;
  static const Color infoBgLight = navyContainer;
  static const Color infoFgDark = Color(0xFF93C5FD);
  static const Color infoBgDark = Color(0xFF1E3A8A);
}
