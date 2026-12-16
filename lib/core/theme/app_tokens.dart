import 'package:flutter/material.dart';

/// Claude UI/UX Handover Design Tokens (Light Mode Only).
/// Source of truth: design-tokens.json.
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

  static const light = AppTokens(
    navy: Color(0xFF0B1F4B),
    navy2: Color(0xFF16336F),
    gold: Color(0xFFB8872B),
    bg: Color(0xFFF4F6FA),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFDDE1EA),
    text: Color(0xFF131A2E),
    textMuted: Color(0xFF586280),
    ipc: Color(0xFF1F4FBF),
    ipcBg: Color(0xFFE6EDFC),
    bns: Color(0xFF0E7A4F),
    bnsBg: Color(0xFFE3F4EC),
    caution: Color(0xFF8F5400),
    cautionBg: Color(0xFFFDF1D8),
    danger: Color(0xFFB3261E),
    dangerBg: Color(0xFFFBE9E7),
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
    );
  }
}

extension AppTokensX on BuildContext {
  AppTokens get tokens =>
      Theme.of(this).extension<AppTokens>() ?? AppTokens.light;
}

