import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static const SystemUiOverlayStyle systemOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: AppColors.royalNavy,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.creamSurface,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: AppColors.warmBorder,
  );

  static ThemeData light({bool isHindi = false}) {
    const colorScheme = ColorScheme.light(
      primary: AppColors.forestGreen,
      onPrimary: Colors.white,
      primaryContainer: AppColors.softForestGreen,
      onPrimaryContainer: AppColors.forestGreen,
      secondary: AppColors.royalNavy,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.navyContainer,
      onSecondaryContainer: AppColors.royalNavy,
      tertiary: AppColors.terracotta,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.warmParchment,
      onTertiaryContainer: AppColors.accessibleGoldText,
      surface: AppColors.creamSurface,
      onSurface: AppColors.primaryText,
      onSurfaceVariant: AppColors.secondaryText,
      surfaceContainerLowest: AppColors.creamSurface,
      surfaceContainerLow: AppColors.heritageIvory,
      surfaceContainer: AppColors.warmParchment,
      surfaceContainerHigh: AppColors.warmParchment,
      surfaceContainerHighest: AppColors.warmParchment,
      outline: AppColors.warmBorder,
      outlineVariant: AppColors.strongHeritageBorder,
      error: AppColors.danger,
      onError: Colors.white,
      errorContainer: AppColors.dangerBackground,
      onErrorContainer: AppColors.danger,
    );

    final textTheme = AppTypography.buildTextTheme(
      AppColors.primaryText,
      AppColors.secondaryText,
      isHindi: isHindi,
    );
    final uiFont = isHindi
        ? AppTypography.hindiUiFont
        : AppTypography.englishUiFont;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: uiFont,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.heritageIvory,
      textTheme: textTheme,
      extensions: const <ThemeExtension<dynamic>>[
        AppTokens.light,
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.royalNavy,
        foregroundColor: Colors.white,
        systemOverlayStyle: systemOverlayStyle,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: 4,
        toolbarHeight: 56,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: Colors.white, size: 24),
        shape: const Border(
          bottom: BorderSide(
            color: AppColors.antiqueGold,
            width: 2.0,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.creamSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          side: const BorderSide(color: AppColors.warmBorder, width: 1.0),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.creamSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusModal),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.creamSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusModal),
          side: const BorderSide(color: AppColors.warmBorder, width: 1.0),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.forestGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.warmParchment,
          disabledForegroundColor: AppColors.secondaryText,
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: isHindi ? 1.42 : 1.38,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.forestGreen,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: isHindi ? 1.42 : 1.38,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.royalNavy,
          backgroundColor: AppColors.creamSurface,
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          side: const BorderSide(
            color: AppColors.strongHeritageBorder,
            width: 1.25,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            color: AppColors.royalNavy,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: isHindi ? 1.42 : 1.38,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.forestGreen,
          minimumSize: const Size(0, AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            color: AppColors.forestGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.creamSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.softForestGreen,
        elevation: 0,
        height: 68,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.forestGreen : AppColors.secondaryText,
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected ? AppColors.forestGreen : AppColors.secondaryText,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.warmParchment,
        selectedColor: AppColors.softForestGreen,
        secondarySelectedColor: AppColors.softForestGreen,
        checkmarkColor: AppColors.forestGreen,
        surfaceTintColor: Colors.transparent,
        labelStyle: textTheme.labelLarge?.copyWith(color: AppColors.royalNavy),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: AppColors.forestGreen,
        ),
        side: const BorderSide(color: AppColors.warmBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.warmBorder,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.royalNavy,
        textColor: AppColors.primaryText,
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.secondaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.forestGreen
              : AppColors.warmParchment;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.forestGreen
              : AppColors.strongHeritageBorder;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.royalNavy,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        actionTextColor: AppColors.antiqueGold,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.forestGreen,
        linearTrackColor: AppColors.warmParchment,
        circularTrackColor: AppColors.warmParchment,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.forestGreen,
        selectionColor: AppColors.softForestGreen,
        selectionHandleColor: AppColors.forestGreen,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.creamSurface,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.secondaryText,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          borderSide: const BorderSide(color: AppColors.warmBorder, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          borderSide: const BorderSide(color: AppColors.warmBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          borderSide: const BorderSide(color: AppColors.forestGreen, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          borderSide: const BorderSide(color: AppColors.danger, width: 2.0),
        ),
      ),
    );
  }
}
