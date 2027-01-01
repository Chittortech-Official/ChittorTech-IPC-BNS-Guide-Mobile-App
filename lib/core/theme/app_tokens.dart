import 'package:flutter/material.dart';
import 'app_colors.dart';

/// NyayaSetu by ChittorTech — Semantic Heritage Design Tokens (Light Mode Only).
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.navy,
    required this.navy2,
    required this.gold,
    required this.bg,
    required this.surface,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.ipc,
    required this.ipcBg,
    required this.bns,
    required this.bnsBg,
    required this.caution,
    required this.cautionBg,
    required this.danger,
    required this.dangerBg,
    this.forest = AppColors.forestGreen,
    this.forestBg = AppColors.softForestGreen,
    this.parchment = AppColors.warmParchment,
    this.terracotta = AppColors.terracotta,
    this.goldText = AppColors.accessibleGoldText,
    this.borderStrong = AppColors.strongHeritageBorder,
    this.navyBg = AppColors.navyContainer,
  });

  final Color navy;
  final Color navy2;
  final Color gold;
  final Color bg;
  final Color surface;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color ipc;
  final Color ipcBg;
  final Color bns;
  final Color bnsBg;
  final Color caution;
  final Color cautionBg;
  final Color danger;
  final Color dangerBg;

  // Phase 2A Heritage Extension Tokens
  final Color forest;
  final Color forestBg;
  final Color parchment;
  final Color terracotta;
  final Color goldText;
  final Color borderStrong;
  final Color navyBg;

  static const light = AppTokens(
    navy: AppColors.royalNavy,
    navy2: AppColors.royalNavyHover,
    gold: AppColors.antiqueGold,
    bg: AppColors.heritageIvory,
    surface: AppColors.creamSurface,
    border: AppColors.warmBorder,
    text: AppColors.primaryText,
    textMuted: AppColors.secondaryText,
    ipc: AppColors.royalNavy,
    ipcBg: AppColors.navyContainer,
    bns: AppColors.forestGreen,
    bnsBg: AppColors.softForestGreen,
    caution: AppColors.accessibleGoldText,
    cautionBg: AppColors.warmParchment,
    danger: AppColors.danger,
    dangerBg: AppColors.dangerBackground,
    forest: AppColors.forestGreen,
    forestBg: AppColors.softForestGreen,
    parchment: AppColors.warmParchment,
    terracotta: AppColors.terracotta,
    goldText: AppColors.accessibleGoldText,
    borderStrong: AppColors.strongHeritageBorder,
    navyBg: AppColors.navyContainer,
  );

  @override
  AppTokens copyWith({
    Color? navy,
    Color? navy2,
    Color? gold,
    Color? bg,
    Color? surface,
    Color? border,
    Color? text,
    Color? textMuted,
    Color? ipc,
    Color? ipcBg,
    Color? bns,
    Color? bnsBg,
    Color? caution,
    Color? cautionBg,
    Color? danger,
    Color? dangerBg,
    Color? forest,
    Color? forestBg,
    Color? parchment,
    Color? terracotta,
    Color? goldText,
    Color? borderStrong,
    Color? navyBg,
  }) {
    return AppTokens(
      navy: navy ?? this.navy,
      navy2: navy2 ?? this.navy2,
      gold: gold ?? this.gold,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      ipc: ipc ?? this.ipc,
      ipcBg: ipcBg ?? this.ipcBg,
      bns: bns ?? this.bns,
      bnsBg: bnsBg ?? this.bnsBg,
      caution: caution ?? this.caution,
      cautionBg: cautionBg ?? this.cautionBg,
      danger: danger ?? this.danger,
      dangerBg: dangerBg ?? this.dangerBg,
      forest: forest ?? this.forest,
      forestBg: forestBg ?? this.forestBg,
      parchment: parchment ?? this.parchment,
      terracotta: terracotta ?? this.terracotta,
      goldText: goldText ?? this.goldText,
      borderStrong: borderStrong ?? this.borderStrong,
      navyBg: navyBg ?? this.navyBg,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      navy: Color.lerp(navy, other.navy, t)!,
      navy2: Color.lerp(navy2, other.navy2, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      ipc: Color.lerp(ipc, other.ipc, t)!,
      ipcBg: Color.lerp(ipcBg, other.ipcBg, t)!,
      bns: Color.lerp(bns, other.bns, t)!,
      bnsBg: Color.lerp(bnsBg, other.bnsBg, t)!,
      caution: Color.lerp(caution, other.caution, t)!,
      cautionBg: Color.lerp(cautionBg, other.cautionBg, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      forest: Color.lerp(forest, other.forest, t)!,
      forestBg: Color.lerp(forestBg, other.forestBg, t)!,
      parchment: Color.lerp(parchment, other.parchment, t)!,
      terracotta: Color.lerp(terracotta, other.terracotta, t)!,
      goldText: Color.lerp(goldText, other.goldText, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      navyBg: Color.lerp(navyBg, other.navyBg, t)!,
    );
  }
}

extension AppTokensX on BuildContext {
  AppTokens get tokens =>
      Theme.of(this).extension<AppTokens>() ?? AppTokens.light;
}
