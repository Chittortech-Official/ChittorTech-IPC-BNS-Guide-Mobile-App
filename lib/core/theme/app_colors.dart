import 'package:flutter/material.dart';

/// ChittorTech IPC BNS Guide — Design System Color Tokens.
/// Refined Indian Legal-Tech palette: Deep Navy, Slate, Soft White, and coordinated tab accents.
class AppColors {
  AppColors._();

  // Brand & Primary Accent
  static const Color midnightNavy = Color(0xFF0C1E33);
  static const Color primaryLight = Color(0xFF142B45); // Deep Navy
  static const Color primaryDark = Color(0xFF7DB4FF);
  static const Color secondaryLight = Color(0xFF334155); // Slate
  static const Color secondaryDark = Color(0xFF93C5FD);
  static const Color secondaryContainerLight = Color(0xFFE2E8F0);
  static const Color secondaryContainerDark = Color(0xFF1E3A5F);

  // 5-Tab Coordinated Accent System (Light & Dark)
  static const Color tabHomeLight = Color(0xFF0F766E); // Teal
  static const Color tabHomeDark = Color(0xFF5EEAD4);
  static const Color tabConverterLight = Color(0xFF4F46E5); // Indigo
  static const Color tabConverterDark = Color(0xFF818CF8);
  static const Color tabChangesLight = Color(0xFFB7791F); // Amber
  static const Color tabChangesDark = Color(0xFFF6AD55);
  static const Color tabQuickBookLight = Color(0xFF7C3AED); // Violet
  static const Color tabQuickBookDark = Color(0xFFA78BFA);
  static const Color tabSituationsLight = Color(0xFF15803D); // Emerald
  static const Color tabSituationsDark = Color(0xFF4ADE80);

  // Refined Gold Accents
  static const Color goldAccentLight = Color(0xFFD4A039);
  static const Color goldTextLight = Color(0xFF9A6B12); // Accessible >=4.5:1 on white
  static const Color goldBgLight = Color(0xFFFEF7E6);
  static const Color goldAccentDark = Color(0xFFF6AD55);
  static const Color goldBgDark = Color(0xFF3A280B);

  // Light Mode Surfaces
  static const Color bgLight = Color(0xFFF7F9FC); // Soft White
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceSubtleLight = Color(0xFFEEF2F7);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF172033); // Dark Slate
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textMutedLight = Color(0xFF64748B);
  static const Color cardShadowLight = Color(0x0B142B45);

  // Dark Mode Surfaces
  static const Color bgDark = Color(0xFF0A0F1A);
  static const Color surfaceDark = Color(0xFF131B2B);
  static const Color surfaceSubtleDark = Color(0xFF1C263B);
  static const Color borderDark = Color(0xFF26334D);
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
