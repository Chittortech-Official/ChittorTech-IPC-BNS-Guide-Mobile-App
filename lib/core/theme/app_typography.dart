import 'package:flutter/material.dart';

/// Typography scale for NyayaSetu by ChittorTech.
/// Bundles Newsreader & Manrope (English) paired with
/// Noto Serif Devanagari & Noto Sans Devanagari (Hindi) offline.
class AppTypography {
  AppTypography._();

  static const String englishDisplayFont = 'Newsreader';
  static const String englishUiFont = 'Manrope';
  static const String hindiDisplayFont = 'NotoSerifDevanagari';
  static const String hindiUiFont = 'NotoSansDevanagari';

  static TextTheme buildTextTheme(
    Color primary,
    Color secondary, {
    bool isHindi = false,
  }) {
    final displayFont = isHindi ? hindiDisplayFont : englishDisplayFont;
    final displayFallback = isHindi
        ? const <String>[englishDisplayFont, hindiUiFont, 'serif']
        : const <String>[hindiDisplayFont, 'serif'];
    final uiFont = isHindi ? hindiUiFont : englishUiFont;
    final uiFallback = isHindi
        ? const <String>[englishUiFont, 'sans-serif']
        : const <String>[hindiUiFont, 'sans-serif'];

    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: displayFont,
        fontFamilyFallback: displayFallback,
        fontSize: isHindi ? 28 : 30,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.normal,
        letterSpacing: isHindi ? 0 : -0.4,
        height: isHindi ? 1.38 : 1.18,
        color: primary,
      ),
      headlineLarge: TextStyle(
        fontFamily: displayFont,
        fontFamilyFallback: displayFallback,
        fontSize: isHindi ? 22 : 24,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.normal,
        letterSpacing: isHindi ? 0 : -0.3,
        height: isHindi ? 1.42 : 1.24,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFont,
        fontFamilyFallback: displayFallback,
        fontSize: isHindi ? 19 : 20,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.normal,
        letterSpacing: isHindi ? 0 : -0.2,
        height: isHindi ? 1.45 : 1.28,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFont,
        fontFamilyFallback: displayFallback,
        fontSize: isHindi ? 17.5 : 18.5,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.normal,
        letterSpacing: isHindi ? 0 : -0.15,
        height: isHindi ? 1.42 : 1.26,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontFamily: uiFont,
        fontFamilyFallback: uiFallback,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        fontStyle: FontStyle.normal,
        height: isHindi ? 1.45 : 1.32,
        color: primary,
      ),
      titleSmall: TextStyle(
        fontFamily: uiFont,
        fontFamilyFallback: uiFallback,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.normal,
        height: isHindi ? 1.45 : 1.32,
        color: secondary,
      ),
      bodyLarge: TextStyle(
        fontFamily: uiFont,
        fontFamilyFallback: uiFallback,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.normal,
        height: isHindi ? 1.72 : 1.65,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontFamily: uiFont,
        fontFamilyFallback: uiFallback,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.normal,
        height: isHindi ? 1.62 : 1.52,
        color: primary,
      ),
      bodySmall: TextStyle(
        fontFamily: uiFont,
        fontFamilyFallback: uiFallback,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.normal,
        height: isHindi ? 1.55 : 1.45,
        color: secondary,
      ),
      labelLarge: TextStyle(
        fontFamily: uiFont,
        fontFamilyFallback: uiFallback,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.normal,
        letterSpacing: isHindi ? 0 : 0.1,
        height: isHindi ? 1.42 : 1.38,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontFamily: uiFont,
        fontFamilyFallback: uiFallback,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.normal,
        letterSpacing: isHindi ? 0 : 0.1,
        height: isHindi ? 1.40 : 1.35,
        color: secondary,
      ),
      labelSmall: TextStyle(
        fontFamily: uiFont,
        fontFamilyFallback: uiFallback,
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        fontStyle: FontStyle.normal,
        letterSpacing: isHindi ? 0 : 0.2,
        height: isHindi ? 1.38 : 1.30,
        color: secondary,
      ),
    );
  }
}
