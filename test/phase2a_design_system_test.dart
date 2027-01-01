import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chittortech_police_legal_assistant/core/constants/app_constants.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_colors.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_tokens.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_typography.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_theme.dart';

double _relativeLuminance(Color c) {
  double linearize(double channel) {
    return channel <= 0.03928
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = linearize(c.r);
  final g = linearize(c.g);
  final b = linearize(c.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color fg, Color bg) {
  final l1 = _relativeLuminance(fg);
  final l2 = _relativeLuminance(bg);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 2A Heritage Design System', () {
    test('defines exact approved colour tokens', () {
      expect(AppColors.forestGreen, const Color(0xFF1B5E3C));
      expect(AppColors.royalNavy, const Color(0xFF102944));
      expect(AppColors.heritageIvory, const Color(0xFFFCF7ED));
      expect(AppColors.creamSurface, const Color(0xFFFFFDF7));
      expect(AppColors.warmParchment, const Color(0xFFF6EFE0));
      expect(AppColors.softForestGreen, const Color(0xFFE6EFE7));
      expect(AppColors.navyContainer, const Color(0xFFE8EEF5));
      expect(AppColors.terracotta, const Color(0xFFA34E2D));
      expect(AppColors.antiqueGold, const Color(0xFFC8943E));
      expect(AppColors.accessibleGoldText, const Color(0xFF8C5A18));
      expect(AppColors.warmBorder, const Color(0xFFDCD4C4));
      expect(AppColors.strongHeritageBorder, const Color(0xFFC9B58C));
      expect(AppColors.primaryText, const Color(0xFF102944));
      expect(AppColors.secondaryText, const Color(0xFF435062));
      expect(AppColors.danger, const Color(0xFFB3261E));
      expect(AppColors.dangerBackground, const Color(0xFFFBE9E7));

      expect(AppTokens.light.forest, const Color(0xFF1B5E3C));
      expect(AppTokens.light.navy, const Color(0xFF102944));
      expect(AppTokens.light.bg, const Color(0xFFFCF7ED));
      expect(AppTokens.light.surface, const Color(0xFFFFFDF7));
      expect(AppTokens.light.parchment, const Color(0xFFF6EFE0));
      expect(AppTokens.light.bns, const Color(0xFF1B5E3C));
      expect(AppTokens.light.bnsBg, const Color(0xFFE6EFE7));
      expect(AppTokens.light.ipc, const Color(0xFF102944));
      expect(AppTokens.light.ipcBg, const Color(0xFFE8EEF5));
      expect(AppTokens.light.terracotta, const Color(0xFFA34E2D));
      expect(AppTokens.light.gold, const Color(0xFFC8943E));
      expect(AppTokens.light.goldText, const Color(0xFF8C5A18));
    });

    test('maintains WCAG AA text contrast across heritage surfaces', () {
      expect(
        _contrastRatio(AppColors.primaryText, AppColors.heritageIvory),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.primaryText, AppColors.creamSurface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.secondaryText, AppColors.heritageIvory),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.secondaryText, AppColors.warmParchment),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(Colors.white, AppColors.forestGreen),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(Colors.white, AppColors.royalNavy),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.forestGreen, AppColors.softForestGreen),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.royalNavy, AppColors.navyContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.accessibleGoldText, AppColors.heritageIvory),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.terracotta, AppColors.heritageIvory),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.danger, AppColors.dangerBackground),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('configures Material 3 light theme with zero surface tint bleed', () {
      final enTheme = AppTheme.light(isHindi: false);
      expect(enTheme.useMaterial3, isTrue);
      expect(enTheme.brightness, Brightness.light);
      expect(enTheme.colorScheme.primary, AppColors.forestGreen);
      expect(enTheme.colorScheme.secondary, AppColors.royalNavy);
      expect(enTheme.colorScheme.tertiary, AppColors.terracotta);
      expect(enTheme.scaffoldBackgroundColor, AppColors.heritageIvory);
      expect(enTheme.colorScheme.surface, AppColors.creamSurface);
      expect(enTheme.appBarTheme.backgroundColor, AppColors.royalNavy);
      expect(enTheme.appBarTheme.surfaceTintColor, Colors.transparent);
      expect(enTheme.cardTheme.color, AppColors.creamSurface);
      expect(enTheme.cardTheme.surfaceTintColor, Colors.transparent);
      expect(enTheme.navigationBarTheme.backgroundColor, AppColors.creamSurface);
      expect(enTheme.navigationBarTheme.surfaceTintColor, Colors.transparent);
      expect(enTheme.navigationBarTheme.indicatorColor, AppColors.softForestGreen);
      expect(enTheme.textTheme.headlineMedium?.fontFamily, AppTypography.englishDisplayFont);
      expect(enTheme.textTheme.bodyMedium?.fontFamily, AppTypography.englishUiFont);

      final hiTheme = AppTheme.light(isHindi: true);
      expect(hiTheme.textTheme.headlineMedium?.fontFamily, AppTypography.hindiDisplayFont);
      expect(hiTheme.textTheme.bodyMedium?.fontFamily, AppTypography.hindiUiFont);
      expect(hiTheme.textTheme.bodyLarge?.fontStyle, FontStyle.normal);
      expect(hiTheme.textTheme.headlineMedium?.fontStyle, FontStyle.normal);
      expect(hiTheme.textTheme.bodyLarge?.height, greaterThanOrEqualTo(1.65));
    });

    test('bundles brand marks and heritage illustrations offline', () async {
      final assets = [
        AppConstants.officialLogoAsset,
        AppConstants.brandWordmarkAsset,
        AppConstants.courtIllustrationAsset,
        AppConstants.fortIllustrationAsset,
        AppConstants.bookIllustrationAsset,
      ];
      for (final asset in assets) {
        final data = await rootBundle.load(asset);
        expect(data.lengthInBytes, greaterThan(0), reason: 'Missing asset: $asset');
      }
    });
  });
}

